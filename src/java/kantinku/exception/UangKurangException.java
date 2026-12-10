package kantinku.exception;

import kantinku.model.Transaksi;

public class UangKurangException extends KantinException {

    private final int kekurangan;

    public UangKurangException(int kekurangan) {
        super("Uang kurang " + Transaksi.formatRupiah(kekurangan) + ".");
        this.kekurangan = kekurangan;
    }

    public int getKekurangan() {
        return kekurangan;
    }

    @Override
    public String getJudul() {
        return "Uang Kurang";
    }
}
