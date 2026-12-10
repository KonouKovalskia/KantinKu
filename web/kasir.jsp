<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.MenuItem, kantinku.model.Pesanan, kantinku.model.PesananItem, kantinku.model.Transaksi, kantinku.exception.KantinException, java.util.ArrayList, java.util.HashMap"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link rel="icon" href="tanda.svg">
        <title>Kasir - KantinKu</title>
        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <% String halaman = "kasir"; boolean khususAdmin = false; %>
        <%@include file="WEB-INF/header.jspf"%>
        <%
            Pesanan pesanan = (Pesanan) session.getAttribute("pesanan");
            ArrayList<MenuItem> daftar = new ArrayList<>();
            int nomorBerikut = 0;
            try (KasirService service = new KasirService()) {
                daftar = service.getDaftarMenu();
                nomorBerikut = service.getRiwayat().getSemua().size() + 1;
            } catch (KantinException e) {
                out.print("<p class='error' role='alert'>" + aman(e.getMessage()) + "</p>");
            }
            String kategori = request.getParameter("k");
            if (!"Makanan".equals(kategori) && !"Minuman".equals(kategori)) {
                kategori = null;
            }
            HashMap<String, Integer> diKeranjang = new HashMap<>();
            int jumlahItem = 0;
            for (PesananItem item : pesanan.getItems()) {
                diKeranjang.put(item.getMenu().getId(), item.getJumlah());
                jumlahItem += item.getJumlah();
            }
            int total = pesanan.hitungTotal();
            ArrayList<Integer> nominalCepat = new ArrayList<>();
            int[] pecahan = {5000, 10000, 20000, 50000, 100000};
            for (int p : pecahan) {
                if (p > total && nominalCepat.size() < 3) {
                    nominalCepat.add(p);
                }
            }
        %>
        <div class="kolom-2">
            <section aria-labelledby="judul-kasir">
                <div class="judul">
                    <div>
                        <h1 id="judul-kasir">Kasir</h1>
                        <p class="sub">Transaksi berikutnya <span class="mono"><%= Transaksi.buatId(nomorBerikut) %></span></p>
                    </div>
                </div>
                <nav class="filter" aria-label="Kategori menu">
                    <a href="kasir.jsp"<%= kategori == null ? " class=\"aktif\"" : "" %>>Semua</a>
                    <a href="kasir.jsp?k=Makanan"<%= "Makanan".equals(kategori) ? " class=\"aktif\"" : "" %>>Makanan</a>
                    <a href="kasir.jsp?k=Minuman"<%= "Minuman".equals(kategori) ? " class=\"aktif\"" : "" %>>Minuman</a>
                </nav>
                <div class="menu-grid">
                    <%
                        int tampil = 0;
                        for (MenuItem m : daftar) {
                            if (kategori != null && !kategori.equals(m.getKategori())) {
                                continue;
                            }
                            tampil++;
                            Integer jumlah = diKeranjang.get(m.getId());
                    %>
                    <form method="post" action="KasirServlet">
                        <input type="hidden" name="aksi" value="tambah">
                        <input type="hidden" name="id" value="<%= m.getId() %>">
                        <input type="hidden" name="jumlah" value="1">
                        <button type="submit" class="kotak<%= jumlah != null ? " ada" : "" %>" title="<%= aman(m.getNama()) %>"<%= m.dapatDipesan() ? "" : " disabled" %>>
                            <span class="nama"><%= aman(m.getNama()) %></span>
                            <span class="uang"><%= Transaksi.formatRupiah(m.hitungHarga()) %></span>
                            <span class="info">
                                <% if (jumlah != null) { %>
                                <span class="di-keranjang"><%= jumlah %> di keranjang</span>
                                <% } else { %>
                                <span>stok <%= m.getStok() %></span>
                                <% } %>
                                <% if (!m.dapatDipesan()) { %>
                                <span class="pil pil-habis">Habis</span>
                                <% } else if (m.getStok() <= 5) { %>
                                <span class="pil pil-menipis">Sisa <%= m.getStok() %></span>
                                <% } %>
                            </span>
                        </button>
                    </form>
                    <% } %>
                </div>
                <% if (tampil == 0) { %>
                <p class="kosong">Belum ada menu<%= kategori == null ? "" : " " + kategori.toLowerCase() %>. Admin bisa menambahkannya di halaman Menu.</p>
                <% } %>
            </section>

            <aside class="kartu keranjang" id="keranjang" aria-labelledby="judul-keranjang">
                <div class="kartu-kepala">
                    <h2 id="judul-keranjang">Keranjang</h2>
                    <span class="redup"><%= jumlahItem %> item</span>
                </div>
                <% if (pesanan.isKosong()) { %>
                <p class="kosong">Belum ada pesanan. Pilih menu di kiri.</p>
                <% } else { %>
                <%
                    int no = 1;
                    for (PesananItem item : pesanan.getItems()) {
                %>
                <div class="item">
                    <span class="nama"><%= aman(item.getMenu().getNama()) %></span>
                    <span class="uang"><%= Transaksi.formatRupiah(item.getSubtotal()) %></span>
                    <span class="redup angka"><%= item.getJumlah() %> x <%= Transaksi.formatRupiah(item.getMenu().hitungHarga()) %></span>
                    <form method="post" action="KasirServlet">
                        <input type="hidden" name="aksi" value="hapus">
                        <input type="hidden" name="index" value="<%= no %>">
                        <button type="submit" class="tombol-teks negatif kecil">Hapus</button>
                    </form>
                </div>
                <%
                        no++;
                    }
                %>
                <div class="total">
                    <span>Total</span>
                    <span class="uang" id="total" data-total="<%= total %>"><%= Transaksi.formatRupiah(total) %></span>
                </div>
                <form method="post" action="KasirServlet">
                    <input type="hidden" name="aksi" value="bayar">
                    <div class="field">
                        <label for="bayar">Uang diterima</label>
                        <input type="number" id="bayar" name="bayar" min="1" inputmode="numeric" required>
                    </div>
                    <div class="cepat">
                        <button type="button" class="tombol" data-nominal="<%= total %>">Uang pas</button>
                        <% for (int n : nominalCepat) { %>
                        <button type="button" class="tombol" data-nominal="<%= n %>"><%= n / 1000 %>rb</button>
                        <% } %>
                    </div>
                    <div class="kembalian">
                        <span>Kembalian</span>
                        <b id="kembalian" class="angka" aria-live="polite">-</b>
                    </div>
                    <button type="submit" class="tombol-utama penuh">Bayar</button>
                </form>
                <% } %>
            </aside>
        </div>
        <% if (!pesanan.isKosong()) { %>
        <a class="ringkas-hp" href="#keranjang">
            <span><span class="angka"><%= jumlahItem %> item</span> &middot; <span class="uang"><%= Transaksi.formatRupiah(total) %></span></span>
            <span class="tombol">Bayar</span>
        </a>
        <% } %>
        </main>
        <script src="kasir.js"></script>
    </body>
</html>
