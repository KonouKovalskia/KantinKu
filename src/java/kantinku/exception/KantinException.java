package kantinku.exception;

public abstract class KantinException extends Exception {

    protected KantinException(String pesan) {
        super(pesan);
    }

    public abstract String getJudul();
}
