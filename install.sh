#!/usr/bin/env bash
# shellcheck disable=SC2155
# ============================================================
# Agent Skills Installer
# Pasang 502 skill ke harness AI favoritmu (Claude Code, Cursor,
# Codex, Grok Build, atau semua sekaligus).
#
# Pemakaian:
#   chmod +x install.sh
#   ./install.sh                 # pilih harness lewat menu interaktif
#   ./install.sh claude          # pasang ke Claude Code (semua proyek)
#   ./install.sh claude-project  # pasang ke repo/proyek saat ini saja
#   ./install.sh agents          # pasang ke ~/.agents/skills (Cursor, Codex, dll.)
#   ./install.sh all             # pasang ke semua lokasi
#   ./install.sh uninstall       # hapus skill yang dipasang installer
# ============================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAGING="$REPO_DIR/.skills-installed"

# Deteksi tata letak: folder skill di root repo, atau di reference/skills/
# (di repo GitHub skill ada di root; di workspace katalog ada di reference/skills/)
if compgen -G "$REPO_DIR/*/SKILL.md" > /dev/null; then
  SKILL_SRC="$REPO_DIR"
elif [ -d "$REPO_DIR/reference/skills" ] && compgen -G "$REPO_DIR/reference/skills/*/SKILL.md" > /dev/null; then
  SKILL_SRC="$REPO_DIR/reference/skills"
else
  echo "[agent-skills] Tidak ada folder skill ditemukan." >&2; exit 1
fi

LOCATIONS=(
  "claude|$HOME/.claude/skills§Claude Code (semua proyek)"
  "claude-project|.claude/skills§Claude Code (proyek ini)"
  "agents|$HOME/.agents/skills§Cursor / Codex / agent lain (global)"
  "cursor|$HOME/.cursor/skills§Cursor (global)"
  "grok|$HOME/.grok/skills§Grok Build (global)"
)

log()  { printf '\033[1;35m[agent-skills]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[agent-skills]\033[0m %s\n' "$*" >&2; }

# ----------------------------------------------------------------
# Tambahkan YAML frontmatter (name + description) ke sebuah SKILL.md
# bila belum ada. Claude Code & Cursor butuh frontmatter untuk
# mendeteksi skill secara otomatis.
# ----------------------------------------------------------------
ensure_frontmatter() {
  local skill_name="$1" file="$2"
  # Sudah punya frontmatter? tidak perlu apa-apa
  if head -n 1 "$file" | grep -q '^---'; then
    return 1
  fi
  # Ambil baris judul pertama (# ...) sebagai deskripsi, buang tanda #
  local desc
  desc="$(grep -m1 '^# ' "$file" | sed 's/^# *//' | cut -c1-200)"
  [ -z "$desc" ] && desc="Skill $skill_name dari koleksi Agent Skills."
  local tmp
  tmp="$(mktemp)"
  {
    printf -- '---\n'
    printf 'name: %s\n' "$skill_name"
    printf 'description: %s\n' "$desc"
    printf -- '---\n\n'
    cat "$file"
  } > "$tmp"
  mv "$tmp" "$file"
  return 0
}

# Salin semua skill (dengan frontmatter) ke sebuah lokasi tujuan
install_to() {
  local dest_dir="$1"
  mkdir -p "$dest_dir"
  local count=0
  for skill_dir in "$SKILL_SRC"/*/; do
    local name
    name="$(basename "$skill_dir")"
    [ -f "$skill_dir/SKILL.md"] || continue
    local staged="$STAGING/$name/SKILL.md"
    mkdir -p "$(dirname "$staged")"
    cp "$skill_dir/SKILL.md" "$staged"
    ensure_frontmatter "$name" "$staged" || true
    rm -rf "$dest_dir/$name"
    cp -r "$STAGING/$name" "$dest_dir/$name"
    count=$((count + 1))
  done
  log "Terpasang $count skill ke $dest_dir"
}

# Hapus skill yang dipasang installer dari sebuah lokasi
uninstall_from() {
  local dest_dir="$1"
  [ -d "$dest_dir" ] || return 0
  local count=0
  for skill_dir in "$SKILL_SRC"/*/; do
    local name
    name="$(basename "$skill_dir")"
    if [ -f "$skill_dir/SKILL.md" ] && [ -d "$dest_dir/$name" ]; then
      rm -rf "$dest_dir/$name"
      count=$((count + 1))
    fi
  done
  log "Dihapus $count skill dari $dest_dir"
}

target_dir_for() {
  local key="$1"
  for entry in "${LOCATIONS[@]}"; do
    if [ "${entry%%|*}" = "$key" ]; then
      # ambil bagian sebelum § (path) — pakai ekspansi bash agar aman untuk UTF-8
      local rest="${entry#*|}"
      echo "${rest%%§*}"
      return 0
    fi
  done
  return 1
}

if [ "${1:-}" = "uninstall" ]; then
  for entry in "${LOCATIONS[@]}"; do
    uninstall_from "$(target_dir_for "${entry%%|*}")"
  done
  rm -rf "$STAGING"
  log "Uninstall selesai."
  install 0
fi

case "${1:-}" in
  claude|claude-project|agents|cursor|grok)
    install_to "$(target_dir_for "$1")" ;;
  all)
    for entry in "${LOCATIONS[@]}"; do
      install_to "$(target_dir_for "${entry%%|*}")"
    done ;;
  "")
    echo "Pilih lokasi pemasangan:"
    local_i=1
    for entry in "${LOCATIONS[@]}"; do
      local rest="${entry#*|}"
      echo "  $local_i) ${rest#*§}"
      local_i=$((local_i + 1))
    done
    echo "  $local_i) Semua lokasi"
    read -r -p "Nomor [1-$local_i]: " choice
    if [ "$choice" = "$local_i" ]; then
      for entry in "${LOCATIONS[@]}"; do
        install_to "$(target_dir_for "${entry%%|*}")"
      done
    elif [ "$choice" -ge 1 ] && [ "$choice" -lt "$local_i" ] 2>/dev/null; then
      sel=0
      for entry in "${LOCATIONS[@]}"; do
        sel=$((sel + 1))
        [ "$sel" = "$choice" ] && install_to "$(target_dir_for "${entry%%|*}")"
      done
    else
      err "Pilihan tidak valid."
      exit 1
    fi ;;
  *)
    err "Pemakaian: $0 [claude|claude-project|agents|cursor|grok|all|uninstall]"
    exit 1 ;;
esac

log "Selesai! Buka harness-mu dan jalankan perintah verifikasi:"
log "  Claude Code : /skills   |  Cursor/Codex : lihat daftar skill di settings / /skills"