<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.MenuItem, kantinku.model.Makanan, kantinku.model.Minuman, kantinku.model.Transaksi, kantinku.exception.KantinException, java.util.ArrayList"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="theme-color" content="#f4f3f1">
        <link rel="icon" href="tanda.svg">
        <title>Menu - KantinKu</title>
        <link rel="stylesheet" href="style.css">
        <link rel="expect" href="#isi" blocking="render">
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
            String ringkasan = daftar.size() + " menu" + (habis > 0 ? ", " + habis + " habis" : "") + (menipis > 0 ? ", " + menipis + " menipis" : "");
            boolean panelTerbuka = dipilih != null || request.getParameter("baru") != null;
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
                <p class="sub"><%= ringkasan %></p>
            </div>
            <a class="tombol-utama" id="tambah" href="menu.jsp?baru=1" data-tukar="panel">Tambah menu</a>
        </div>
        <section class="kartu kartu-tabel" aria-label="Daftar menu">
            <% if (daftar.isEmpty()) { %>
            <p class="kosong">Belum ada menu. Tekan Tambah menu untuk membuat yang pertama.</p>
            <% } else { %>
            <table class="tabel tabel-hp tabel-menu">
                <thead>
                    <tr><th>ID</th><th>Nama</th><th>Kategori</th><th class="kanan">Harga jual</th><th class="kanan">Stok</th><th><span class="sembunyi-label">Aksi</span></th></tr>
                </thead>
                <tbody>
                    <% for (MenuItem m : daftar) {
                        String ukuran = m instanceof Makanan ? ((Makanan) m).getPorsi() : ((Minuman) m).getUkuran();
                        String namaMenu = aman(m.getNama()); %>
                    <tr style="--vt: baris-<%= m.getId() %>">
                        <td class="mono redup hp-sembunyi"><%= m.getId() %></td>
                        <td class="nama"><%= namaMenu %></td>
                        <td class="redup hp-baris2"><%= m.getKategori() %><%= "Besar".equals(ukuran) ? ", besar" : "" %></td>
                        <td class="kanan uang"><%= Transaksi.formatRupiah(m.hitungHarga()) %></td>
                        <td class="kanan angka stok">
                            <% if (m.getStok() == 0) { %><span class="pil pil-habis">Habis</span><% } else if (m.getStok() <= 5) { %><span class="pil pil-menipis">Sisa <%= m.getStok() %></span><% } else { %><span class="hanya-hp-inline">stok </span><%= m.getStok() %><% } %>
                        </td>
                        <td class="sel-aksi">
                            <div class="aksi">
                                <a class="tombol-ikon" id="ubah-<%= m.getId() %>" href="menu.jsp?id=<%= m.getId() %>" data-tukar="panel" aria-label="Ubah <%= namaMenu %>" title="Ubah"><svg class="ikon" aria-hidden="true"><use href="#i-ubah"/></svg></a>
                                <form method="post" action="MenuServlet" data-tukar="menu" data-tanya="<%= namaMenu %>">
                                    <input type="hidden" name="aksi" value="hapus">
                                    <input type="hidden" name="id" value="<%= m.getId() %>">
                                    <button type="submit" class="tombol-ikon" id="hapus-<%= m.getId() %>" aria-label="Hapus <%= namaMenu %>" title="Hapus"><svg class="ikon" aria-hidden="true"><use href="#i-hapus"/></svg></button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
            <% } %>
        </section>

        <dialog class="panel" id="panel" aria-labelledby="judul-panel"<%= panelTerbuka ? " open" : "" %>>
            <div class="kartu-kepala">
                <h2 id="judul-panel"><%= dipilih == null ? "Tambah menu" : "Ubah " + aman(dipilih.getNama()) %></h2>
                <a class="tombol-ikon" href="menu.jsp" data-batal aria-label="Tutup"><svg class="ikon" aria-hidden="true"><use href="#i-silang"/></svg></a>
            </div>
            <form method="post" action="MenuServlet" data-tukar="menu">
                <input type="hidden" name="aksi" value="<%= dipilih == null ? "tambah" : "ubah" %>">
                <input type="hidden" name="id" value="<%= dipilih == null ? "" : dipilih.getId() %>">
                <div class="field">
                    <label for="nama">Nama</label>
                    <input type="text" id="nama" name="nama" maxlength="50" autocomplete="off" value="<%= dipilih == null ? "" : aman(dipilih.getNama()) %>" required autofocus>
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
                        <label for="ukuran">Ukuran</label>
                        <select id="ukuran" name="ukuran" aria-describedby="info-ukuran">
                            <option<%= ukuranDipilih.equals("Biasa") ? " selected" : "" %>>Biasa</option>
                            <option<%= ukuranDipilih.equals("Besar") ? " selected" : "" %>>Besar</option>
                        </select>
                    </div>
                </div>
                <p class="redup kecil info-field" id="info-ukuran">Besar menambah Rp5.000 untuk makanan, Rp3.000 untuk minuman.</p>
                <div class="baris-2">
                    <div class="field">
                        <label for="harga">Harga dasar</label>
                        <input type="number" id="harga" name="harga" min="1" max="1000000" inputmode="numeric" autocomplete="off" value="<%= dipilih == null ? "" : dipilih.getHargaDasar() %>" required>
                    </div>
                    <div class="field">
                        <label for="stok">Stok</label>
                        <input type="number" id="stok" name="stok" min="0" max="1000" inputmode="numeric" autocomplete="off" value="<%= dipilih == null ? "" : dipilih.getStok() %>" required>
                    </div>
                </div>
                <button type="submit" class="tombol-utama besar penuh">Simpan</button>
            </form>
        </dialog>

        <dialog class="konfirmasi" id="konfirmasi" aria-labelledby="judul-konfirmasi" aria-describedby="isi-konfirmasi" closedby="any">
            <h2 id="judul-konfirmasi">Hapus menu?</h2>
            <p class="redup" id="isi-konfirmasi">Menu tidak lagi tampil di Kasir. Riwayat transaksinya tetap tersimpan.</p>
            <div class="aksi">
                <button type="button" class="tombol" data-batal autofocus>Batal</button>
                <button type="button" class="tombol-bahaya" data-setuju>Hapus</button>
            </div>
        </dialog>
        </main>
        <script src="gerak.js"></script>
    </body>
</html>
