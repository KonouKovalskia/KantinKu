package kantinku.servlet;

import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import kantinku.exception.InputTidakValidException;
import kantinku.exception.KantinException;
import kantinku.model.Pengguna;
import kantinku.model.Pesanan;
import kantinku.model.Transaksi;
import kantinku.service.KasirService;
import kantinku.service.Validasi;

@WebServlet(name = "KasirServlet", urlPatterns = {"/KasirServlet"})
public class KasirServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) {
        try {
            prosesPost(request, response);
        } catch (IOException e) {
            log("Permintaan gagal diproses.", e);
        }
    }

    private void prosesPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Pengguna pengguna = (Pengguna) session.getAttribute("pengguna");
        Pesanan pesanan = (Pesanan) session.getAttribute("pesanan");
        if (pengguna == null || pesanan == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        String aksi = request.getParameter("aksi");
        try {
            if ("hapus".equals(aksi)) {
                int index = Validasi.parseJumlah(request.getParameter("index")) - 1;
                if (index >= pesanan.getItems().size()) {
                    throw new InputTidakValidException("Item keranjang tidak ditemukan.");
                }
                pesanan.hapusItem(index);
            } else if ("bayar".equals(aksi)) {
                int nominal = Validasi.parseNominal(request.getParameter("bayar"));
                try (KasirService service = new KasirService()) {
                    Transaksi t = service.prosesBayar(pesanan, nominal, pengguna);
                    session.setAttribute("pesan", "Pembayaran berhasil, kembalian " + Transaksi.formatRupiah(t.getKembalian()) + ".");
                    response.sendRedirect("riwayat.jsp?id=" + t.getIdTransaksi());
                    return;
                }
            } else {
                int jumlah = Validasi.parseJumlah(request.getParameter("jumlah"));
                try (KasirService service = new KasirService()) {
                    service.tambahKePesanan(pesanan, Validasi.cekTidakKosong(request.getParameter("id"), "Menu"), jumlah);
                }
            }
        } catch (KantinException e) {
            session.setAttribute("error", e.getMessage());
        }
        String kategori = request.getParameter("k");
        if ("Makanan".equals(kategori) || "Minuman".equals(kategori)) {
            response.sendRedirect("kasir.jsp?k=" + kategori);
        } else {
            response.sendRedirect("kasir.jsp");
        }
    }
}
