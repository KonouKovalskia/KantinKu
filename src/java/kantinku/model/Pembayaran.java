package kantinku.model;

import kantinku.exception.UangKurangException;

public class Pembayaran {

    private int total;
    private int nominalBayar;

    public Pembayaran(int total, int nominalBayar) {
        this.total = total;
        this.nominalBayar = nominalBayar;
    }

    public int getTotal() {
        return total;
    }

    public int getNominalBayar() {
        return nominalBayar;
    }

    public void validasi() throws UangKurangException {
        if (nominalBayar < total) {
            throw new UangKurangException(total - nominalBayar);
        }
    }

    public int hitungKembalian() {
        return nominalBayar - total;
    }
}
