package kantinku.model;

import java.time.LocalDate;
import java.util.ArrayList;

public class RiwayatTransaksi {

    private ArrayList<Transaksi> daftar;

    public RiwayatTransaksi() {
        daftar = new ArrayList<>();
    }

    public void tambah(Transaksi t) {
        daftar.add(t);
    }

    public ArrayList<Transaksi> getSemua() {
        return daftar;
    }

    public Transaksi cariById(String id) {
        for (Transaksi t : daftar) {
            if (t.getIdTransaksi().equals(id)) {
                return t;
            }
        }
        return null;
    }

    public ArrayList<Transaksi> getPerTanggal(LocalDate tanggal) {
        ArrayList<Transaksi> hasil = new ArrayList<>();
        for (Transaksi t : daftar) {
            if (t.getWaktu().toLocalDate().equals(tanggal)) {
                hasil.add(t);
            }
        }
        return hasil;
    }
}
