# Troubleshooting darkrecon

## 1. `SOCKS Tor 127.0.0.1:9050 tidak bisa dihubungi`

Cek apakah Tor listen:

```bash
ss -ltn | grep -E '9050|9150'
```

Kalau kosong:

```bash
sudo systemctl status tor
sudo systemctl start tor
```

Tor portable / Termux:

```bash
tor --SocksPort 127.0.0.1:9050 --DataDirectory ~/.tor-darkrecon
```

Kalau memakai Tor Browser, port-nya `9150`:

```bash
DARKRECON_SOCKS=127.0.0.1:9150 darkrecon tor
```

Uji SOCKS tanpa darkrecon:

```bash
curl -s --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip
```

Harus balas `{"IsTor":true,...}`.

## 2. `darkrecon tor` timeout / kosong

- Tor belum selesai bootstrap. Cek log:

  ```bash
  tail -f ~/.tor-darkrecon/tor.log        # instalasi portable
  sudo journalctl -u tor -f               # systemd
  ```

  Tunggu sampai `Bootstrapped 100%`.
- Jaringan memblokir Tor. Coba `obfs4`/bridge, atau jalankan Tor di mesin lain dan tunnel:

  ```bash
  ssh -N -L 9050:127.0.0.1:9050 user@HOST-TOR
  ```

## 3. `onion` balas `000` atau timeout

`000` = curl tidak mendapat status HTTP (situs mati, circuit lambat, atau halaman terlalu besar).

- Coba ulang 2–3 kali; circuit Tor berubah tiap request.
- Naikkan timeout di skrip (`curl -m 35`) kalau target lambat.
- Pastikan URL lengkap dengan `http://` dan `.onion` (v3, 56 karakter).

## 4. `dark` tidak ada hasil

Urutan diagnosis:

1. Pastikan Tor hidup: `darkrecon tor`.
2. Coba query umum: `darkrecon dark "ransomware group" 3`.
3. Cek engine secara langsung:

   ```bash
   curl -s --socks5-hostname 127.0.0.1:9050 \
     "http://tordexu73joywapk2txdr54jed4imqledpcvcuf75qsas2gwdgksvnyd.onion/search?q=test" \
     | head -50
   ```

   Kalau HTML-nya bukan halaman hasil (mis. captcha, 502, halaman kosong), engine sedang down atau alamatnya berubah.

### Engine berubah markup

Parser ada di dalam skrip, dekat komentar `# --- 1. Tordex`, `# --- 2. Tor66`, `# --- 3. DuckDuckGo`.

- **Tordex** mencari `div class="result..."`. Kalau markup berubah, simpan HTML dan sesuaikan regex:

  ```bash
  curl -s --socks5-hostname 127.0.0.1:9050 "$TORDEX/search?q=test" -o /tmp/tordex.html
  grep -o 'class="[^"]*result[^"]*"' /tmp/tordex.html | sort -u
  ```

- **Tor66** mencari `<b><a href='http://...onion'>`. Cek:

  ```bash
  curl -s --socks5-hostname 127.0.0.1:9050 "$TOR66/search?q=test" -o /tmp/tor66.html
  grep -o "<a href='http[^']*'" /tmp/tor66.html | head
  ```

- **DuckDuckGo HTML** mencari `result__a` / `result__snippet`. Kalau DDG membalas captcha, fallback ini juga kosong — itu normal, bukan bug skrip.

Kalau alamat onion berubah total, ganti konstanta di bagian atas skrip:

```bash
TORDEX="http://....onion"
TOR66="http://....onion"
```

Alamat terbaru bisa dicari lewat `darkrecon dark "tordex"` / `darkrecon dark "tor66"` (ironis, tapi berfungsi) atau directory onion publik.

## 5. `gh` gagal (`401`, `403`, `gh: command not found`)

```bash
gh auth status
gh auth login
```

- `gh search code` wajib login; tanpa token akan `403`.
- Scope default (`repo`, `read:org`, `gist`, `workflow`) cukup. Kalau organisasi memakai SSO: `gh auth refresh -s read:org`.
- Rate limit: `gh api rate_limit`.

Baris `Working...` yang muncul adalah spinner `gh` ke stderr — bukan error.

## 6. Output terpotong / tidak rapi

- `DESC` memang dipotong oleh skrip agar satu baris tidak terlalu panjang.
- `ISI` pada `onion` dibatasi 600 karakter pertama.
- Untuk menyimpan output utuh: `darkrecon dark "query" 12 | tee hasil.txt`.

## 7. Termux

```bash
pkg install -y tor curl python gh
tor --SocksPort 127.0.0.1:9050 &
darkrecon tor
```

Tidak ada systemd di Termux — jalankan `tor` di sesi terpisah atau `nohup tor ... &`.

## 8. Debug

```bash
bash -x darkrecon dark "ransomware group" 3
```

Lihat request curl, engine yang dipakai, dan output parser. Kirim potongan log saat melaporkan bug.
