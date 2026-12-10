package kantinku.model;

import java.io.Serializable;
import java.util.ArrayList;
import kantinku.exception.StokHabisException;

public class Pesanan implements Serializable {

    private ArrayList<PesananItem> items;

    public Pesanan() {
        items = new ArrayList<>();
    }

    public void tambahItem(MenuItem menu, int jumlah) throws StokHabisException {
        if (!menu.dapatDipesan()) {
            throw new StokHabisException(menu.getNama());
        }
        for (PesananItem item : items) {
            if (item.getMenu().getId().equals(menu.getId())) {
                int jumlahBaru = item.getJumlah() + jumlah;
                if (jumlahBaru > menu.getStok()) {
                    throw new StokHabisException(menu.getNama());
                }
                item.setJumlah(jumlahBaru);
                return;
            }
        }
        if (jumlah > menu.getStok()) {
            throw new StokHabisException(menu.getNama());
        }
        items.add(new PesananItem(menu, jumlah));
    }

    public void hapusItem(int index) {
        items.remove(index);
    }

    public ArrayList<PesananItem> getItems() {
        return items;
    }

    public int hitungTotal() {
        int total = 0;
        for (PesananItem item : items) {
            total += item.getSubtotal();
        }
        return total;
    }

    public boolean isKosong() {
        return items.isEmpty();
    }

    public void kosongkan() {
        items = new ArrayList<>();
    }
}
