package kantinku.model;

public class Minuman extends MenuItem {

    private String ukuran;

    public Minuman(String id, String nama, int hargaDasar, int stok, String ukuran) {
        super(id, nama, hargaDasar, stok);
        this.ukuran = ukuran;
    }

    public String getUkuran() {
        return ukuran;
    }

    @Override
    public String getKategori() {
        return "Minuman";
    }

    @Override
    public int hitungHarga() {
        if (ukuran.equalsIgnoreCase("Besar")) {
            return hargaDasar + 3000;
        }
        return hargaDasar;
    }
}
