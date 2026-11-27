#!/usr/bin/env bash
# Installer darkrecon — salin ke ~/.local/bin dan cek dependency.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
TARGET="$BIN_DIR/darkrecon"

info() { printf '[i] %s\n' "$*"; }
ok()   { printf '[+] %s\n' "$*"; }
warn() { printf '[!] %s\n' "$*"; }

[ -f "$SRC_DIR/darkrecon" ] || { echo "darkrecon tidak ditemukan di $SRC_DIR" >&2; exit 1; }

info "memasang darkrecon ke $TARGET"
install -d "$BIN_DIR"
install -m 755 "$SRC_DIR/darkrecon" "$TARGET"
ok "terpasang: $TARGET"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "$BIN_DIR belum ada di PATH. Tambahkan: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

missing=0
for dep in bash curl python3; do
  if command -v "$dep" >/dev/null 2>&1; then
    ok "dependency: $dep"
  else
    warn "dependency hilang: $dep"
    missing=1
  fi
done

if command -v tor >/dev/null 2>&1; then
  ok "dependency: tor"
else
  warn "tor belum terpasang — lihat README bagian Instalasi Tor"
fi

if command -v gh >/dev/null 2>&1; then
  ok "opsional: gh"
else
  info "gh tidak ada — command gh/gh-code/gh-user tidak tersedia"
fi

if ss -ltn 2>/dev/null | grep -q '127.0.0.1:9050'; then
  ok "SOCKS Tor aktif di 127.0.0.1:9050"
else
  warn "SOCKS Tor belum listen di 127.0.0.1:9050 — jalankan: sudo systemctl start tor"
fi

[ "$missing" -eq 0 ] || warn "lengkapi dependency di atas sebelum memakai darkrecon"
ok "selesai. Coba: darkrecon tor"
