package kantinku.service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import kantinku.exception.DatabaseException;
import kantinku.exception.InputTidakValidException;
import kantinku.exception.KantinException;
import kantinku.exception.StokHabisException;
import kantinku.model.Makanan;
import kantinku.model.MenuItem;
import kantinku.model.Minuman;
import kantinku.model.Pembayaran;
import kantinku.model.Pengguna;
import kantinku.model.Pesanan;
import kantinku.model.PesananItem;
import kantinku.model.RiwayatTransaksi;
import kantinku.model.Transaksi;

public class KasirService implements AutoCloseable {

    private static final Object KUNCI_BAYAR = new Object();

    private JDBC db;

    public KasirService() throws DatabaseException {
        db = new JDBC();
        if (!db.isConnected()) {
            throw new DatabaseException(db.getMessage());
        }
    }

    @Override
    public void close() {
        db.disconnect();
    }

    public static String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hasil = md.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hasil) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    public Pengguna login(String username, String password) throws KantinException {
        String user = Validasi.cekTidakKosong(username, "Username");
        String pass = Validasi.cekTidakKosong(password, "Password");
        try (ResultSet rs = db.getData("SELECT id, username, nama, role FROM users WHERE username = ? AND password = ?",
                user, hashPassword(pass))) {
            if (rs.next()) {
                return new Pengguna(rs.getInt("id"), rs.getString("username"), rs.getString("nama"), rs.getString("role"));
            }
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
        throw new InputTidakValidException("Username atau password salah.");
    }

    private MenuItem bacaMenu(ResultSet rs) throws SQLException {
        if ("Makanan".equals(rs.getString("kategori"))) {
            return new Makanan(rs.getString("id"), rs.getString("nama"), rs.getInt("harga_dasar"), rs.getInt("stok"), rs.getString("ukuran"));
        }
        return new Minuman(rs.getString("id"), rs.getString("nama"), rs.getInt("harga_dasar"), rs.getInt("stok"), rs.getString("ukuran"));
    }

    private String getUkuran(MenuItem menu) {
        if (menu instanceof Makanan) {
            return ((Makanan) menu).getPorsi();
        }
        return ((Minuman) menu).getUkuran();
    }

    public ArrayList<MenuItem> getDaftarMenu() throws DatabaseException {
        ArrayList<MenuItem> hasil = new ArrayList<>();
        try (ResultSet rs = db.getData("SELECT * FROM menu WHERE aktif = 1 ORDER BY id")) {
            while (rs.next()) {
                hasil.add(bacaMenu(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
        return hasil;
    }

    public MenuItem cariMenu(String id) throws KantinException {
        try (ResultSet rs = db.getData("SELECT * FROM menu WHERE id = ? AND aktif = 1", id)) {
            if (rs.next()) {
                return bacaMenu(rs);
            }
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
        throw new InputTidakValidException("Menu dengan id " + id + " tidak ditemukan.");
    }

    public String buatIdBaru() throws DatabaseException {
        try (ResultSet rs = db.getData("SELECT MAX(CAST(SUBSTRING(id, 2) AS UNSIGNED)) AS terbesar FROM menu")) {
            int terbesar = 0;
            if (rs.next()) {
                terbesar = rs.getInt("terbesar");
            }
            return String.format("M%03d", terbesar + 1);
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
    }

    public void tambahMenu(MenuItem menu) throws DatabaseException {
        int hasil = db.runQuery("INSERT INTO menu (id, nama, kategori, ukuran, harga_dasar, stok) VALUES (?, ?, ?, ?, ?, ?)",
                menu.getId(), menu.getNama(), menu.getKategori(), getUkuran(menu), menu.getHargaDasar(), menu.getStok());
        if (hasil < 1) {
            throw new DatabaseException(db.getMessage());
        }
    }

    public void ubahMenu(String id, MenuItem baru) throws KantinException {
        cariMenu(id);
        int hasil = db.runQuery("UPDATE menu SET nama = ?, kategori = ?, ukuran = ?, harga_dasar = ?, stok = ? WHERE id = ?",
                baru.getNama(), baru.getKategori(), getUkuran(baru), baru.getHargaDasar(), baru.getStok(), id);
        if (hasil < 0) {
            throw new DatabaseException(db.getMessage());
        }
    }

    public void hapusMenu(String id) throws KantinException {
        cariMenu(id);
        if (db.runQuery("UPDATE menu SET aktif = 0 WHERE id = ?", id) < 0) {
            throw new DatabaseException(db.getMessage());
        }
    }

    public void tambahKePesanan(Pesanan pesanan, String id, int jumlah) throws KantinException {
        if (jumlah <= 0) {
            throw new InputTidakValidException("Jumlah harus lebih dari 0.");
        }
        pesanan.tambahItem(cariMenu(id), jumlah);
    }

    public Transaksi prosesBayar(Pesanan pesanan, int nominal, Pengguna kasir) throws KantinException {
        synchronized (KUNCI_BAYAR) {
            return simpanPembayaran(pesanan, nominal, kasir);
        }
    }

    private Transaksi simpanPembayaran(Pesanan pesanan, int nominal, Pengguna kasir) throws KantinException {
        if (pesanan.isKosong()) {
            throw new InputTidakValidException("Keranjang masih kosong.");
        }
        for (PesananItem item : pesanan.getItems()) {
            item.setMenu(cariMenu(item.getMenu().getId()));
        }
        int total = pesanan.hitungTotal();
        Pembayaran pembayaran = new Pembayaran(total, nominal);
        pembayaran.validasi();
        LocalDateTime waktu = LocalDateTime.now();
        if (!db.mulaiTransaksi()) {
            throw new DatabaseException(db.getMessage());
        }
        int nomor = getNomorBerikut();
        int tersimpan = db.runQuery("INSERT INTO transaksi (id, waktu, total, bayar, user_id) VALUES (?, ?, ?, ?, ?)",
                nomor, Timestamp.valueOf(waktu), total, nominal, kasir.getId());
        if (tersimpan < 1) {
            db.batalkanTransaksi();
            throw new DatabaseException(db.getMessage());
        }
        for (PesananItem item : pesanan.getItems()) {
            MenuItem menu = item.getMenu();
            int berubah = db.runQuery("UPDATE menu SET stok = stok - ? WHERE id = ? AND aktif = 1 AND stok >= ?",
                    item.getJumlah(), menu.getId(), item.getJumlah());
            if (berubah < 1) {
                db.batalkanTransaksi();
                throw new StokHabisException(menu.getNama());
            }
            int simpan = db.runQuery("INSERT INTO transaksi_item (transaksi_id, menu_id, nama_menu, harga, jumlah) VALUES (?, ?, ?, ?, ?)",
                    nomor, menu.getId(), menu.getNama(), menu.hitungHarga(), item.getJumlah());
            if (simpan < 1) {
                db.batalkanTransaksi();
                throw new DatabaseException(db.getMessage());
            }
        }
        if (!db.simpanTransaksi()) {
            db.batalkanTransaksi();
            throw new DatabaseException(db.getMessage());
        }
        Transaksi transaksi = new Transaksi(nomor, pesanan.getItems(), total, nominal, waktu, kasir.getNama());
        pesanan.kosongkan();
        return transaksi;
    }

    public int getNomorBerikut() throws DatabaseException {
        try (ResultSet rs = db.getData("SELECT COALESCE(MAX(id), 0) + 1 AS berikut FROM transaksi")) {
            rs.next();
            return rs.getInt("berikut");
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
    }

    public RiwayatTransaksi getRiwayat() throws DatabaseException {
        RiwayatTransaksi riwayat = new RiwayatTransaksi();
        String query = "SELECT t.id, t.waktu, t.total, t.bayar, u.nama AS kasir, i.menu_id, i.nama_menu, i.harga, i.jumlah, m.kategori "
                + "FROM transaksi t JOIN users u ON u.id = t.user_id "
                + "JOIN transaksi_item i ON i.transaksi_id = t.id "
                + "JOIN menu m ON m.id = i.menu_id ORDER BY t.id, i.menu_id";
        try (ResultSet rs = db.getData(query)) {
            int nomorSekarang = -1;
            ArrayList<PesananItem> items = null;
            int total = 0;
            int bayar = 0;
            LocalDateTime waktu = null;
            String kasir = null;
            while (rs.next()) {
                int nomor = rs.getInt("id");
                if (nomor != nomorSekarang) {
                    if (items != null) {
                        riwayat.tambah(new Transaksi(nomorSekarang, items, total, bayar, waktu, kasir));
                    }
                    nomorSekarang = nomor;
                    items = new ArrayList<>();
                    total = rs.getInt("total");
                    bayar = rs.getInt("bayar");
                    waktu = rs.getTimestamp("waktu").toLocalDateTime();
                    kasir = rs.getString("kasir");
                }
                MenuItem menu;
                if ("Makanan".equals(rs.getString("kategori"))) {
                    menu = new Makanan(rs.getString("menu_id"), rs.getString("nama_menu"), rs.getInt("harga"), 0, "Biasa");
                } else {
                    menu = new Minuman(rs.getString("menu_id"), rs.getString("nama_menu"), rs.getInt("harga"), 0, "Biasa");
                }
                items.add(new PesananItem(menu, rs.getInt("jumlah")));
            }
            if (items != null) {
                riwayat.tambah(new Transaksi(nomorSekarang, items, total, bayar, waktu, kasir));
            }
        } catch (SQLException e) {
            throw new DatabaseException(e.getMessage());
        }
        return riwayat;
    }
}
