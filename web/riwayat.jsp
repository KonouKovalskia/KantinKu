<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.RiwayatTransaksi, kantinku.model.Transaksi, kantinku.exception.KantinException, java.time.LocalDate, java.time.format.DateTimeFormatter, java.util.ArrayList, java.util.Locale"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="theme-color" content="#f4f3f1">
        <link rel="icon" href="tanda.svg">
        <title>Riwayat - KantinKu</title>
        <link rel="stylesheet" href="style.css">
        <link rel="expect" href="#isi" blocking="render">
    </head>
    <body>
        <% String halaman = "riwayat"; boolean khususAdmin = false; %>
        <%@include file="WEB-INF/header.jspf"%>
        <%
            RiwayatTransaksi riwayat = new RiwayatTransaksi();
            try (KasirService service = new KasirService()) {
                riwayat = service.getRiwayat();
            } catch (KantinException e) {
                out.print("<p class='error' role='alert'>" + aman(e.getMessage()) + "</p>");
            }
            Transaksi dipilih = null;
            if (request.getParameter("id") != null) {
                dipilih = riwayat.cariById(request.getParameter("id"));
            }
            ArrayList<Transaksi> hariIni = riwayat.getPerTanggal(LocalDate.now());
            String ringkasan = "Belum ada transaksi hari ini";
            if (!hariIni.isEmpty()) {
                Transaksi terakhir = hariIni.get(hariIni.size() - 1);
                ringkasan = hariIni.size() + " transaksi hari ini, terakhir " + terakhir.getWaktu().format(DateTimeFormatter.ofPattern("HH:mm"));
            }
            DateTimeFormatter jam = DateTimeFormatter.ofPattern("HH:mm");
            DateTimeFormatter hari = DateTimeFormatter.ofPattern("d MMM", Locale.forLanguageTag("id-ID"));
        %>
        <div class="judul">
            <div>
                <h1>Riwayat</h1>
                <p class="sub"><%= ringkasan %></p>
            </div>
        </div>
        <div class="kolom-2 riwayat<%= dipilih != null ? " ada-pilihan" : "" %>">
            <section class="kartu kartu-tabel" id="daftar" aria-label="Daftar transaksi">
                <% if (riwayat.getSemua().isEmpty()) { %>
                <p class="kosong">Belum ada transaksi. Transaksi muncul di sini setelah pembayaran di halaman Kasir.</p>
                <% } else { %>
                <table class="tabel tabel-hp daftar-trx">
                    <thead>
                        <tr><th>No</th><th>Waktu</th><th>Kasir</th><th class="kanan">Item</th><th class="kanan">Total</th></tr>
                    </thead>
                    <tbody>
                        <% for (int i = riwayat.getSemua().size() - 1; i >= 0; i--) {
                            Transaksi t = riwayat.getSemua().get(i);
                            int item = 0;
                            for (kantinku.model.PesananItem p : t.getItems()) {
                                item += p.getJumlah();
                            }
                            LocalDate tanggal = t.getWaktu().toLocalDate();
                            String namaHari = tanggal.format(hari);
                            if (tanggal.equals(LocalDate.now())) {
                                namaHari = "Hari ini";
                            } else if (tanggal.equals(LocalDate.now().minusDays(1))) {
                                namaHari = "Kemarin";
                            }
                            boolean aktif = dipilih != null && dipilih.getIdTransaksi().equals(t.getIdTransaksi()); %>
                        <tr<%= aktif ? " class=\"dipilih\"" : "" %>>
                            <td><a class="mono" id="<%= t.getIdTransaksi() %>" href="riwayat.jsp?id=<%= t.getIdTransaksi() %>" data-tukar="struk"<%= aktif ? " aria-current=\"true\"" : "" %>><%= t.getIdTransaksi() %></a></td>
                            <td class="hp-baris2 angka"><%= namaHari %>, <%= t.getWaktu().format(jam) %><span class="hanya-hp-inline"> &middot; <%= item %> item</span></td>
                            <td class="redup hp-sembunyi"><%= aman(t.getNamaKasir()) %></td>
                            <td class="kanan angka hp-sembunyi"><%= item %></td>
                            <td class="kanan uang"><%= Transaksi.formatRupiah(t.getTotal()) %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } %>
            </section>
            <aside class="struk-wadah" id="struk" aria-label="Struk">
                <% if (dipilih != null) { %>
                <div class="struk-celah"><div class="struk"><pre><%= aman(dipilih.formatStruk()) %></pre></div></div>
                <div class="aksi">
                    <button type="button" class="tombol" onclick="window.print()">Cetak struk</button>
                    <a class="tombol-utama" href="kasir.jsp">Transaksi baru</a>
                </div>
                <% } else if (!riwayat.getSemua().isEmpty()) { %>
                <p class="kosong">Pilih transaksi untuk melihat struknya.</p>
                <% } %>
            </aside>
        </div>
        </main>
        <script src="gerak.js"></script>
    </body>
</html>
