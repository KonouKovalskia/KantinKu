package kantinku.model;

public class Makanan extends MenuItem {

    private String porsi;

    public Makanan(String id, String nama, int hargaDasar, int stok, String porsi) {
        super(id, nama, hargaDasar, stok);
        this.porsi = porsi;
    }

    public String getPorsi() {
        return porsi;
    }

    @Override
    public String getKategori() {
        return "Makanan";
    }

    @Override
    public int hitungHarga() {
        if (porsi.equalsIgnoreCase("Besar")) {
            return hargaDasar + 5000;
        }
        return hargaDasar;
    }
}
