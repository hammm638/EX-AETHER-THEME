# EX AETHER THEME 1.1.0 - core bersama (install.sh standalone dan EX Installer bot)
# Hook yang harus tersedia sebelum file ini di-source:
#   PD (root panel), EXA_SRC (folder theme/), have, ver_ge, panel_version
# Hook opsional: exa_report <OK|WARN|FAIL> <label> <detail>
# Jaminan: tidak pernah menyentuh database, .env, atau storage. Perubahan hanya pada
#   tailwind.config.js (blok bertanda), wrapper.blade.php (blok bertanda), public/themes, public/assets (build).

EXA_ID="ex-aether"
EXA_VER="1.1.0"
EXA_TW="tailwind.config.js"
EXA_BLADE_REL="resources/views/templates/wrapper.blade.php"
EXA_BK="${EXA_BK:-/root/ex-backup/ex-aether-state}"
EXA_ST="${EXA_ST:-/root/.ex-installer}"
EXA_LOG="${EXA_LOG:-/dev/null}"
EXA_MODE="none"; EXA_FAILS=(); EXA_OUT=()

exa_chk() { # exa_chk OK|WARN|FAIL "label" "detail"
  local ic
  case "$1" in OK) ic="[ OK ]" ;; WARN) ic="[WARN]" ;; *) ic="[FAIL]" ;; esac
  EXA_OUT+=("$ic $2 : $3")
  if declare -F exa_report >/dev/null 2>&1; then exa_report "$1" "$2" "$3"; fi
  if [ "$1" = FAIL ]; then EXA_FAILS+=("$2: $3"); fi
  return 0
}

exa_mem_mb()  { awk '/^MemAvailable:/{a=$2} /^SwapFree:/{s=$2} END{printf "%d", (a+s)/1024}' /proc/meminfo 2>/dev/null || echo 0; }
exa_free_mb() { df -Pm "$1" 2>/dev/null | awk 'NR==2{print $4}' || echo 0; }
exa_node_major() { node -v 2>/dev/null | sed 's/^v//;s/\..*//' || echo 0; }

# ------------------------------------------------------------------ pemeriksaan kompatibilitas
exa_check() {
  local pv major phpv lst nm free mem blade
  EXA_MODE="none"; EXA_FAILS=(); EXA_OUT=()
  if [ -f "$PD/artisan" ] && [ -f "$PD/composer.json" ]; then exa_chk OK "Panel" "ditemukan di $PD"
  else exa_chk FAIL "Panel" "artisan/composer.json tidak ada di $PD"; return 0; fi
  if ! have php; then exa_chk FAIL "PHP" "tidak ditemukan di PATH"; return 0; fi
  pv=$(panel_version || true); major="${pv%%.*}"
  if [ -n "$pv" ]; then exa_chk OK "Versi Panel" "$pv"; else exa_chk WARN "Versi Panel" "tidak terbaca dari config/app.php"; fi
  phpv=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;' 2>/dev/null || echo 0)
  if [ -w "$PD" ] && [ -w "$PD/public" ]; then exa_chk OK "Izin tulis" "folder Panel dan public dapat ditulis"
  else exa_chk FAIL "Izin tulis" "folder Panel/public tidak dapat ditulis (jalankan sebagai root)"; fi

  lst=$( cd "$PD" && php artisan list --raw 2>/dev/null || true )
  case "$lst" in *p:theme:list*) ;; *)
    case "$pv" in ''|canary*|dev*)
      if [ -d "$PD/resources/scripts" ] && [ -f "$PD/$EXA_TW" ]; then
        major=1; exa_chk WARN "Versi Panel" "'${pv:-kosong}' bukan nomor rilis; diperlakukan sebagai 1.x dari struktur file"
      fi ;; esac ;; esac
  case "$lst" in
    *p:theme:list*p:theme:apply*|*p:theme:apply*p:theme:list*)
      case "$lst" in *p:theme:reset*) EXA_MODE="official" ;; esac ;;
  esac

  if [ "$EXA_MODE" = official ]; then
    exa_chk OK "Mode" "sistem tema resmi Pterodactyl (p:theme:list/apply/reset)"
    if ver_ge "$phpv" 8.2; then exa_chk OK "PHP" "$phpv"; else exa_chk FAIL "PHP" "$phpv, tema resmi butuh PHP >= 8.2"; fi
    if ( cd "$PD" && php artisan p:theme:list >/dev/null 2>&1 ); then exa_chk OK "p:theme:list" "berjalan normal"
    else exa_chk FAIL "p:theme:list" "gagal dijalankan, periksa kondisi Panel"; fi
  elif [ "$major" = 1 ]; then
    EXA_MODE="build"
    exa_chk OK "Mode" "Pterodactyl 1.x: palet Tailwind + rebuild frontend + CSS overlay (tanpa API tema)"
    case "$pv" in
      1.15.*) exa_chk OK "Dukungan versi" "1.15.x (versi target pengujian)" ;;
      *)      exa_chk WARN "Dukungan versi" "target 1.15.1, Panel ${pv}: lanjut hanya bila struktur file cocok" ;;
    esac
    if ver_ge "$phpv" 8.1; then exa_chk OK "PHP" "$phpv"; else exa_chk FAIL "PHP" "$phpv, Panel 1.x butuh PHP >= 8.1"; fi
    if [ -f "$PD/$EXA_TW" ] && grep -q 'module.exports' "$PD/$EXA_TW" 2>/dev/null; then exa_chk OK "$EXA_TW" "ditemukan (CommonJS)"
    else exa_chk FAIL "$EXA_TW" "tidak ada atau bukan CommonJS, palet tidak bisa diterapkan dengan aman"; fi
    if [ -f "$PD/package.json" ] && grep -q '"build:production"' "$PD/package.json" 2>/dev/null; then exa_chk OK "Script build" "build:production tersedia"
    else exa_chk FAIL "Script build" "build:production tidak ada di package.json"; fi
    if [ -d "$PD/resources/scripts" ]; then exa_chk OK "Source frontend" "resources/scripts ada"
    else exa_chk FAIL "Source frontend" "resources/scripts tidak ada (Panel hasil rilis tanpa source tidak bisa di-build)"; fi
    blade="$PD/$EXA_BLADE_REL"
    if [ -f "$blade" ] && grep -qi '</head>' "$blade" 2>/dev/null; then exa_chk OK "Template layout" "wrapper.blade.php siap untuk CSS overlay"
    else exa_chk WARN "Template layout" "wrapper.blade.php tidak cocok, CSS overlay dilewati (warna tetap lewat palet)"; fi
    if have node; then
      nm=$(exa_node_major)
      case "$nm" in ''|*[!0-9]*) nm=0 ;; esac
      if [ "$nm" -ge 16 ] && [ "$nm" -le 22 ]; then exa_chk OK "Node.js" "$(node -v 2>/dev/null)"
      elif [ "$nm" -ge 16 ]; then exa_chk WARN "Node.js" "$(node -v 2>/dev/null), lebih baru dari yang diuji (16-22)"
      elif [ "${EXA_AUTO_NODE:-0}" = 1 ]; then exa_chk WARN "Node.js" "$(node -v 2>/dev/null) terlalu lama, akan diganti otomatis"
      else exa_chk FAIL "Node.js" "$(node -v 2>/dev/null) terlalu lama, butuh Node 16-22"; fi
    elif [ "${EXA_AUTO_NODE:-0}" = 1 ]; then exa_chk OK "Node.js" "belum ada, akan dipasang otomatis"
    else exa_chk FAIL "Node.js" "belum terpasang (butuh Node 16-22 untuk build)"; fi
    if have yarn; then exa_chk OK "Yarn" "$(yarn -v 2>/dev/null)"
    elif [ "${EXA_AUTO_NODE:-0}" = 1 ]; then exa_chk OK "Yarn" "belum ada, akan dipasang otomatis"
    else exa_chk FAIL "Yarn" "belum terpasang (npm install -g yarn)"; fi
    free=$(exa_free_mb "$PD"); case "$free" in ''|*[!0-9]*) free=0 ;; esac
    if [ -d "$PD/node_modules" ]; then nm=700; else nm=1500; fi
    if [ "$free" -ge "$nm" ]; then exa_chk OK "Disk kosong" "${free} MB (butuh >= ${nm} MB)"
    else exa_chk FAIL "Disk kosong" "${free} MB, butuh >= ${nm} MB untuk node_modules dan build"; fi
    mem=$(exa_mem_mb); case "$mem" in ''|*[!0-9]*) mem=0 ;; esac
    if [ "$mem" -ge 2000 ]; then exa_chk OK "RAM+swap tersedia" "${mem} MB"
    elif [ "$mem" -ge 900 ]; then exa_chk WARN "RAM+swap tersedia" "${mem} MB, build webpack bisa gagal (kurang memori); tambahkan swap bila perlu"
    else exa_chk FAIL "RAM+swap tersedia" "${mem} MB, terlalu kecil untuk build webpack (butuh >= 900 MB)"; fi
    if grep -rqi 'neobrutal' "$PD/package.json" "$PD/resources/scripts" 2>/dev/null; then
      exa_chk WARN "Tema lain" "NeoBrutalis terdeteksi: palet warna akan ditimpa EX AETHER (uninstall memulihkan backup)"
    fi
  else
    exa_chk FAIL "Mode" "Panel ${pv:-?} tidak punya API tema resmi dan bukan 1.x: tidak didukung"
  fi

  if [ -f "$EXA_ST/theme-exaether.installed" ] || grep -q 'EX-AETHER:BEGIN' "$PD/$EXA_TW" 2>/dev/null || [ -d "$PD/themes/$EXA_ID" ]; then
    exa_chk WARN "Status" "EX AETHER sudah terpasang, akan dipasang ulang"
  else exa_chk OK "Status" "belum terpasang"; fi
  exa_chk OK "Keamanan data" "database, .env, dan storage tidak diubah"
  return 0
}

# ------------------------------------------------------------------ edit file (blok bertanda)
exa_strip() { # hapus blok EX-AETHER:BEGIN..END dari sebuah file
  [ -f "$1" ] || return 0
  grep -q 'EX-AETHER:BEGIN' "$1" 2>/dev/null || return 0
  sed -i '/EX-AETHER:BEGIN/,/EX-AETHER:END/d' "$1"
}

exa_cfg_add() { # tambahkan palet ke tailwind.config.js
  local f="$PD/$EXA_TW"
  exa_strip "$f"
  [ -z "$(tail -c1 "$f" 2>/dev/null)" ] || echo >> "$f"
  cat "$EXA_SRC/ex-aether-1x/palette.js" >> "$f"
}

exa_cfg_validate() { # butuh node_modules (tailwindcss/colors): palet harus benar-benar terbaca
  ( cd "$PD" && node -e '
    var c = require("./tailwind.config.js"), t = c.theme || {};
    var s = [t.extend && t.extend.colors, t.colors].filter(Boolean);
    var ok = s.length > 0 && s.some(function (x) { var g = x.gray || x.neutral; return g && g[700] === "#1a2740" && g[900] === "#0b1220"; });
    process.exit(ok ? 0 : 1);' ) >>"$EXA_LOG" 2>&1
}

exa_apply_css() { # salin CSS overlay dan pasang <link> di wrapper.blade.php; return 1 bila layout tidak cocok
  local blade="$PD/$EXA_BLADE_REL" blk tmp
  mkdir -p "$PD/public/themes/$EXA_ID"
  cp "$EXA_SRC/ex-aether-1x/ex-aether.css" "$PD/public/themes/$EXA_ID/ex-aether.css"
  chmod 644 "$PD/public/themes/$EXA_ID/ex-aether.css"
  [ -f "$blade" ] && grep -qi '</head>' "$blade" || return 1
  exa_strip "$blade"
  blk=$(mktemp); tmp=$(mktemp)
  {
    echo '{{-- EX-AETHER:BEGIN --}}'
    echo "<link rel=\"stylesheet\" href=\"{{ asset('themes/$EXA_ID/ex-aether.css') }}?v=$EXA_VER\">"
    echo '{{-- EX-AETHER:END --}}'
  } > "$blk"
  awk -v blk="$blk" '{ if (!d && tolower($0) ~ /<\/head>/) { while ((getline l < blk) > 0) print l; d = 1 } print }' "$blade" > "$tmp"
  grep -q 'EX-AETHER:BEGIN' "$tmp" || { rm -f "$blk" "$tmp"; return 1; }
  cat "$tmp" > "$blade"
  rm -f "$blk" "$tmp"
  return 0
}

# ------------------------------------------------------------------ backup & rollback
exa_backup_state() { # simpan kondisi asli (sekali): config, layout, public/assets
  mkdir -p "$EXA_BK"; chmod 700 "$EXA_BK"
  if grep -q 'EX-AETHER:BEGIN' "$PD/$EXA_TW" 2>/dev/null && [ -f "$EXA_BK/assets-orig.tar.gz" ]; then
    return 0   # pemasangan ulang: backup asli dari pemasangan pertama dipertahankan
  fi
  exa_strip "$PD/$EXA_TW"; exa_strip "$PD/$EXA_BLADE_REL"
  cp -a "$PD/$EXA_TW" "$EXA_BK/tailwind.config.js.orig"
  if [ -f "$PD/$EXA_BLADE_REL" ]; then cp -a "$PD/$EXA_BLADE_REL" "$EXA_BK/wrapper.blade.php.orig"; fi
  rm -f "$EXA_BK/assets-orig.tar.gz"
  if [ -d "$PD/public/assets" ]; then tar -C "$PD/public" -czf "$EXA_BK/assets-orig.tar.gz" assets || return 1; fi
  panel_version > "$EXA_BK/panel-version" 2>/dev/null || true
  return 0
}

exa_restore_assets() { # kembalikan public/assets dari backup tanpa jendela kosong
  local t="$PD/public/.exa-restore"
  [ -f "$EXA_BK/assets-orig.tar.gz" ] || return 1
  rm -rf -- "$t"; mkdir -p "$t"
  tar -C "$t" -xzf "$EXA_BK/assets-orig.tar.gz" || { rm -rf -- "$t"; return 1; }
  [ -d "$t/assets" ] || { rm -rf -- "$t"; return 1; }
  rm -rf -- "$PD/public/.assets-bad"
  [ ! -d "$PD/public/assets" ] || mv "$PD/public/assets" "$PD/public/.assets-bad"
  mv "$t/assets" "$PD/public/assets"
  rm -rf -- "$t" "$PD/public/.assets-bad"
  return 0
}

exa_rollback() { # kembali ke kondisi sebelum pemasangan (build/css); tidak menyentuh DB/.env
  exa_strip "$PD/$EXA_TW"; exa_strip "$PD/$EXA_BLADE_REL"
  rm -rf -- "$PD/public/themes/$EXA_ID"; rmdir "$PD/public/themes" 2>/dev/null || true
  exa_restore_assets || true
}

exa_verify_assets() { # palet EX AETHER harus muncul di hasil build
  grep -rliE '1a2740|121c30|6b9cff' "$PD/public/assets" >/dev/null 2>&1
}

exa_nodeopt() {
  local o="--max-old-space-size=2048"
  if node --openssl-legacy-provider -e 0 >/dev/null 2>&1; then o="--openssl-legacy-provider $o"; fi
  echo "$o"
}
exa_yarn_install_run() { ( cd "$PD" && export NODE_OPTIONS="$(exa_nodeopt)" && { yarn install --frozen-lockfile >"$EXA_LOG" 2>&1 || yarn install >"$EXA_LOG" 2>&1; } ); }
exa_build_run()        { ( cd "$PD" && export NODE_OPTIONS="$(exa_nodeopt)" && yarn build:production >"$EXA_LOG" 2>&1 ); }
