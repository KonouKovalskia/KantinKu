package kantinku.exception;

public class InputTidakValidException extends KantinException {

    public InputTidakValidException(String pesan) {
        super(pesan);
    }

    @Override
    public String getJudul() {
        return "Input Tidak Valid";
    }
}
