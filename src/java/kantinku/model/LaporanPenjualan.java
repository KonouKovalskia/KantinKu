package kantinku.model;

import java.time.LocalDate;
import java.util.HashMap;

public class LaporanPenjualan {

    private RiwayatTransaksi riwayat;

    public LaporanPenjualan(RiwayatTransaksi riwayat) {
        this.riwayat = riwayat;
    }

    public int hitungOmzet(LocalDate tanggal) {
        int omzet = 0;
        for (Transaksi t : riwayat.getPerTanggal(tanggal)) {
            omzet += t.getTotal();
        }
        return omzet;
    }

    public int hitungJumlahTransaksi(LocalDate tanggal) {
        return riwayat.getPerTanggal(tanggal).size();
    }

    public int hitungRataRata(LocalDate tanggal) {
        int jumlah = hitungJumlahTransaksi(tanggal);
        if (jumlah == 0) {
            return 0;
        }
        return hitungOmzet(tanggal) / jumlah;
    }

    public HashMap<String, Integer> getMenuTerlaris(LocalDate tanggal) {
        HashMap<String, Integer> terlaris = new HashMap<>();
        for (Transaksi t : riwayat.getPerTanggal(tanggal)) {
            for (PesananItem item : t.getItems()) {
                String nama = item.getMenu().getNama();
                terlaris.put(nama, terlaris.getOrDefault(nama, 0) + item.getJumlah());
            }
        }
        return terlaris;
    }
}
