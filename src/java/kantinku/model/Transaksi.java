package kantinku.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Locale;

public class Transaksi {

    private String idTransaksi;
    private LocalDateTime waktu;
    private ArrayList<PesananItem> items;
    private int total;
    private int bayar;
    private int kembalian;
    private String namaKasir;

    public Transaksi(int nomor, ArrayList<PesananItem> items, int total, int bayar, LocalDateTime waktu, String namaKasir) {
        this.idTransaksi = buatId(nomor);
        this.items = items;
        this.total = total;
        this.bayar = bayar;
        this.kembalian = bayar - total;
        this.waktu = waktu;
        this.namaKasir = namaKasir;
    }

    public static String buatId(int nomor) {
        return String.format("TRX-%03d", nomor);
    }

    public static String formatRupiah(int angka) {
        return String.format(Locale.forLanguageTag("id-ID"), "Rp%,d", angka);
    }

    public String getIdTransaksi() {
        return idTransaksi;
    }

    public LocalDateTime getWaktu() {
        return waktu;
    }

    public String getWaktuTeks() {
        return waktu.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));
    }

    public ArrayList<PesananItem> getItems() {
        return items;
    }

    public int getTotal() {
        return total;
    }

    public int getBayar() {
        return bayar;
    }

    public int getKembalian() {
        return kembalian;
    }

    public String getNamaKasir() {
        return namaKasir;
    }

    public String formatStruk() {
        StringBuilder sb = new StringBuilder();
        sb.append("========== KANTINKU ==========\n");
        sb.append("No    : ").append(idTransaksi).append("\n");
        sb.append("Waktu : ").append(getWaktuTeks()).append("\n");
        sb.append("Kasir : ").append(namaKasir).append("\n");
        sb.append("------------------------------\n");
        for (PesananItem item : items) {
            sb.append(item.getMenu().getNama()).append("\n");
            sb.append("  ").append(item.getJumlah()).append(" x ")
                    .append(formatRupiah(item.getMenu().hitungHarga()))
                    .append(" = ").append(formatRupiah(item.getSubtotal())).append("\n");
        }
        sb.append("------------------------------\n");
        sb.append("Total     : ").append(formatRupiah(total)).append("\n");
        sb.append("Bayar     : ").append(formatRupiah(bayar)).append("\n");
        sb.append("Kembalian : ").append(formatRupiah(kembalian)).append("\n");
        sb.append("==============================\n");
        sb.append("   Terima kasih, selamat makan\n");
        return sb.toString();
    }
}
