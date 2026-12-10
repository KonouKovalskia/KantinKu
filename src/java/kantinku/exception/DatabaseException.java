package kantinku.exception;

public class DatabaseException extends KantinException {

    public DatabaseException(String pesan) {
        super("Gagal mengakses database: " + pesan);
    }

    @Override
    public String getJudul() {
        return "Kesalahan Database";
    }
}
