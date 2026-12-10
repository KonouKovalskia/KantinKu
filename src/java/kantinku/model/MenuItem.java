package kantinku.model;

import java.io.Serializable;
import kantinku.exception.StokHabisException;

public abstract class MenuItem implements DapatDipesan, Serializable {

    private String id;
    private String nama;
    protected int hargaDasar;
    private int stok;

    protected MenuItem(String id, String nama, int hargaDasar, int stok) {
        this.id = id;
        this.nama = nama;
        this.hargaDasar = hargaDasar;
        this.stok = stok;
    }

    public String getId() {
        return id;
    }

    public String getNama() {
        return nama;
    }

    public int getHargaDasar() {
        return hargaDasar;
    }

    public int getStok() {
        return stok;
    }

    public void setHargaDasar(int hargaDasar) {
        this.hargaDasar = hargaDasar;
    }

    public void setStok(int stok) {
        this.stok = stok;
    }

    public void kurangiStok(int jumlah) throws StokHabisException {
        if (jumlah > stok) {
            throw new StokHabisException(nama);
        }
        stok -= jumlah;
    }

    @Override
    public boolean dapatDipesan() {
        return stok > 0;
    }

    public abstract String getKategori();

    public abstract int hitungHarga();
}
