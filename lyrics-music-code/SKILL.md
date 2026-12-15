---
name: lyrics-music-code
description: "Lyrics Music Code (lirik lagu → kode di VS Code, video kinetik 3D)"
---

# Lyrics Music Code (lirik lagu → kode di VS Code, video kinetik 3D)

# Lyrics Music Code — studio video "lirik lagu ditulis sebagai kode di VS Code"

Hasil akhir: video vertikal 1080×1920 (master 120 fps + versi TikTok HD 60 fps) berisi lirik lagu yang **diketik sebagai kode TypeScript asli** di jendela VS Code pada monitor OLED melengkung 3D, dengan kamera sinematik, ghost-text Copilot, popup IntelliSense, Live Replace, pil Error Lens, dan penutup "Terminal Dive". Setiap kata muncul TEPAT saat dinyanyikan. Dibuat dari paket MIT *VS Code Lyric Studio* (kit lengkap ada di workspace).

## LANGKAH WAJIB PERTAMA (mode sandbox) — jangan menulis HTML/engine dari nol
Server menyediakan kerangka resmi lewat alat `<scaffold>`; kamu TIDAK perlu membuka `reference/`. Menulis HTML lirik-ke-kode dari nol akan DITOLAK server.
- **Satu berkas HTML (tercepat, selalu bisa):** `<scaffold kit="lyrics-lite" to="lyric-code.html">{JSON}</scaffold>`; JSON = `{"meta":{"title":"judul_lagu","brand":"artis","fn":"namaFungsi"},"lines":[{"i":2,"w":[["const ","kw",1.0,1.2],["cinta","obj",1.2,1.6],[" = ","p",1.6,1.7],["await ","kw",1.7,2.0],["menunggu","fn",2.0,2.5,1.3],["();","br",2.5,2.6]],"n":"opsional: teks pil error"}]}`. Token = `[teks,kelas,t0,t1,hero?]` (detik, kata PERSIS lirik, urut kiri→kanan). Server memvalidasi (≥5 kelas warna, ≥3 hero, indent 2→4, lebar ≤46 karakter, waktu menaik) dan menolak dengan alasan; perbaiki lalu kirim ulang. Hasil: VS Code asli + kamera sinematik + Terminal Dive.
- **Video 3D penuh (Jalur A/B):** `<scaffold kit="lyrics-full" to="songs/<slug>/" />` menyalin engine, index, server, font, dan `choreography.js` templat; lanjutkan dari bagian 2.
- Perubahan kecil sesudahnya: `<edit>` hanya pada blok antara `/*DATA:START*/` dan `/*DATA:END*/`, atau kirim ulang `<scaffold>` dengan data baru.

## 0. Pilih jalur sesuai lingkungan (jangan berhenti hanya karena alat kurang)
- **Jalur A — sandbox lengkap** (ada `node`, `ffmpeg`, bisa `npm i playwright`): jalankan SELURUH pipeline di bawah → serahkan MP4.
- **Jalur B — sandbox tanpa render** (Playwright/Chromium gagal dipasang): tulis `choreography.js` yang LULUS lint, jalankan pratinjau `server.mjs`, serahkan folder proyek (zip) + beri tahu pengguna cara render lokal (`node scripts/render_120fps.mjs`). Jangan mengaku sudah merender.
- **Jalur C — tanpa workspace** (mode chat/bridge/lite): buat SATU berkas HTML `lyric-code.html` dari kerangka LITE di bagian akhir skill ini (kanvas 2D, bisa diputar + merekam WebM dari browser).
Cek lingkungan: `node reference/lyrics-music-code/scripts/doctor.mjs` (JSON; tidak perlu semua hijau).

## 1. Hukum visual (tidak boleh dilanggar)
1. Latar **#000000 murni** (badan editor `#030406`), tanpa gradien/kabut abu-abu.
2. **Bukan karaoke**: tiap baris lirik = TypeScript idiomatik yang ditulis tangan, ≥5 kelas warna token (`kw fn obj orange danger teal strGold strGreen brGold brViolet`), indentasi bervariasi (2→4), 1–2 baris kosong pemisah bait, `cursorColor` bergantian. DILARANG membungkus semua baris dengan `l("...")` atau membuat `LINES` lewat `phrases.map(...)`.
3. **Kata persis urutan kiri→kanan sesuai yang dinyanyikan**, bahasa ASLI lagu (lagu Indonesia → kata Indonesia). Jangan terjemahkan, parafrase, atau ubah urutan. 5–8 token per baris; maksimal 1–2 titik per rantai (`dontWanna`, bukan `i.dont.wanna.feed`); spasi setelah koma; blok `{ }` seimbang; ≥2–4 konstruk TS nyata (`const`, `if`, `await`, `return`, `&&`, komentar `// backing vocal`).
4. **Hero bloom**: 8–14 kata klimaks `hero: 1.15–1.55`; ghostText/autocomplete/liveReplace diterima dengan `snapIn: true`.
5. **Anti AI-slop & anti jedag-jedug**: jangan pompa zoom mekanis di tiap kick; jangan salin `CAMERA_SHOTS`/`IMPACT_TIMES` dari lagu lain; jangan loop sudut kamera konstan.
6. Branding hanya di chrome IDE asli (root Explorer, tab kedua `<artis>.ts`, titlebar, breadcrumb, prompt terminal, status bar `@BRAND`). `META.author` = JUDUL LAGU, bukan watermark penjual.
7. Kode tidak pernah masuk panel Terminal; maksimal 19 baris tanpa scroll (12–16 ideal untuk 35–45 dtk).
8. Wajib audit visual contact sheet 12 frame sebelum render penuh.

## 2. Alur produksi (Jalur A/B)
Semua jalur relatif terhadap workspace; kit ada di `reference/lyrics-music-code/` (salin dulu ke folder proyek: `cp -r reference/lyrics-music-code songs-kit && cd songs-kit`). Baca `AGENTS.md`, `SPEC.md`, lalu `references/production-lessons.md` SEBELUM mulai.
1. **Intake tanpa menunggu**: bila pengguna hanya menyebut judul, putuskan sendiri (durasi default 30–42 dtk bagian chorus/bridge; hard error di luar 5–90 dtk). Tanya hanya bila: judul/artis ambigu, durasi bertentangan, kata Whisper kontradiktif, atau visual subjektif tanpa referensi. Scaffold: `node scripts/scaffold.mjs --song "Artis - Judul" --duration 36 --out songs/<slug>` (membuat META, palet, progress, dan `choreography.js` kosong yang sengaja gagal lint).
2. **Audio**: pakai berkas yang diunggah pengguna (`ls /workspace` / folder uploads). Bila tidak ada, pakai alat **`<ytdl query="<artis> <judul> official audio" type="audio" format="wav" to="<proyek>/assets/source.wav" />`** (server memakai yt-dlp + cookies dan otomatis beralih ke cadangan SVTB; JANGAN menjalankan `yt-dlp` lewat bash — sandbox ditandai bot). Bila alat gagal, minta pengguna unggah audio — sambil tetap menyelesaikan choreography dari lirik.
3. **Lirik resmi dulu** (kebenaran dasar): `node scripts/fetch_lyrics.mjs "<artis> <judul>" --start <detik> --duration <detik> > <proyek>/assets/official_lyrics.txt` (LRCLIB, gratis tanpa kunci). Bila gagal, minta pengguna tempel lirik.
4. **Waktu per kata**: `node scripts/extract_audio_beats.mjs --input <proyek>/assets/source.wav --start <s> --duration <s> --outdir <proyek>/assets` lalu `python3 scripts/transcribe_lyrics.py <proyek>/assets/edit.wav medium --prompt "$(cat <proyek>/assets/official_lyrics.txt)" --json <proyek>/assets/word_timings.json` (fallback model `small`; tanpa faster-whisper pakai estimasi dari LRC berstempel waktu). Beri fade 0,15 dtk di awal dan 0,45 dtk di akhir.
5. **Tulis `<proyek>/choreography.js` dengan tangan** (model: `templates/choreography.template.js`, contoh nyata: `fixtures/examples/*/choreography.js`). Kuota micro-UI: ≥8 token hero; ≥2 ghostText+[Tab] (ekor ≥4 karakter, tahan ≥0,35 dtk); ≥4 blok seleksi cyan (`selectCol:'#2dd4bf'` tahan 0,8–1,8 dtk); ≥2 tooltip (tahan 1,2–2,8 dtk); ≥1 autocomplete (`anchorChar ≤ 24`, ≥3 item) dengan kamera pullback `dist 345–385` selama popup; ≥1 liveReplace kata nyata (`oldText ≥ 3` huruf, bukan `…`); ≥1 squiggle+badge Error Lens.
   Kamera organik per frasa: `dist 212–268`, `|yaw| 0,18–0,46`, `pitch -0,09..+0,05`, `roll ±0,05–0,11`, `panBiasX 10–26`; 1–2 flyover lebar (`dist 540–580`) antar bait, `whip` di pergantian frasa, `zolly` (fov s.d. 49°) di klimaks; satu shot tiap 1,2–2,0 dtk (celah <2,5 dtk, >0,30 dtk). Penutup wajib **Terminal Dive** 3–4 dtk terakhir: whip ke TERMINAL (`panBiasY -215`, `dist 245–268`), ketik `bun run <judul>`, glitch 0,22 dtk, `✓ done — 0 errors`, lalu `snapOut` lebar (`dist 690–790`). Timestamp baris tidak boleh tumpang tindih; tiap baris ≤42 karakter termasuk indentasi.
6. **Gerbang mutu (harus 0 error)**:
```bash
node scripts/validate-schema.mjs "<proyek>/choreography.js" --json
node scripts/lint_choreography.mjs "<proyek>/choreography.js" --lyrics "<proyek>/assets/official_lyrics.txt" --json
node scripts/qa.mjs --input "<proyek>/choreography.js" --json
```
   Perbaiki satu `rule` demi satu sesuai field `fix` sampai ketiganya exit 0. `node scripts/lint_choreography.mjs --rules` menampilkan semua aturan. `node scripts/engine-map.mjs` memetakan `templates/engine.js` (2,3 rb baris) tanpa membacanya penuh.
7. **Pratinjau & audit**: salin `templates/{engine.js,index.html,server.mjs,assets/CascadiaCode.ttf}` ke proyek, jalankan `PORT=4174 node server.mjs &`, ambil 12 frame (`?capture=1`, `window.__seek(t)`) atau `node scripts/qa.mjs --input ... --capture`; tile: `ffmpeg -i seq_%02d.png -vf "scale=270:480,tile=6x2" preview/contact_sheet.jpg` lalu LIHAT dengan `<look>`. Periksa: tanpa error konsol JS/WebGL, ≥5 hue, bloom hero, tanpa popup terpotong, baris kode terakhir di atas terminal.
8. **Render & kirim** (Jalur A): di server Xayz Ai Playwright+Chromium dipasang admin lewat `sudo bash check.sh --lyric` (lihat daftar alat di prompt: "Playwright+Chromium"). Pakai env ini pada SETIAP perintah render/qa/doctor: `export PLAYWRIGHT_PATH=/opt/xayz-pw/node_modules/playwright/index.mjs PLAYWRIGHT_BROWSERS_PATH=/usr/local/share/ms-playwright`. Bila alat itu tidak ada, jangan mengarang: turun ke Jalur B dan beri tahu pengguna bahwa admin perlu menjalankan `check.sh --lyric` (atau render lokal). Lalu
```bash
STUDIO_URL="http://127.0.0.1:4174/?capture=1" AUDIO_WAV="<proyek>/assets/edit.wav" OUTPUT_MP4="<proyek>/<slug>_vscode_120fps_fhd.mp4" node scripts/render_120fps.mjs
node scripts/tiktok_prep.mjs "<proyek>/<slug>_vscode_120fps_fhd.mp4" "<proyek>/<slug>_vscode_TIKTOK_HD_60FPS.mp4"
```
   Verifikasi `ffprobe`: 1080×1920, 120/1 (master) dan 60/1 CFR, H.264 High L4.2, Rec.709, faststart, <72 MB. Ekstrak 2–3 frame dari MP4 final dan lihat. Serahkan dengan `<deliver>` (MP4 TikTok HD lebih dulu, lalu master).

## 3. Etika & hak cipta
Lirik hanya dipakai sebagai bahan video pribadi/edit penggemar; jangan mengunggah ulang audio berhak cipta sebagai produk. Jangan menaruh nama penjual sebagai watermark. Bila pengguna meminta lirik penuh sebagai teks biasa, jangan tulis ulang seluruh lirik di chat — cukup di dalam berkas kode/proyek.

## 4. Jalur C — kerangka LITE v2 (satu berkas HTML, kanvas 2D)
Hasil: jendela VS Code asli (title bar, tab, breadcrumb, nomor baris, indent guide, minimap, pil Error Lens, status bar `@BRAND`), kamera per baris + flyover lebar saat jeda >1,3 dtk, dan **Terminal Dive** di 3,6 dtk terakhir. `draw(t)` deterministik (bisa di-seek untuk tangkapan layar).
Ganti `META` (`dur` ≥ waktu kata terakhir + 4 dtk), `LINES` (kata PERSIS lirik; `[teks,kelas,t0,t1,hero?]`; `n:"..."` opsional = pil Error Lens). Kelas warna: `kw kwB fn obj str strG strGreen num p br brViolet ty teal orange danger cm`. Baris `export async function` dan `}` penutup dibuat otomatis — jangan ditulis di LINES. Pakai ≥5 kelas warna, indent 2→4, 8–14 kata `hero` (1.2–1.5), hukum visual bagian 1 tetap berlaku. Di mode agen, salin dari `reference/lyrics-music-code/lite/lyric-code-lite.html` lalu ubah datanya saja. Pengguna memilih audio lalu "Rekam WebM". Jelaskan bahwa ini versi ringan (tanpa monitor 3D); versi penuh butuh Jalur A.
<!--lite:start-->
```html
<!doctype html><html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Lyric Code — LITE v2</title>
<style>html,body{margin:0;background:#000;color:#ddd;font-family:system-ui;height:100%}#w{display:grid;place-items:center;height:100%}canvas{height:min(100vh,177vw);aspect-ratio:9/16;background:#000}
#ui{position:fixed;left:8px;top:8px;display:flex;gap:6px;flex-wrap:wrap}#ui button,#ui label{background:#1b1b1f;color:#fff;border:1px solid #333;border-radius:8px;padding:8px 12px;font-size:13px;cursor:pointer}body.cap #ui{display:none}</style>
<div id="w"><canvas id="c" width="1080" height="1920"></canvas></div>
<div id="ui"><label>Audio<input id="f" type="file" accept="audio/*" hidden></label><button id="p">Putar</button><button id="r">Rekam WebM</button></div>
<script>
/* ===== DATA (ganti sesuai lagu): kata PERSIS lirik, urut kiri→kanan; waktu dalam detik =====
   LINES: {i:indent, n?:"teks pil Error Lens", w:[[teks,kelas,t0,t1,hero?],...]}. Baris `export async function …{` dan `}` dibuat otomatis. */
const K={kw:"#c586c0",kwB:"#569cd6",fn:"#dcdcaa",obj:"#9cdcfe",str:"#ce9178",strG:"#fbbf24",strGold:"#fbbf24",strGreen:"#86efac",num:"#b5cea8",p:"#d4d4d4",br:"#ffd700",brGold:"#ffd700",brViolet:"#c084fc",ty:"#4ec9b0",teal:"#2dd4bf",orange:"#fb923c",danger:"#f87171",cm:"#6a9955"};
/*DATA:START*/
const META={title:"judul_lagu.ts",brand:"artis.ts",fn:"iconicPhrase",dur:8};
const LINES=[
 {i:2,w:[["i",'obj',1.0,1.3],[".",'p',1.3,1.4],["dontWanna",'fn',1.5,1.9],["(",'br',1.9,2.0],['"tiptoe"','str',2.0,2.8,1],[");",'br',2.8,2.9]]},
 {i:2,w:[["const ",'kw',3.2,3.4],["love",'obj',3.4,3.7],[" = ",'p',3.7,3.8],["await ",'kw',3.8,4.1],["waitFor",'fn',4.1,4.5],['"you"','strG',4.6,5.4,1.4],[");",'br',5.4,5.5]],n:"love: Promise<heart>"},
];
/*DATA:END*/
const W=1080,H=1920,cv=document.getElementById('c'),g=cv.getContext('2d'),MONO="'Cascadia Code','Cascadia Mono',Consolas,'DejaVu Sans Mono',monospace",UI="system-ui,'Segoe UI',sans-serif";
const BR=META.brand.replace(/\.ts$/,''),HEAD='export async function '+META.fn+'() {',L0=LINES[0].w[0][2],LE=LINES[LINES.length-1].w.slice(-1)[0][3];
const ease=x=>1-Math.pow(1-Math.min(1,Math.max(0,x)),3),io=x=>(x=Math.min(1,Math.max(0,x)))<.5?4*x*x*x:1-Math.pow(-2*x+2,3)/2,lerp=(a,b,t)=>a+(b-a)*t;
const rr=(x,y,w,h,r)=>{g.beginPath();g.roundRect(x,y,w,h,r)};
const WX=40,WY=190,WW=W-80,WH=1540,GUT=126,MM=86,CODEX=WX+56+GUT,TY=WY+64,TOP=TY+58+110,PY=WY+WH-300;
const rows=[{i:0,w:[[HEAD,'kwB',Math.max(.1,L0-.9),L0-.15]]},...LINES,{i:0,w:[["}",'kwB',LE+.1,LE+.3]]}];
const LH=Math.min(84,Math.floor((PY-TOP-30)/rows.length)),maxCh=Math.max(...rows.map(L=>L.i+L.w.reduce((s,t)=>s+t[0].length,0)));
const FS=Math.max(30,Math.min(46,Math.floor((WW-56-GUT-MM-60)/(maxCh*.6)))),CW=FS*.6;
rows.forEach((L,n)=>{L.y=TOP+n*LH;L.a=L.w[0][2];L.b=L.w[L.w.length-1][3];L.cx=CODEX+L.i*CW+L.w.reduce((s,t)=>s+t[0].length,0)*CW/2});
const DIVE=META.dur-3.6;
function cam(t){let k=0;rows.forEach((L,n)=>{if(t>=L.a-.3)k=n});
 const shot=n=>{const L=rows[n],h=(n*7919)%5,hero=L.w.some(x=>x[4]),span=(CODEX-WX)+(L.i+L.w.reduce((a,x)=>a+x[0].length,0))*CW+120,fit=(W-90)/span,s=Math.min(1.2+.06*h+(hero?.2:0),Math.max(.95,fit));
  return{x:Math.min(WX+WW/2+120,Math.max(WX+WW/2-120,lerp(WX+WW/2,L.cx,.6)))-(s>1.3?0:0),y:L.y-FS*.2,s,r:((n%3)-1)*.026+(h-2)*.004}};
 let c=shot(k);if(k>0){const p=shot(k-1),u=io((t-(rows[k].a-.3))/.75);c={x:lerp(p.x,c.x,u),y:lerp(p.y,c.y,u),s:lerp(p.s,c.s,u),r:lerp(p.r,c.r,u)};
  const gap=rows[k].a-rows[k-1].b,v=(t-rows[k-1].b)/gap;if(gap>1.3&&v>0&&v<1){const w=Math.pow(Math.sin(Math.PI*v),2);c={x:lerp(c.x,WX+WW/2,w),y:lerp(c.y,WY+WH*.45,w),s:lerp(c.s,.9,w),r:c.r*(1-w)}}}
 else{const u=io(t/Math.max(.5,rows[0].a-.3));c={x:lerp(W/2,c.x,u),y:lerp(H/2-90,c.y,u),s:lerp(.98,c.s,u),r:c.r*u}}
 c.s+=.02*Math.sin(t*.9);c.r+=.006*Math.sin(t*.7);
 if(t>=DIVE-.6){const u=io((t-DIVE+.6)/1.1);c={x:lerp(c.x,WX+WW*.40,u),y:lerp(c.y,PY+110,u),s:lerp(c.s,1.38,u),r:lerp(c.r,0,u)}}
 return c}
function draw(t){
 g.setTransform(1,0,0,1,0,0);g.fillStyle="#000";g.fillRect(0,0,W,H);g.textBaseline="alphabetic";
 const c=cam(t);g.save();g.translate(W/2,H*.45);g.rotate(c.r);g.scale(c.s,c.s);g.translate(-c.x,-c.y);
 g.save();g.shadowColor="rgba(0,122,204,.30)";g.shadowBlur=70;g.fillStyle="#030406";rr(WX,WY,WW,WH,30);g.fill();g.restore();
 g.save();rr(WX,WY,WW,WH,30);g.clip();g.fillStyle="#030406";g.fillRect(WX,WY,WW,WH);
 /* title bar */
 g.fillStyle="#0a0c10";g.fillRect(WX,WY,WW,64);[["#ff5f57",0],["#febc2e",1],["#28c840",2]].forEach(([cl,i])=>{g.fillStyle=cl;g.beginPath();g.arc(WX+38+i*30,WY+32,9,0,7);g.fill()});
 g.font="26px "+UI;g.fillStyle="#8b93a1";g.textAlign="center";g.fillText(META.title+" — "+BR+" — Visual Studio Code",WX+WW/2,WY+41);g.textAlign="left";
 /* activity bar */
 g.fillStyle="#07080b";g.fillRect(WX,TY,56,WH-64);g.strokeStyle="#6b7280";g.lineWidth=3;[0,1,2,3].forEach(i=>{g.globalAlpha=i?.5:1;rr(WX+16,TY+46+i*70,24,24,i==1?12:5);g.stroke()});g.globalAlpha=1;g.fillStyle="#007acc";g.fillRect(WX,TY+40,3,36);
 /* tab */
 g.fillStyle="#0a0c10";g.fillRect(WX+56,TY,WW-56,58);g.fillStyle="#030406";g.fillRect(WX+56,TY,330,58);g.fillStyle="#007acc";g.fillRect(WX+56,TY,330,3);
 g.fillStyle="#3178c6";rr(WX+74,TY+18,36,26,5);g.fill();g.font="700 17px "+MONO;g.fillStyle="#fff";g.fillText("TS",WX+82,TY+37);
 g.font="25px "+UI;g.fillStyle="#e6e6e6";g.fillText(META.title,WX+122,TY+38);g.fillStyle="#6b7280";g.fillText(BR+".ts",WX+420,TY+38);
 g.font="22px "+UI;g.fillStyle="#6b7280";g.fillText(BR+"   ›   "+META.title+"   ›   "+META.fn,CODEX,TY+58+36);
 /* baris aktif */
 let act=0;rows.forEach((L,n)=>{if(t>=L.a)act=n});const AL=rows[act];
 g.fillStyle="#0c1017";g.fillRect(WX+56,AL.y-FS*.85,WW-56-MM-6,LH*.96);
 let caret=null,col=1;
 rows.forEach((L,n)=>{const y=L.y,vis=t>=L.a;
  if(t>=L.a-.25){g.font="26px "+MONO;g.textAlign="right";g.fillStyle=n===act?"#c9d1d9":"#3b4252";g.fillText(String(n+1),WX+56+GUT-48,y);g.textAlign="left"}
  if(vis)for(let s=2;s<=L.i;s+=2){g.fillStyle="#1a1f29";g.fillRect(CODEX+(s-2)*CW+3,y-FS*.85,2,LH*.96)}
  let x=CODEX+L.i*CW,ch=L.i;
  for(const [s,k,a,b,h] of L.w){
   if(t>=a){const e=ease((t-a)/Math.max(.1,(b-a)*.7)),n2=Math.max(1,Math.ceil(s.length*e)),part=s.slice(0,n2);
    const pop=h&&t<b+.8?1+.06*Math.min(h,1.5)*Math.sin(Math.min(1,(t-a)/(b-a+.5))*Math.PI):1;
    g.save();g.font=FS+"px "+MONO;const cx=x+s.length*CW/2;g.translate(cx,y);g.scale(pop,pop);g.translate(-cx,-y);
    if(h){g.shadowColor=K[k]||"#fff";g.shadowBlur=(t<b+.9?36:14)*Math.min(h,1.5)}
    g.fillStyle=K[k]||"#d4d4d4";g.fillText(part,x,y);g.restore();caret=[x+part.length*CW,y];ch+=part.length}
   x+=s.length*CW}
  if(L.n&&t>L.b+.2){const al=ease((t-L.b-.2)/.4),tw=L.n.length*14.5+56;g.save();g.globalAlpha=al;g.fillStyle="rgba(248,113,113,.15)";rr(x+34,y-FS*.78,tw,46,12);g.fill();g.font="22px "+UI;g.fillStyle="#f87171";g.fillText("●  "+L.n,x+54,y-FS*.78+31);g.restore()}
  if(vis&&n===act)col=ch+1});
 if(caret&&t<DIVE){const on=t<AL.b+.2||Math.floor(t*2)%2===0;if(on){g.save();g.shadowColor="#fbbf24";g.shadowBlur=20;g.fillStyle="#fbbf24";g.fillRect(caret[0]+3,caret[1]-FS*.82,4,FS*1.05);g.restore()}}
 /* minimap */
 const mx=WX+WW-MM-6;g.fillStyle="#05060a";g.fillRect(mx,TY+58,MM+6,PY-TY-58);
 rows.forEach((L,n)=>{if(t<L.a)return;let x=mx+12+L.i*2.2;L.w.forEach(([s,k,a])=>{if(t<a)return;const w=s.length*2.2;g.fillStyle=K[k]||"#888";g.globalAlpha=.8;g.fillRect(x,TY+58+20+n*10,Math.min(w,MM-26),4);x+=w});g.globalAlpha=1});
 g.fillStyle="rgba(255,255,255,.05)";g.fillRect(mx,TY+58,MM+6,rows.length*10+40);
 /* terminal */
 g.fillStyle="#010204";g.fillRect(WX+56,PY,WW-56,WH-(PY-WY)-48);g.fillStyle="#1d2330";g.fillRect(WX+56,PY,WW-56,2);
 g.font="700 20px "+UI;g.fillStyle="#cbd5e1";g.fillText("TERMINAL",WX+84,PY+38);g.fillStyle="#007acc";g.fillRect(WX+84,PY+48,98,2);
 const u=(t-DIVE)/2.4,pr="PS C:\\"+BR+"> ",cmd="ts-node "+META.title,cn=t>=DIVE?Math.floor(cmd.length*ease(u*2.4)):0;
 g.font="26px "+MONO;g.fillStyle="#6b7280";g.fillText(pr,WX+84,PY+100);g.fillStyle="#e5e7eb";g.fillText(cmd.slice(0,cn),WX+84+pr.length*26*.6,PY+100);
 if(u>.55){g.fillStyle="#86efac";g.fillText("✔ "+META.fn+"() resolved",WX+84,PY+146)}
 if(u>.8){g.fillStyle="#9cdcfe";g.fillText("♪ "+META.title.replace(/\.ts$/,"")+" — "+BR,WX+84,PY+192)}
 /* status bar */
 g.fillStyle="#007acc";g.fillRect(WX,WY+WH-48,WW,48);g.font="22px "+UI;g.fillStyle="#fff";g.fillText("⎇ main    ⊗ 0   ⚠ 0",WX+24,WY+WH-16);g.textAlign="right";g.fillText("Ln "+(act+1)+", Col "+col+"     Spaces: 2     UTF-8     TypeScript     @"+BR.toUpperCase(),WX+WW-24,WY+WH-16);g.textAlign="left";
 g.restore();g.strokeStyle="#1d2330";g.lineWidth=2;rr(WX,WY,WW,WH,30);g.stroke();g.restore();
}
const audio=new Audio();let t0=0,tick=0;const now=()=>audio.src&&!audio.paused?audio.currentTime:(performance.now()-t0)/1000;
function loop(){const t=now();draw(t);if(t>META.dur+.6){try{audio.pause()}catch(e){}return}tick=requestAnimationFrame(loop)}
function play(){cancelAnimationFrame(tick);t0=performance.now();if(audio.src){audio.currentTime=0;audio.play()}loop()}
document.getElementById('p').onclick=play;
document.getElementById('f').onchange=e=>{const f=e.target.files[0];if(f)audio.src=URL.createObjectURL(f)};
document.getElementById('r').onclick=async()=>{const s=cv.captureStream(60);try{if(audio.src){await audio.play();audio.pause();const a=audio.captureStream?audio.captureStream():null;a&&a.getAudioTracks().forEach(x=>s.addTrack(x))}}catch(e){}
 const rec=new MediaRecorder(s,{mimeType:'video/webm;codecs=vp9',videoBitsPerSecond:12e6}),ch=[];rec.ondataavailable=e=>ch.push(e.data);
 rec.onstop=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob(ch,{type:'video/webm'}));a.download='lyric-code.webm';a.click()};rec.start();play();setTimeout(()=>rec.stop(),(META.dur+1.2)*1000)};
if(new URLSearchParams(location.search).has('cap'))document.body.classList.add('cap');
draw(0);
</script></html>
```
<!--lite:end-->

## Berkas & Subfolder Pendukung (`reference/lyrics-music-code/`)
- `AGENTS.md`
- `fixtures/anti/clone-demo.js`
- `fixtures/anti/flat-camera.js`
- `fixtures/anti/paraphrase.js`
- `fixtures/demo/choreography.demo.js`
- `fixtures/demo/expected-lint.json`
- `fixtures/demo/official_lyrics.txt`
- `fixtures/demo/word_timings.json`
- `fixtures/examples/ballad-24s/choreography.js`
- `fixtures/examples/ballad-24s/official_lyrics.txt`
- `fixtures/examples/ballad-24s/word_timings.json`
- `fixtures/examples/dark-30s/choreography.js`
- `fixtures/examples/dark-30s/official_lyrics.txt`
- `fixtures/examples/dark-30s/word_timings.json`
- `fixtures/examples/warm-34s/choreography.js`
- `fixtures/examples/warm-34s/official_lyrics.txt`
- `fixtures/examples/warm-34s/word_timings.json`
- `fixtures/README.md`
- `lite/lyric-code-lite.html`
- `package.json`
- `prompts/free-tier.md`
- `references/anti-slop-doctrine.md`
- `references/architecture-and-shaders.md`
- `references/camera-choreography.md`
- `references/production-lessons.md`
- `references/tiktok-hd-delivery.md`
- `requirements.txt`
- `scripts/audio_envelopes.py`
- `scripts/bench.mjs`
- `scripts/demo.mjs`
- `scripts/doctor.mjs`
- `scripts/engine-map.mjs`
- `scripts/extract_audio_beats.mjs`
- `scripts/fetch_lyrics.mjs`
- `scripts/lint_choreography.mjs`
- `scripts/qa.mjs`
- `scripts/render_120fps.mjs`
- `scripts/scaffold.mjs`
- `scripts/tiktok_prep.mjs`
- `scripts/transcribe_lyrics.py`
- `scripts/validate-schema.mjs`
- `spec/choreography.schema.json`
- `SPEC.md`
- `templates/assets/CascadiaCode.ttf`
- `templates/choreography.template.js`
- `templates/engine.js`
- `templates/index.html`
- `templates/server.mjs`

