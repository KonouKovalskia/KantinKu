# KantinKu

Aplikasi kasir kantin kampus berbasis web. Tugas Besar Pemrograman Berorientasi Objek, Kelompok 8, S1 Teknologi Informasi, Telkom University.

## Fitur

| Kode | Fitur | Anggota |
| --- | --- | --- |
| F01 | Kelola Menu | Zaidan Kamil Munadi |
| F02 | Keranjang Pesanan | Muhammad Faiz Ghiffari |
| F03 | Pembayaran Tunai | Mochammad Akbar Alfaridzi Putra |
| F04 | Riwayat dan Struk | Muhamad Alfi Syahrin |
| F05 | Laporan Penjualan | Fino Dwi Fajar |
| F06 | Validasi Input | Farash Ibra Muhammad |

## Teknologi

- Java 8, JSP dan Servlet (javax.servlet)
- Apache Tomcat 9
- MySQL atau MariaDB (XAMPP), MySQL Connector/J 8.0.33 di folder `lib`
- Project NetBeans (Ant)

## Cara menjalankan

1. Jalankan MySQL dari XAMPP.
2. Import `db_kantinku.sql` lewat phpMyAdmin atau perintah `mysql -u root < db_kantinku.sql`. File ini membuat database `db_kantinku` beserta data contoh.
3. Buka folder ini di NetBeans sebagai project, pilih server Apache Tomcat 9, lalu Run.
4. Buka `http://localhost:8080/KantinKu`.

Koneksi database memakai user `root` tanpa password (bawaan XAMPP). Jika berbeda, isi environment variable `DB_URL`, `DB_USER`, dan `DB_PASSWORD`.

## Menjalankan online

Aplikasi berjalan di Render (Docker, paket gratis), database di TiDB Cloud Starter (kompatibel MySQL, gratis).

1. Buat instance Starter di TiDB Cloud, region Singapore, lalu catat host, user, dan password dari tombol Connect.
2. Isi database: `./siapkan_db.sh -h HOST -P 4000 -u USER --ssl-ca=/etc/ssl/cert.pem --ssl-verify-server-cert`. Skrip ini membuat password admin dan kasir acak dan menampilkannya satu kali.
3. Di Render pilih New, Blueprint, lalu repo ini. Isi `DB_URL` dengan `jdbc:mysql://HOST:4000/db_kantinku?sslMode=VERIFY_IDENTITY`, serta `DB_USER` dan `DB_PASSWORD`.

Sebelum demo, jalankan `./reset_demo.sh` dengan opsi yang sama seperti langkah 2. Skrip ini menghapus semua transaksi online dan menggantinya dengan transaksi contoh bertanggal hari itu. Menu dan akun tidak berubah.

Layanan gratis Render tidur setelah 15 menit tanpa pengunjung, dan pembukaan berikutnya butuh sekitar satu menit.

## Akun lokal

| Role | Username | Password |
| --- | --- | --- |
| Admin | admin | admin123 |
| Kasir | kasir | kasir123 |

Admin dapat membuka semua halaman (Menu, Kasir, Riwayat, Laporan). Kasir hanya dapat membuka Kasir dan Riwayat.
