<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.MenuItem, kantinku.model.Makanan, kantinku.model.Minuman, kantinku.model.Transaksi, kantinku.exception.KantinException, java.util.ArrayList"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link rel="icon" href="tanda.svg">
        <title>Menu - KantinKu</title>
        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <% String halaman = "menu"; boolean khususAdmin = true; %>
        <%@include file="WEB-INF/header.jspf"%>
        <%
            ArrayList<MenuItem> daftar = new ArrayList<>();
            MenuItem dipilih = null;
            try (KasirService service = new KasirService()) {
                daftar = service.getDaftarMenu();
                if (request.getParameter("id") != null) {
                    dipilih = service.cariMenu(request.getParameter("id"));
                }
            } catch (KantinException e) {
                out.print("<p class='error' role='alert'>" + aman(e.getMessage()) + "</p>");
            }
            int habis = 0;
            int menipis = 0;
            for (MenuItem m : daftar) {
                if (m.getStok() == 0) {
                    habis++;
                } else if (m.getStok() <= 5) {
                    menipis++;
                }
            }
            String ukuranDipilih = "Biasa";
            if (dipilih instanceof Makanan) {
                ukuranDipilih = ((Makanan) dipilih).getPorsi();
            } else if (dipilih instanceof Minuman) {
                ukuranDipilih = ((Minuman) dipilih).getUkuran();
            }
        %>
        <div class="judul">
            <div>
                <h1>Menu</h1>
                <p class="sub"><%= daftar.size() %> menu, <%= habis %> habis, <%= menipis %> menipis</p>
            </div>
            <a class="tombol-utama" href="menu.jsp#form">Tambah menu</a>
        </div>
        <div class="kolom-2">
            <section aria-label="Daftar menu">
                <% if (daftar.isEmpty()) { %>
                <p class="kosong">Belum ada menu. Tambahkan menu pertama lewat form.</p>
                <% } else { %>
                <table class="tabel tabel-hp">
                    <thead>
                        <tr><th>ID</th><th>Nama</th><th>Kategori</th><th class="kanan">Harga jual</th><th class="kanan">Stok</th><th><span class="redup">Aksi</span></th></tr>
                    </thead>
                    <tbody>
                        <% for (MenuItem m : daftar) {
                            String ukuran = m instanceof Makanan ? ((Makanan) m).getPorsi() : ((Minuman) m).getUkuran(); %>
                        <tr<%= dipilih != null && dipilih.getId().equals(m.getId()) ? " class=\"dipilih\"" : "" %>>
                            <td class="mono redup hp-sembunyi"><%= m.getId() %></td>
                            <td><%= aman(m.getNama()) %></td>
                            <td class="hp-baris2"><%= m.getKategori() %> &middot; <%= ukuran %><span class="hanya-hp-inline"> &middot; stok <%= m.getStok() %></span></td>
                            <td class="kanan uang"><%= Transaksi.formatRupiah(m.hitungHarga()) %></td>
                            <td class="kanan angka hp-sembunyi">
                                <% if (m.getStok() == 0) { %><span class="pil pil-habis">Habis</span><% } else if (m.getStok() <= 5) { %><span class="pil pil-menipis">Sisa <%= m.getStok() %></span><% } else { %><%= m.getStok() %><% } %>
                            </td>
                            <td class="hp-baris2">
                                <div class="aksi">
                                    <a class="tombol-teks" href="menu.jsp?id=<%= m.getId() %>#form">Edit</a>
                                    <form method="post" action="MenuServlet" onsubmit="return confirm('Hapus <%= aman(m.getNama()).replace("'", "") %> dari menu?')">
                                        <input type="hidden" name="aksi" value="hapus">
                                        <input type="hidden" name="id" value="<%= m.getId() %>">
                                        <button type="submit" class="tombol-teks negatif">Hapus</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } %>
            </section>
            <aside class="kartu form-menu" id="form" aria-labelledby="judul-form">
                <div class="kartu-kepala">
                    <h2 id="judul-form"><%= dipilih == null ? "Tambah menu" : "Ubah " + dipilih.getId() %></h2>
                    <% if (dipilih != null) { %><a class="tombol-teks" href="menu.jsp">Batal</a><% } %>
                </div>
                <form method="post" action="MenuServlet">
                    <input type="hidden" name="aksi" value="<%= dipilih == null ? "tambah" : "ubah" %>">
                    <input type="hidden" name="id" value="<%= dipilih == null ? "" : dipilih.getId() %>">
                    <div class="field">
                        <label for="nama">Nama</label>
                        <input type="text" id="nama" name="nama" maxlength="50" value="<%= dipilih == null ? "" : aman(dipilih.getNama()) %>" required>
                    </div>
                    <div class="baris-2">
                        <div class="field">
                            <label for="kategori">Kategori</label>
                            <select id="kategori" name="kategori">
                                <option<%= dipilih != null && dipilih.getKategori().equals("Makanan") ? " selected" : "" %>>Makanan</option>
                                <option<%= dipilih != null && dipilih.getKategori().equals("Minuman") ? " selected" : "" %>>Minuman</option>
                            </select>
                        </div>
                        <div class="field">
                            <label for="ukuran">Porsi/ukuran</label>
                            <select id="ukuran" name="ukuran">
                                <option<%= ukuranDipilih.equals("Biasa") ? " selected" : "" %>>Biasa</option>
                                <option<%= ukuranDipilih.equals("Besar") ? " selected" : "" %>>Besar</option>
                            </select>
                        </div>
                    </div>
                    <div class="baris-2">
                        <div class="field">
                            <label for="harga">Harga dasar</label>
                            <input type="number" id="harga" name="harga" min="1" inputmode="numeric" value="<%= dipilih == null ? "" : dipilih.getHargaDasar() %>" required>
                        </div>
                        <div class="field">
                            <label for="stok">Stok</label>
                            <input type="number" id="stok" name="stok" min="0" inputmode="numeric" value="<%= dipilih == null ? "" : dipilih.getStok() %>" required>
                        </div>
                    </div>
                    <p class="redup kecil" style="margin: -4px 0 16px">Porsi atau ukuran besar menambah Rp5.000 untuk makanan dan Rp3.000 untuk minuman.</p>
                    <button type="submit" class="tombol-utama penuh">Simpan</button>
                </form>
            </aside>
        </div>
        </main>
    </body>
</html>
