package kantinku.exception;

public class StokHabisException extends KantinException {

    public StokHabisException(String namaMenu) {
        super("Stok " + namaMenu + " tidak mencukupi.");
    }

    @Override
    public String getJudul() {
        return "Stok Habis";
    }
}
