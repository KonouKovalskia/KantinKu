<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.MenuItem, kantinku.model.Pesanan, kantinku.model.PesananItem, kantinku.model.Transaksi, kantinku.exception.KantinException, java.util.ArrayList, java.util.HashMap"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="theme-color" content="#f4f3f1">
        <link rel="icon" href="tanda.svg">
        <title>Kasir - KantinKu</title>
        <link rel="stylesheet" href="style.css">
        <link rel="expect" href="#isi" blocking="render">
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
                nomorBerikut = service.getNomorBerikut();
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
                    <nav class="filter" aria-label="Kategori menu">
                        <a id="k-semua" href="kasir.jsp" data-tukar="saring"<%= kategori == null ? " class=\"aktif\" aria-current=\"true\"" : "" %>>Semua</a>
                        <a id="k-makanan" href="kasir.jsp?k=Makanan" data-tukar="saring"<%= "Makanan".equals(kategori) ? " class=\"aktif\" aria-current=\"true\"" : "" %>>Makanan</a>
                        <a id="k-minuman" href="kasir.jsp?k=Minuman" data-tukar="saring"<%= "Minuman".equals(kategori) ? " class=\"aktif\" aria-current=\"true\"" : "" %>>Minuman</a>
                    </nav>
                </div>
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
                    <form method="post" action="KasirServlet" data-tukar="kasir">
                        <input type="hidden" name="aksi" value="tambah">
                        <input type="hidden" name="id" value="<%= m.getId() %>">
                        <input type="hidden" name="jumlah" value="1">
                        <input type="hidden" name="k" value="<%= kategori == null ? "" : kategori %>">
                        <button type="submit" id="kotak-<%= m.getId() %>" class="kotak<%= jumlah != null ? " ada" : "" %>" style="--vt: kotak-<%= m.getId() %>" title="<%= aman(m.getNama()) %>, stok <%= m.getStok() %>"<%= m.dapatDipesan() ? "" : " disabled" %>>
                            <span class="nama"><%= aman(m.getNama()) %></span>
                            <span class="harga">
                                <span class="uang"><%= Transaksi.formatRupiah(m.hitungHarga()) %></span>
                                <% if (!m.dapatDipesan()) { %>
                                <span class="pil pil-habis">Habis</span>
                                <% } else if (m.getStok() <= 5) { %>
                                <span class="pil pil-menipis">Sisa <%= m.getStok() %></span>
                                <% } %>
                            </span>
                            <% if (jumlah != null) { %>
                            <span class="lencana angka" style="--vt: lencana-<%= m.getId() %>"><%= jumlah %><span class="sembunyi-label"> di keranjang</span></span>
                            <% } %>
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
                    <% if (jumlahItem > 0) { %><span class="redup angka"><%= jumlahItem %> item</span><% } %>
                </div>
                <% if (pesanan.isKosong()) { %>
                <p class="kosong">Belum ada pesanan. Tekan menu untuk menambahkan.</p>
                <% } else { %>
                <ul class="isi-keranjang">
                    <%
                        int no = 1;
                        for (PesananItem item : pesanan.getItems()) {
                            String namaItem = aman(item.getMenu().getNama());
                    %>
                    <li class="item" style="--vt: item-<%= item.getMenu().getId() %>">
                        <span class="jumlah angka"><%= item.getJumlah() %>&times;</span>
                        <span class="nama"><%= namaItem %><span class="redup angka"><%= Transaksi.formatRupiah(item.getMenu().hitungHarga()) %></span></span>
                        <span class="uang"><%= Transaksi.formatRupiah(item.getSubtotal()) %></span>
                        <form method="post" action="KasirServlet" data-tukar="kasir">
                            <input type="hidden" name="aksi" value="hapus">
                            <input type="hidden" name="index" value="<%= no %>">
                            <input type="hidden" name="k" value="<%= kategori == null ? "" : kategori %>">
                            <button type="submit" class="tombol-ikon" aria-label="Hapus <%= namaItem %> dari keranjang" title="Hapus"><svg class="ikon" aria-hidden="true"><use href="#i-silang"/></svg></button>
                        </form>
                    </li>
                    <%
                            no++;
                        }
                    %>
                </ul>
                <form class="bayar" method="post" action="KasirServlet">
                    <input type="hidden" name="aksi" value="bayar">
                    <div class="total">
                        <span>Total</span>
                        <span class="uang" id="total" data-total="<%= total %>"><%= Transaksi.formatRupiah(total) %></span>
                    </div>
                    <div class="field">
                        <label for="bayar">Uang diterima</label>
                        <input type="number" id="bayar" name="bayar" min="1" max="100000000" inputmode="numeric" autocomplete="off" required>
                    </div>
                    <div class="cepat">
                        <button type="button" class="tombol" data-nominal="<%= total %>">Uang pas</button>
                        <% for (int n : nominalCepat) { %>
                        <button type="button" class="tombol" data-nominal="<%= n %>"><%= n / 1000 %>rb</button>
                        <% } %>
                    </div>
                    <div class="kembalian">
                        <span id="label-kembalian">Kembalian</span>
                        <b id="kembalian" class="angka" aria-live="polite">-</b>
                    </div>
                    <button type="submit" class="tombol-utama besar penuh">Bayar</button>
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
        <script src="gerak.js"></script>
        <script src="kasir.js"></script>
    </body>
</html>
