---
name: lua-openresty-edge-scripting
title: Lua & OpenResty High-Performance Edge Scripting
category: code
weight: 3
summary: Pengembangan edge proxy, WAF custom, dan dynamic routing di OpenResty/Nginx dengan LuaJIT: cosockets non-blocking, lua_shared_dict, anti-NYI JIT compilation, dan worker cache.
triggers: openresty, lua nginx, luajit, ngx.shared, cosocket, access_by_lua, content_by_lua, edge scripting
---

# Lua & OpenResty High-Performance Edge Scripting

**OpenResty** menanamkan **LuaJIT** langsung ke dalam event loop non-blocking Nginx—memungkinkan Anda membangun API gateway custom, dynamic upstream router, rate limiter terdistribusi, dan verifikasi JWT/HMAC pada kecepatan **puluhan hingga ratusan ribu RPS per node** dengan latensi sub-milidetik.

## 1. Fase Eksekusi Nginx & Non-Blocking Cosockets
Pahami fase permintaan OpenResty agar logika berjalan di tempat tepat:
- `init_by_lua_block` / `init_worker_by_lua_block`: Muat modul Lua sekali saat boot (menghemat RAM via copy-on-write) dan mulai background timer (`ngx.timer.every`) untuk sinkronisasi ruleset.
- `access_by_lua_block`: Autentikasi JWT, HMAC, rate limiting, dan IP/WAF filtering sebelum meneruskan ke upstream.
- `balancer_by_lua_block`: Dynamic service discovery & consistent hashing upstream tanpa reload Nginx!
- `header_filter_by_lua_block` / `log_by_lua_block`: Injeksi security headers dan kirim metrik/log asinkron.
- **WAJIB Non-Blocking Cosockets**: Jangan pernah pakai `io.open`, `os.execute`, atau `luasocket` standar di request path (memblokir seluruh worker Nginx!). Gunakan **`lua-resty-http`**, **`lua-resty-redis`**, dan **`lua-resty-mysql`** yang berjalan di atas `ngx.socket.tcp` dengan `set_keepalive(60000, 100)`!

## 2. Caching Multi-Lapis (`lua_shared_dict` + `lua-resty-lrucache`)
- **L1 (Per-Worker RAM)**: `resty.lrucache` menyimpan objek Lua native (tanpa serialisasi, nanodetik) untuk hot config/JWKS.
- **L2 (Cross-Worker Shared Memory)**: `lua_shared_dict` (`ngx.shared.ratelimit`) untuk counter atomik (`incr` dengan `init` & `exptime`) lintas seluruh worker pada satu node tanpa Redis round-trip.
- **Anti-Cache Stampede**: Gunakan **`lua-resty-lock`** (pola *singleflight*) saat cache miss agar 500 request bersamaan tidak serentak menembak backend/Redis!

```nginx
http {
  lua_shared_dict api_rl 64m;
  server {
    listen 8080;
    location /api/ {
      access_by_lua_block {
        local rl = ngx.shared.api_rl
        local key = "ip:" .. ngx.var.binary_remote_addr
        local count, err = rl:incr(key, 1, 0, 60)
        if not count then
          ngx.log(ngx.ERR, "shared_dict incr failed: ", err)
        elseif count > 120 then
          ngx.header["Retry-After"] = "60"
          return ngx.exit(ngx.HTTP_TOO_MANY_REQUESTS)
        end
      }
      proxy_pass http://app_upstream;
    }
  }
}
```

## 3. Performa LuaJIT & Menghindari Global Variable Leak
- **Selalu `local`**: Variabel tanpa `local` masuk ke tabel global `_G`, menimbulkan *race condition* antar-request konkuren dan mematikan optimasi JIT! Pasang `lua_check_client_abort` dan linter **`luacheck`** di CI untuk memblokir global tak disengaja.
- **Hindari JIT Abort (NYI) di Hot Path**: Gunakan `ngx.re.match(..., "jo")` (flag `j` = PCRE JIT, `o` = compile-once cache) alih-alih `string.match` berat, gunakan `table.concat` daripada konkatenasi string `..` dalam loop, dan hindari `pairs()` di loop paling panas (pakai array numerik `for i = 1, #t`).

## 4. Failure Modes & Mitigasi
- **`lua_shared_dict` Penuh (`no memory`)**: Data LRU tergusur lebih cepat dari ekspektasi -> pantau `free_space()` via endpoint metrik internal dan alokasikan ukuran memori cukup.
- **Koneksi Redis/HTTP Bocor**: Lupa memanggil `red:set_keepalive(...)` mengakibatkan port ephemeral habis (`TIME_WAIT`). Jangan pernah mengembalikan koneksi ke pool setelah terjadi timeout/network error — panggil `red:close()`!

## 5. Standar Output
- Sajikan konfigurasi `nginx.conf` + skrip Lua modular (strict `local`, `set_keepalive`, `ngx.re` ber-flag `jo`), strategi L1/L2 cache + `lua-resty-lock`, dan pengujian beban `wrk` / `openresty -t`.
