package kantinku.service;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import kantinku.exception.InputTidakValidException;

public class Validasi {

    private Validasi() {
    }

    public static String cekTidakKosong(String teks, String nama) throws InputTidakValidException {
        if (teks == null || teks.trim().isEmpty()) {
            throw new InputTidakValidException(nama + " tidak boleh kosong.");
        }
        return teks.trim();
    }

    public static String cekNama(String teks) throws InputTidakValidException {
        String nama = cekTidakKosong(teks, "Nama menu");
        if (nama.length() > 50) {
            throw new InputTidakValidException("Nama menu maksimal 50 karakter.");
        }
        return nama;
    }

    private static int parseAngka(String teks, String nama, int minimal, int maksimal) throws InputTidakValidException {
        String isi = cekTidakKosong(teks, nama);
        int angka;
        try {
            angka = Integer.parseInt(isi);
        } catch (NumberFormatException e) {
            throw new InputTidakValidException(nama + " harus berupa angka.");
        }
        if (angka < minimal) {
            throw new InputTidakValidException(nama + " minimal " + minimal + ".");
        }
        if (angka > maksimal) {
            throw new InputTidakValidException(nama + " maksimal " + maksimal + ".");
        }
        return angka;
    }

    public static int parseJumlah(String teks) throws InputTidakValidException {
        return parseAngka(teks, "Jumlah", 1, 1000);
    }

    public static int parseHarga(String teks) throws InputTidakValidException {
        return parseAngka(teks, "Harga", 1, 1000000);
    }

    public static int parseStok(String teks) throws InputTidakValidException {
        return parseAngka(teks, "Stok", 0, 1000);
    }

    public static int parseNominal(String teks) throws InputTidakValidException {
        return parseAngka(teks, "Nominal bayar", 1, 100000000);
    }

    public static LocalDate parseTanggal(String teks) throws InputTidakValidException {
        if (teks == null || teks.trim().isEmpty()) {
            return LocalDate.now();
        }
        try {
            return LocalDate.parse(teks.trim());
        } catch (DateTimeParseException e) {
            throw new InputTidakValidException("Format tanggal harus yyyy-mm-dd.");
        }
    }
}
