# darkrecon

OSINT darkweb lewat Tor + pencarian GitHub. Satu skrip Bash, tanpa dependency Python eksternal (cukup stdlib), output teks siap di-pipe.

```console
$ darkrecon dark "ransomware group" 3
URL   : http://darkzqtmbdeauwq5mzcmgeeuhet42fhfjj4p5wbak3ofx2yqgecoeqyd.onion/d/ransomware-group-sites
JUDUL : Ransomware Group Sites - DarkSearch
DESC  : A very slight and simple website listing active leak sites of ransomware groups...
```

![darkrecon dark](screenshots/02-dark-search.png)

## Fitur

- **`tor`** — cek jalur Tor: exit IP + status `IsTor`.
- **`dark`** — pencarian darkweb dengan rantai fallback **Tordex → Tor66 → DuckDuckGo HTML**, semua lewat SOCKS5 Tor. Jumlah hasil bisa dibatasi (`darkrecon dark "<query>" 3`).
- **`onion`** — ambil ringkasan halaman `.onion`: judul, meta description, potongan isi.
- **`gh`** — cari repo GitHub (nama, deskripsi, bintang, update terakhir).
- **`gh-code`** — cari kode di GitHub (butuh `gh auth login`).
- **`gh-user`** — profil publik user/org + repo teratas.
- **Preflight SOCKS** — kalau Tor belum jalan, error jelas sebelum request menggantung.
- **`DARKRECON_SOCKS`** — override alamat SOCKS5 (mis. Tor Browser di `9150`).
- **Tanpa database, tanpa API key** — cukup `curl` + `python3` + Tor.

## Struktur repo

```text
darkrecon/
├── darkrecon                 # skrip utama
├── install.sh                # installer ke ~/.local/bin
├── README.md
├── CHANGELOG.md
├── LICENSE
├── docs/
│   └── TROUBLESHOOTING.md
└── screenshots/
    ├── 01-tor-status.png
    ├── 02-dark-search.png
    ├── 03-onion-fetch.png
    ├── 04-github-search.png
    ├── 05-github-user.png
    └── 06-help.png
```

## Prasyarat

| Komponen | Wajib | Keterangan |
|---|---|---|
| `bash` | ya | skrip memakai array + `/dev/tcp` |
| `curl` | ya | semua request HTTP/SOCKS |
| `python3` | ya | parsing HTML (stdlib saja) |
| `tor` | ya | endpoint SOCKS5 `127.0.0.1:9050` |
| `gh` | opsional | hanya untuk `gh`, `gh-code`, `gh-user` |

Cek cepat:

```bash
bash --version | head -1
curl --version | head -1
python3 --version
tor --version | head -1
gh --version | head -1        # opsional
```

## Instalasi

### 1. Pasang dan jalankan Tor

**Debian / Ubuntu / Kali**

```bash
sudo apt update
sudo apt install -y tor
sudo systemctl enable --now tor
```

**Arch / Manjaro**

```bash
sudo pacman -S --needed tor
sudo systemctl enable --now tor
```

**Fedora / RHEL**

```bash
sudo dnf install -y tor
sudo systemctl enable --now tor
```

**macOS (Homebrew)**

```bash
brew install tor
brew services start tor
```

**Termux (Android)**

```bash
pkg update && pkg install -y tor curl python
tor --SocksPort 127.0.0.1:9050 &
```

**Tanpa systemd / tor portable**

```bash
mkdir -p ~/.tor-darkrecon
tor --SocksPort 127.0.0.1:9050 \
    --DataDirectory ~/.tor-darkrecon \
    --Log "notice file ~/.tor-darkrecon/tor.log"
```

Verifikasi port SOCKS:

```bash
ss -ltn | grep 9050
# LISTEN 0 4096 127.0.0.1:9050 0.0.0.0:*
```

Kalau memakai **Tor Browser**, port default-nya `9150` — lihat bagian [Konfigurasi](#konfigurasi).

### 2. Pasang darkrecon

Dari folder repo:

```bash
git clone https://github.com/gustiakmal52/darkrecon.git darkrecon
cd darkrecon
./install.sh
```

`install.sh` menyalin skrip ke `~/.local/bin/darkrecon` (mode `755`) dan mengecek dependency.

Manual, tanpa installer:

```bash
install -d ~/.local/bin
install -m 755 darkrecon ~/.local/bin/darkrecon
```

Pastikan `~/.local/bin` ada di `PATH`:

```bash
grep -q '\.local/bin' ~/.bashrc || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
exec bash
command -v darkrecon
```

### 3. GitHub CLI (opsional)

```bash
# Debian/Ubuntu (repo resmi GitHub)
sudo apt install -y gh

# Arch
sudo pacman -S --needed github-cli

# macOS
brew install gh

gh auth login
gh auth status
```

`gh search code` mewajibkan autentikasi. Scope default `gh auth login` (`repo`, `read:org`, `gist`, `workflow`) sudah cukup.

### 4. Verifikasi

```bash
darkrecon tor
```

```json
{"IsTor":true,"IP":"92.246.84.133"}
```

![status Tor](screenshots/01-tor-status.png)

Kalau muncul `{"IsTor":false,...}` atau error SOCKS, lihat [Troubleshooting](#troubleshooting).

## Cara pakai

### `darkrecon tor` — status Tor

```bash
darkrecon tor
```

Mengembalikan JSON dari `check.torproject.org`:

```json
{"IsTor":true,"IP":"92.246.84.133"}
```

IP berubah tiap circuit baru — normal.

### `darkrecon dark "<query>" [max]` — pencarian darkweb

```bash
darkrecon dark "ransomware group"
darkrecon dark "ransomware group" 3     # batasi 3 hasil
```

Alur engine (fallback otomatis kalau engine sebelumnya kosong/gagal):

1. **Tordex** — index darkweb murni.
2. **Tor66** — directory/search engine.
3. **DuckDuckGo HTML** — fallback campuran clearnet + onion.

Contoh output:

```text
URL   : http://darkzqtmbdeauwq5mzcmgeeuhet42fhfjj4p5wbak3ofx2yqgecoeqyd.onion/d/ransomware-group-sites
JUDUL : Ransomware Group Sites - DarkSearch
DESC  : A very slight and simple website listing active leak sites of ransomware groups...
------------------------------------------------------------
URL   : http://hackerl2kbkh45lakwjwcpgly4ylfz5iiijqd5gudkaekq322cvgl3qd.onion/news/137-deadlock-ransomware-uses-polygon-smart-contracts-to-make-extortion-infra-harder
JUDUL : DeadLock Ransomware Uses Polygon Smart Contracts to Make Extortion Infra Harder to Disrupt
DESC  : The ransomware group known as DeadLock has been observed using decentralized infrastructure...
------------------------------------------------------------
```

![pencarian darkweb](screenshots/02-dark-search.png)

Default `max` = 12. Output selalu `URL`, `JUDUL`, `DESC`, lalu garis pemisah — aman untuk di-pipe:

```bash
darkrecon dark "ransomware group" 12 | tee hasil-dark.txt
darkrecon dark "ransomware group" 12 | grep -i onion
```

### `darkrecon onion "<url.onion>"` — ringkasan halaman onion

```bash
darkrecon onion "http://ransomlookumjrc6erzqn467lkcu2t5h4enjzfigvsxrrktxicysi2yd.onion/"
```

```text
JUDUL : RansomLook — Open ransomware intelligence
DESC  : Open, searchable ransomware group intelligence with live stats, posts and an API.
ISI   : RansomLook — Open ransomware intelligence RansomLook Data Recent Browse Trending...
```

![ringkasan onion](screenshots/03-onion-fetch.png)

Yang diambil hanya `<title>`, `<meta name="description">`, dan teks halaman (tag dibuang, spasi dirapikan). Halaman yang butuh JavaScript berat bisa menghasilkan `ISI` minim.

### `darkrecon gh "<query>"` — cari repo GitHub

```bash
darkrecon gh "darkweb osint"
```

```text
The-Osint-Toolbox/Darkweb-OSINT  ⭐153  (2026-11-24T20:53:23Z)
  DarkWeb Resources
webdragon63/Inspy  ⭐23  (2026-11-19T14:13:40Z)
  An Advanced Darkweb OSINT Tool
...
```

![pencarian GitHub](screenshots/04-github-search.png)

### `darkrecon gh-code "<query>"` — cari kode GitHub

```bash
darkrecon gh-code "onion address"
```

```text
user/repo :: path/ke/file.py
```

Butuh `gh auth login`. Hasil dibatasi 10.

### `darkrecon gh-user "<username>"` — profil + repo publik

```bash
darkrecon gh-user "The-Osint-Toolbox"
```

```json
{"bio":"The-OSINT-Toolbox by CQCore.","blog":"https://www.cqcore.uk/","company":null,"created_at":"2023-03-18T11:42:41Z","followers":1552,"location":null,"login":"The-Osint-Toolbox","name":"CQCore","public_repos":35,"twitter_username":"cqcore"}
--- repo top ---
The-Osint-Toolbox/Telegram-OSINT  ⭐2100  In-depth repository of Telegram OSINT resources...
```

![profil GitHub](screenshots/05-github-user.png)

### `darkrecon help` / `darkrecon version`

```bash
darkrecon help
darkrecon version    # darkrecon 1.2.0
```

![help](screenshots/06-help.png)

## Konfigurasi

### Port SOCKS berbeda

Default `127.0.0.1:9050`. Untuk Tor Browser (`9150`) atau tunnel SSH:

```bash
DARKRECON_SOCKS=127.0.0.1:9150 darkrecon tor
```

Jadikan permanen:

```bash
echo 'export DARKRECON_SOCKS=127.0.0.1:9150' >> ~/.bashrc
```

### Tor di mesin lain (SSH tunnel)

```bash
ssh -N -L 9050:127.0.0.1:9050 user@HOST-TOR
darkrecon tor
```

### Pipeline

```bash
# simpan hasil
darkrecon dark "ransomware group" 12 > hasil.txt

# filter judul
darkrecon dark "ransomware group" 12 | grep '^JUDUL'

# gabung pencarian GitHub + darkweb
{ darkrecon dark "ransomware group" 5; darkrecon gh "ransomware osint"; } > gabungan.txt
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
|---|---|---|
| `SOCKS Tor 127.0.0.1:9050 tidak bisa dihubungi` | Tor belum jalan / port beda | `sudo systemctl start tor`, cek `ss -ltn \| grep 9050` |
| `darkrecon tor` kosong / timeout | circuit belum siap / koneksi diblokir | tunggu bootstrap 100%, cek log Tor |
| `onion` balas `000` atau timeout | situs mati atau lambat | coba lagi, naikkan `-m`, ganti target |
| `dark` → `(tidak ada hasil...)` | engine berubah markup / query terlalu spesifik | coba query lain, cek [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) |
| `gh` → `401`/`403` | belum login / scope kurang | `gh auth login`, `gh auth status` |
| `gh` menampilkan `Working...` | spinner `gh` ke stderr | normal, tidak memengaruhi output |
| `unrecognized_model` di Claude Code | bukan error `darkrecon` | abaikan; tidak terkait tool ini |

Debug cepat:

```bash
bash -x darkrecon dark "ransomware group" 3
```

Detail per kasus: **[docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)**.

## Uninstall

```bash
rm -f ~/.local/bin/darkrecon
# opsional: hapus data Tor portable
rm -rf ~/.tor-darkrecon
```

## Catatan engine

Alamat onion dan markup engine bisa berubah sewaktu-waktu. Konstanta ada di bagian atas skrip:

```bash
TORDEX="http://tordexu73joywapk2txdr54jed4imqledpcvcuf75qsas2gwdgksvnyd.onion"
TOR66="http://tor66sewebgixwhcqfnp5inzp5x5uohhdy3kvtnyfxc2e5mxiuh34iid.onion"
```

Kalau hasil selalu kosong padahal `darkrecon tor` normal, engine kemungkinan mengganti markup — lihat cara mendiagnosis dan memperbarui parser di [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md#engine-berubah-markup).

## Lisensi

MIT — lihat [LICENSE](LICENSE).
