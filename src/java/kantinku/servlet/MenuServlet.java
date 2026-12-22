package kantinku.servlet;

import java.io.IOException;
import java.net.URLEncoder;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import kantinku.exception.KantinException;
import kantinku.model.Makanan;
import kantinku.model.MenuItem;
import kantinku.model.Minuman;
import kantinku.model.Pengguna;
import kantinku.service.KasirService;
import kantinku.service.Validasi;

@WebServlet(name = "MenuServlet", urlPatterns = {"/MenuServlet"})
public class MenuServlet extends HttpServlet {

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
        if (pengguna == null || !pengguna.isAdmin()) {
            response.sendRedirect("login.jsp");
            return;
        }
        String aksi = request.getParameter("aksi");
        String tujuan = "menu.jsp";
        try (KasirService service = new KasirService()) {
            if ("hapus".equals(aksi)) {
                service.hapusMenu(request.getParameter("id"));
                session.setAttribute("pesan", "Menu berhasil dihapus.");
            } else {
                String nama = Validasi.cekTidakKosong(request.getParameter("nama"), "Nama menu");
                int harga = Validasi.parseHarga(request.getParameter("harga"));
                int stok = Validasi.parseStok(request.getParameter("stok"));
                String ukuran = "Besar".equals(request.getParameter("ukuran")) ? "Besar" : "Biasa";
                boolean ubah = "ubah".equals(aksi);
                String id = ubah ? request.getParameter("id") : service.buatIdBaru();
                MenuItem menu;
                if ("Minuman".equals(request.getParameter("kategori"))) {
                    menu = new Minuman(id, nama, harga, stok, ukuran);
                } else {
                    menu = new Makanan(id, nama, harga, stok, ukuran);
                }
                if (ubah) {
                    service.ubahMenu(id, menu);
                    session.setAttribute("pesan", "Menu " + nama + " berhasil diubah.");
                } else {
                    service.tambahMenu(menu);
                    session.setAttribute("pesan", "Menu " + nama + " berhasil ditambahkan.");
                }
            }
        } catch (KantinException e) {
            session.setAttribute("error", e.getMessage());
            if ("ubah".equals(aksi) && request.getParameter("id") != null) {
                tujuan = "menu.jsp?id=" + URLEncoder.encode(request.getParameter("id"), "UTF-8");
            } else if ("tambah".equals(aksi)) {
                tujuan = "menu.jsp?baru=1";
            }
        }
        response.sendRedirect(tujuan);
    }
}
