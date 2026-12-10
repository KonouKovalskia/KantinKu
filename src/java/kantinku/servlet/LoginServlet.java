package kantinku.servlet;

import java.io.IOException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import kantinku.exception.KantinException;
import kantinku.model.Pengguna;
import kantinku.model.Pesanan;
import kantinku.service.KasirService;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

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
        try (KasirService service = new KasirService()) {
            Pengguna pengguna = service.login(request.getParameter("username"), request.getParameter("password"));
            request.getSession(true);
            request.changeSessionId();
            HttpSession session = request.getSession();
            session.setAttribute("pengguna", pengguna);
            session.setAttribute("pesanan", new Pesanan());
            if (pengguna.isAdmin()) {
                response.sendRedirect("menu.jsp");
            } else {
                response.sendRedirect("kasir.jsp");
            }
        } catch (KantinException e) {
            request.getSession().setAttribute("error", e.getMessage());
            response.sendRedirect("login.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) {
        try {
            prosesGet(request, response);
        } catch (IOException e) {
            log("Permintaan gagal diproses.", e);
        }
    }

    private void prosesGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect("login.jsp");
    }
}
