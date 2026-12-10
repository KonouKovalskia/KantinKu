<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.model.RiwayatTransaksi, kantinku.model.Transaksi, kantinku.exception.KantinException, java.time.LocalDate, java.time.format.DateTimeFormatter, java.util.ArrayList"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link rel="icon" href="tanda.svg">
        <title>Riwayat - KantinKu</title>
        <link rel="stylesheet" href="style.css">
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
            DateTimeFormatter jam = DateTimeFormatter.ofPattern("dd-MM HH:mm");
        %>
        <div class="judul">
            <div>
                <h1>Riwayat</h1>
                <p class="sub"><%= ringkasan %></p>
            </div>
        </div>
        <div class="kolom-2 riwayat<%= dipilih != null ? " ada-pilihan" : "" %>">
            <section aria-label="Daftar transaksi">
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
                            boolean aktif = dipilih != null && dipilih.getIdTransaksi().equals(t.getIdTransaksi()); %>
                        <tr<%= aktif ? " class=\"dipilih\"" : "" %>>
                            <td><a class="mono" href="riwayat.jsp?id=<%= t.getIdTransaksi() %>"<%= aktif ? " aria-current=\"true\"" : "" %>><%= t.getIdTransaksi() %></a></td>
                            <td class="hp-baris2 angka"><%= t.getWaktu().format(jam) %><span class="hanya-hp-inline"> &middot; <%= aman(t.getNamaKasir()) %> &middot; <%= item %> item</span></td>
                            <td class="hp-sembunyi"><%= aman(t.getNamaKasir()) %></td>
                            <td class="kanan angka hp-sembunyi"><%= item %></td>
                            <td class="kanan uang"><%= Transaksi.formatRupiah(t.getTotal()) %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } %>
            </section>
            <aside class="struk-wadah" aria-label="Struk">
                <% if (dipilih != null) { %>
                <div class="struk"><pre><%= aman(dipilih.formatStruk()) %></pre></div>
                <button type="button" class="tombol" onclick="window.print()">Cetak struk</button>
                <% } else { %>
                <div class="kartu penuh"><p class="kosong">Pilih nomor transaksi untuk melihat struknya.</p></div>
                <% } %>
            </aside>
        </div>
        </main>
    </body>
</html>
