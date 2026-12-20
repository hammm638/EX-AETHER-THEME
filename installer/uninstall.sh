
#!/usr/bin/env bash
set -Eeuo pipefail
THEME_ID="ex-aether"
say() { printf '\n[EX AETHER] %s\n' "$*"; }
fail() { printf '[ FAIL ] %s\n' "$*" >&2; exit 1; }

if [[ -n "${PTERODACTYL_DIR:-}" ]]; then
  PANEL_DIR="${PTERODACTYL_DIR%/}"
elif [[ -f /var/www/pterodactyl/artisan ]]; then
  PANEL_DIR="/var/www/pterodactyl"
elif [[ -f /srv/pterodactyl/artisan ]]; then
  PANEL_DIR="/srv/pterodactyl"
else
  read -r -p "Masukkan direktori root Pterodactyl: " PANEL_DIR
  PANEL_DIR="${PANEL_DIR%/}"
fi

[[ -f "$PANEL_DIR/artisan" ]] || fail "artisan tidak ditemukan."
cd "$PANEL_DIR"
php artisan list --raw 2>/dev/null | grep -qx 'p:theme:reset' || fail "Theme reset command tidak tersedia."
read -r -p "Reset tema aktif ke tampilan bawaan dan hapus EX AETHER? [y/N]: " confirm
[[ "${confirm,,}" == "y" ]] || exit 0

php artisan p:theme:reset
rm -rf -- "$PANEL_DIR/themes/$THEME_ID"
say "EX AETHER dihapus. Tema panel dikembalikan ke tampilan bawaan."
say "Catatan: jika sebelumnya memakai tema lain, pasang kembali tema tersebut melalui Artisan."
