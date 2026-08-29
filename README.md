ULUM GTPS — WEBSITE TOKO ONLINE
================================

File:
- index.html   : halaman utama
- style.css    : desain dark purple gaming
- script.js    : katalog, keranjang, checkout demo

CARA MENJALANKAN
1. Simpan ketiga file dalam satu folder.
2. Buka index.html di browser.

PENTING UNTUK VERSI PRODUKSI
Website ini adalah frontend demo. Form checkout belum memproses uang sungguhan
dan belum memberikan file secara otomatis. Untuk toko sungguhan, tambahkan:
- Backend/server untuk membuat order dan memverifikasi pembayaran.
- Payment gateway (mis. provider QRIS/e-wallet/bank yang sesuai negara).
- Penyimpanan file di server/private object storage.
- Link download bertanda tangan/bermasa berlaku setelah status pembayaran PAID.
- Jangan menaruh URL file asli atau secret key payment gateway di JavaScript frontend.
- Webhook payment gateway harus diverifikasi di server sebelum akses download diberikan.

GAMBAR PRODUK
Saat ini menggunakan ikon sebagai placeholder agar website langsung berjalan.
Ganti bagian product-img di index.html/struktur data script.js dengan gambar produk
milikmu jika sudah tersedia.
