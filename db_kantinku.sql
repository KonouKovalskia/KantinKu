CREATE DATABASE IF NOT EXISTS db_kantinku;
USE db_kantinku;

DROP TABLE IF EXISTS transaksi_item;
DROP TABLE IF EXISTS transaksi;
DROP TABLE IF EXISTS menu;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(30) NOT NULL UNIQUE,
    password CHAR(64) NOT NULL,
    nama VARCHAR(50) NOT NULL,
    role ENUM('admin', 'kasir') NOT NULL
);

CREATE TABLE menu (
    id VARCHAR(10) PRIMARY KEY,
    nama VARCHAR(50) NOT NULL,
    kategori ENUM('Makanan', 'Minuman') NOT NULL,
    ukuran ENUM('Biasa', 'Besar') NOT NULL DEFAULT 'Biasa',
    harga_dasar INT NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    aktif TINYINT(1) NOT NULL DEFAULT 1
);

CREATE TABLE transaksi (
    id INT AUTO_INCREMENT PRIMARY KEY,
    waktu DATETIME NOT NULL,
    total INT NOT NULL,
    bayar INT NOT NULL,
    kembalian INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE transaksi_item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transaksi_id INT NOT NULL,
    menu_id VARCHAR(10) NOT NULL,
    nama_menu VARCHAR(50) NOT NULL,
    harga INT NOT NULL,
    jumlah INT NOT NULL,
    FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE CASCADE,
    FOREIGN KEY (menu_id) REFERENCES menu(id)
);

INSERT INTO users (username, password, nama, role) VALUES
('admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Pemilik Lapak', 'admin'),
('kasir', 'f02b7c1e519e4fa436147f7e1399974f9510aa9c8e0cb8be29151eb540f9d214', 'Kasir Kantin', 'kasir');

INSERT INTO menu (id, nama, kategori, ukuran, harga_dasar, stok) VALUES
('M001', 'Nasi Goreng', 'Makanan', 'Biasa', 15000, 20),
('M002', 'Nasi Goreng Jumbo', 'Makanan', 'Besar', 15000, 10),
('M003', 'Mie Ayam', 'Makanan', 'Biasa', 13000, 15),
('M004', 'Ayam Geprek', 'Makanan', 'Biasa', 16000, 12),
('M005', 'Siomay', 'Makanan', 'Biasa', 10000, 0),
('M006', 'Es Teh', 'Minuman', 'Besar', 5000, 30),
('M007', 'Es Jeruk', 'Minuman', 'Biasa', 6000, 25),
('M008', 'Kopi Susu', 'Minuman', 'Biasa', 8000, 15);

INSERT INTO transaksi (id, waktu, total, bayar, kembalian, user_id) VALUES
(1, CURDATE() - INTERVAL 1 DAY + INTERVAL '12:10' HOUR_MINUTE, 21000, 25000, 4000, 2),
(2, CURDATE() + INTERVAL '09:30' HOUR_MINUTE, 42000, 50000, 8000, 2),
(3, CURDATE() + INTERVAL '10:45' HOUR_MINUTE, 47000, 50000, 3000, 2);

INSERT INTO transaksi_item (transaksi_id, menu_id, nama_menu, harga, jumlah) VALUES
(1, 'M001', 'Nasi Goreng', 15000, 1),
(1, 'M007', 'Es Jeruk', 6000, 1),
(2, 'M003', 'Mie Ayam', 13000, 2),
(2, 'M006', 'Es Teh', 8000, 2),
(3, 'M004', 'Ayam Geprek', 16000, 1),
(3, 'M001', 'Nasi Goreng', 15000, 1),
(3, 'M008', 'Kopi Susu', 8000, 2);
