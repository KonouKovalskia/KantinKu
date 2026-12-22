package kantinku.exception;

import java.util.logging.Logger;

public class DatabaseException extends KantinException {

    public DatabaseException(String pesan) {
        super("Gagal mengakses database. Coba lagi sebentar.");
        Logger.getLogger(DatabaseException.class.getName()).severe(pesan);
    }

    @Override
    public String getJudul() {
        return "Kesalahan Database";
    }
}
