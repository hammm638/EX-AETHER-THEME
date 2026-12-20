
#!/usr/bin/env bash
set -Eeuo pipefail

THEME_ID="ex-aether"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
SOURCE_THEME="$PACKAGE_DIR/theme/$THEME_ID"

say()  { printf '\n[EX AETHER] %s\n' "$*"; }
good() { printf '[  OK  ] %s\n' "$*"; }
warn() { printf '[ WARN ] %s\n' "$*" >&2; }
fail() { printf '[ FAIL ] %s\n' "$*" >&2; exit 1; }

[[ -f /etc/os-release ]] && . /etc/os-release
OS_NAME="${PRETTY_NAME:-Unknown Linux}"
ARCH="$(uname -m 2>/dev/null || echo unknown)"

say "EX AETHER THEME Installer 1.0.0"
say "Detected OS: $OS_NAME"
say "Architecture: $ARCH"
say "This installer does not install OS packages; it uses PHP and Artisan already provided by the panel."

[[ -d "$SOURCE_THEME" ]] || fail "Folder tema tidak ditemukan: $SOURCE_THEME"
[[ -f "$SOURCE_THEME/theme.json" && -f "$SOURCE_THEME/tokens.css" ]] || fail "File tema tidak lengkap."

DEFAULT_PANEL="/var/www/pterodactyl"
if [[ -n "${PTERODACTYL_DIR:-}" ]]; then
  PANEL_DIR="$PTERODACTYL_DIR"
elif [[ -f "$DEFAULT_PANEL/artisan" ]]; then
  PANEL_DIR="$DEFAULT_PANEL"
elif [[ -f "/srv/pterodactyl/artisan" ]]; then
  PANEL_DIR="/srv/pterodactyl"
else
  read -r -p "Masukkan direktori root Pterodactyl (contoh /var/www/pterodactyl): " PANEL_DIR
fi

PANEL_DIR="${PANEL_DIR%/}"
[[ -n "$PANEL_DIR" && -f "$PANEL_DIR/artisan" ]] || fail "artisan tidak ditemukan. Pastikan direktori panel benar."
[[ -f "$PANEL_DIR/composer.json" ]] || fail "composer.json tidak ditemukan. Ini mungkin bukan root panel."

cd "$PANEL_DIR"

if [[ "$(id -u)" -ne 0 ]]; then
  warn "Jalankan dengan sudo agar backup dan ownership dapat dikelola dengan benar."
  read -r -p "Lanjutkan tanpa root? [y/N]: " ans
  [[ "${ans,,}" == "y" ]] || exit 1
fi

PHP_BIN="$(command -v php || true)"
[[ -n "$PHP_BIN" ]] || fail "PHP tidak ditemukan di PATH."

say "Memeriksa dukungan theme command resmi..."
if ! php artisan list --raw 2>/dev/null | grep -qx 'p:theme:list'; then
  cat >&2 <<'EOF'
[ FAIL ] Theme API resmi tidak ditemukan.
EX AETHER 1.0.0 memakai sistem tema bawaan Pterodactyl 2.x.
Installer tidak akan mengubah file frontend secara paksa pada panel 1.x.
Gunakan panel yang menyediakan perintah p:theme:list, p:theme:apply, dan p:theme:reset.
EOF
  exit 2
fi

php artisan p:theme:list >/dev/null 2>&1 || fail "Perintah theme list gagal. Periksa versi dan kondisi panel."
good "Panel menyediakan sistem tema resmi."

BACKUP_ROOT="/var/backups"
if [[ ! -d "$BACKUP_ROOT" || ! -w "$BACKUP_ROOT" ]]; then
  BACKUP_ROOT="$PANEL_DIR/storage"
fi
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/ex-aether-$STAMP"
mkdir -p "$BACKUP_DIR"

# Save the theme folder if this theme already exists.
if [[ -d "$PANEL_DIR/themes/$THEME_ID" ]]; then
  cp -a "$PANEL_DIR/themes/$THEME_ID" "$BACKUP_DIR/theme-folder"
fi

# Save the currently published theme assets, if any.
if [[ -f "$PANEL_DIR/public/assets/theme.css" ]]; then
  cp -a "$PANEL_DIR/public/assets/theme.css" "$BACKUP_DIR/previous-theme.css"
  touch "$BACKUP_DIR/had-theme-css"
fi
if [[ -d "$PANEL_DIR/public/assets/theme" ]]; then
  cp -a "$PANEL_DIR/public/assets/theme" "$BACKUP_DIR/previous-theme-assets"
  touch "$BACKUP_DIR/had-theme-assets"
fi
printf '%s\n' "$PANEL_DIR" > "$BACKUP_DIR/panel-path"
good "Backup dibuat: $BACKUP_DIR"

mkdir -p "$PANEL_DIR/themes"
if [[ -d "$PANEL_DIR/themes/$THEME_ID" ]]; then
  rm -rf -- "$PANEL_DIR/themes/$THEME_ID"
fi
cp -a "$SOURCE_THEME" "$PANEL_DIR/themes/$THEME_ID"

# Apply only through the official Artisan theme command.
if ! php artisan p:theme:apply "$THEME_ID"; then
  warn "Apply gagal. Mengembalikan file tema yang sebelumnya terpasang."
  rm -rf -- "$PANEL_DIR/themes/$THEME_ID"
  if [[ -d "$BACKUP_DIR/theme-folder" ]]; then
    cp -a "$BACKUP_DIR/theme-folder" "$PANEL_DIR/themes/$THEME_ID"
  fi
  if [[ -f "$BACKUP_DIR/previous-theme.css" ]]; then
    cp -a "$BACKUP_DIR/previous-theme.css" "$PANEL_DIR/public/assets/theme.css"
  fi
  if [[ -d "$BACKUP_DIR/previous-theme-assets" ]]; then
    rm -rf -- "$PANEL_DIR/public/assets/theme"
    cp -a "$BACKUP_DIR/previous-theme-assets" "$PANEL_DIR/public/assets/theme"
  fi
  fail "Pemasangan gagal; backup tersedia di $BACKUP_DIR"
fi

# Match the web-server account where possible; do not guess a user.
if [[ -d "$PANEL_DIR/themes/$THEME_ID" && -n "${SUDO_USER:-}" ]]; then
  chown -R "$SUDO_USER":"$(id -gn "$SUDO_USER" 2>/dev/null || echo "$SUDO_USER")" "$PANEL_DIR/themes/$THEME_ID" 2>/dev/null || true
fi

good "EX AETHER berhasil diterapkan."
say "Panel: $PANEL_DIR"
say "Theme ID: $THEME_ID"
say "Backup: $BACKUP_DIR"
say "Muat ulang browser (hard refresh) untuk melihat perubahan."
say "Untuk kembali ke tampilan bawaan: cd '$PANEL_DIR' && php artisan p:theme:reset"
