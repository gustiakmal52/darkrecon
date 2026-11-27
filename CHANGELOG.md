# Changelog

## 1.2.0 — 2026-11-27

- Perbaikan endpoint engine: alamat Tordex dan Tor66 yang lama sudah mati, diganti alamat aktif.
- Parser Tordex diperbarui (`div.result`), parser Tor66 diperbarui (href single-quote), fallback DuckDuckGo dipertahankan.
- Preflight SOCKS (`require_tor`) + pesan error yang jelas.
- Env `DARKRECON_SOCKS` untuk override host:port SOCKS5.
- Command `dark` menerima batas hasil: `darkrecon dark "<query>" [max]` (default 12).
- Tambah `version` dan `help`; exit code konsisten.
- Dokumentasi lengkap + 6 screenshot hasil eksekusi nyata.

## 1.0.0 — 2025

- Rilis awal: `tor`, `dark`, `onion`, `gh`, `gh-code`, `gh-user`.
