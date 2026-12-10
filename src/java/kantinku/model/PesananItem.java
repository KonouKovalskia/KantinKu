package kantinku.model;

import java.io.Serializable;

public class PesananItem implements Serializable {

    private MenuItem menu;
    private int jumlah;

    public PesananItem(MenuItem menu, int jumlah) {
        this.menu = menu;
        this.jumlah = jumlah;
    }

    public MenuItem getMenu() {
        return menu;
    }

    public void setMenu(MenuItem menu) {
        this.menu = menu;
    }

    public int getJumlah() {
        return jumlah;
    }

    public void setJumlah(int jumlah) {
        this.jumlah = jumlah;
    }

    public int getSubtotal() {
        return menu.hitungHarga() * jumlah;
    }
}
