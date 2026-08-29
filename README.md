ULUM GTPS — WEBSITE TOKO ONLINE
===============================

Struktur situs (folder `site/`, dipakai Netlify sebagai folder publish):
- index.html   : halaman utama (katalog, keranjang, checkout QRIS, admin)
- style.css    : desain dark purple gaming
- script.js    : katalog, keranjang, pesanan, akun, rating & komentar
- qris-ulum-store.jpg : gambar QRIS untuk halaman pembayaran
- 404.html     : redirect ke halaman utama
- download/Auto_Growch_GTFY.lua : file produk yang bisa diunduh
- .nojekyll    : penanda statis untuk hosting

README.txt di dalam folder `site/` berisi info singkat + kredensial admin demo.

FITUR VERSI INI
- Katalog produk dengan keranjang (localStorage browser).
- Checkout QRIS: satu produk Rp15.000 per pesanan, gambar QRIS ditampilkan.
- Halaman Rating & Komentar komunitas (localStorage browser).
- Panel Admin (username/password admin) untuk kelola produk, atur QRIS,
  dan melihat/menandai lunas pesanan.
- Akun login/register sederhana (localStorage browser).

CATATAN PENTING UNTUK VERSI PRODUKSI
Website ini masih frontend demo. Form checkout belum memproses uang sungguhan
dan status "berhasil" hanya tampilan. Admin, pesanan, akun, dan komentar
disimpan di localStorage browser (per perangkat). Untuk toko sungguhan:
- Backend/server untuk membuat order dan memverifikasi pembayaran.
- Payment gateway (QRIS/e-wallet/bank) dengan webhook yang diverifikasi server.
- Penyimpanan file di server/private object storage.
- Link download bertanda tangan/bermasa berlaku setelah status pembayaran PAID.
- Jangan menaruh URL file asli atau secret key payment gateway di JavaScript frontend.
- Gunakan database + autentikasi server untuk admin/login/publikasi komentar.

GAMBAR PRODUK
Saat ini menggunakan ikon sebagai placeholder. Ganti bagian product-img
di index.html/struktur data script.js dengan gambar produk milikmu jika tersedia.
