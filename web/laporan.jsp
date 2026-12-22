<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="kantinku.service.KasirService, kantinku.service.Validasi, kantinku.model.LaporanPenjualan, kantinku.model.Transaksi, kantinku.exception.KantinException, java.time.LocalDate, java.time.LocalTime, java.time.format.DateTimeFormatter, java.util.ArrayList, java.util.Locale, java.util.Map"%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="theme-color" content="#f4f3f1">
        <link rel="icon" href="tanda.svg">
        <title>Laporan - KantinKu</title>
        <link rel="stylesheet" href="style.css">
        <link rel="expect" href="#isi" blocking="render">
    </head>
    <body>
        <% String halaman = "laporan"; boolean khususAdmin = true; %>
        <%@include file="WEB-INF/header.jspf"%>
        <%
            LocalDate tanggal = LocalDate.now();
            LaporanPenjualan laporan = null;
            ArrayList<Transaksi> transaksiTanggal = new ArrayList<>();
            try (KasirService service = new KasirService()) {
                tanggal = Validasi.parseTanggal(request.getParameter("tanggal"));
                laporan = new LaporanPenjualan(service.getRiwayat());
                transaksiTanggal = service.getRiwayat().getPerTanggal(tanggal);
            } catch (KantinException e) {
                out.print("<p class='error' role='alert'>" + aman(e.getMessage()) + "</p>");
            }
            boolean hariIni = tanggal.equals(LocalDate.now());
            String namaTanggal = tanggal.format(DateTimeFormatter.ofPattern("EEEE, d MMMM yyyy", Locale.forLanguageTag("id-ID")));
        %>
        <div class="judul">
            <div>
                <h1>Laporan</h1>
                <p class="sub"><%= hariIni ? "Hari ini, " : "" %><%= namaTanggal %></p>
            </div>
            <form method="get" action="laporan.jsp" class="form-tanggal" data-tukar="tanggal">
                <label for="tanggal" class="sembunyi-label">Tanggal</label>
                <input type="date" id="tanggal" name="tanggal" value="<%= tanggal %>" max="<%= LocalDate.now() %>">
                <button type="submit" class="tombol">Tampilkan</button>
            </form>
        </div>
        <% if (laporan != null) {
            int omzet = laporan.hitungOmzet(tanggal);
            int[] perJam = new int[24];
            int jamAwal = 8;
            int jamAkhir = 17;
            for (Transaksi t : transaksiTanggal) {
                int j = t.getWaktu().getHour();
                perJam[j] += t.getTotal();
                jamAwal = Math.min(jamAwal, j);
                jamAkhir = Math.max(jamAkhir, j);
            }
            int jamSekarang = LocalTime.now().getHour();
            if (hariIni) {
                jamAkhir = Math.max(jamAkhir, jamSekarang);
            }
            int puncak = jamAwal;
            int terbesar = 0;
            for (int j = jamAwal; j <= jamAkhir; j++) {
                if (perJam[j] > terbesar) {
                    terbesar = perJam[j];
                    puncak = j;
                }
            }
            boolean sorotSekarang = hariIni && perJam[jamSekarang] > 0;
            int jamSorot = sorotSekarang ? jamSekarang : puncak;
            int[] langkahPilihan = {5000, 10000, 20000, 25000, 50000, 100000, 200000, 250000, 500000, 1000000};
            int langkah = langkahPilihan[langkahPilihan.length - 1];
            for (int l : langkahPilihan) {
                if (l * 4 > terbesar) {
                    langkah = l;
                    break;
                }
            }
            int puncakSumbu = (terbesar / langkah + 1) * langkah;
            int jumlahGaris = puncakSumbu / langkah;
            int lebar = 640;
            int tinggi = 220;
            int kiri = 64;
            int atas = 20;
            int bawah = 32;
            int tinggiPlot = tinggi - atas - bawah;
            int jumlahJam = jamAkhir - jamAwal + 1;
            double slot = (lebar - kiri) / (double) jumlahJam;
            ArrayList<Map.Entry<String, Integer>> terlaris = new ArrayList<>(laporan.getMenuTerlaris(tanggal).entrySet());
            terlaris.sort((a, b) -> b.getValue() - a.getValue());
            int terlarisMaks = terlaris.isEmpty() ? 1 : terlaris.get(0).getValue();
        %>
        <section class="kartu strip" aria-label="Ringkasan">
            <div>
                <span class="redup">Omzet</span>
                <div class="uang utama<%= omzet == 0 ? " nol" : "" %>"><%= Transaksi.formatRupiah(omzet) %></div>
            </div>
            <div>
                <span class="redup">Jumlah transaksi</span>
                <div class="nilai angka"><%= laporan.hitungJumlahTransaksi(tanggal) %></div>
            </div>
            <div>
                <span class="redup">Rata-rata belanja</span>
                <div class="nilai angka"><%= Transaksi.formatRupiah(laporan.hitungRataRata(tanggal)) %></div>
            </div>
        </section>
        <% if (terlaris.isEmpty()) { %>
        <p class="kosong kosong-laporan">Belum ada penjualan pada tanggal ini.</p>
        <% } else { %>
        <div class="laporan-grid">
            <section class="kartu grafik" aria-labelledby="judul-grafik">
                <div class="kartu-kepala">
                    <h2 id="judul-grafik">Penjualan per jam</h2>
                    <span class="redup kecil">Tersibuk <%= String.format("%02d:00", puncak) %></span>
                </div>
                <svg viewBox="0 0 <%= lebar %> <%= tinggi %>" role="img" aria-label="Grafik penjualan per jam, puncak <%= String.format("%02d:00", puncak) %> <%= Transaksi.formatRupiah(terbesar) %>">
                    <% for (int g = 1; g <= jumlahGaris; g++) {
                        double y = atas + tinggiPlot - (double) g * langkah / puncakSumbu * tinggiPlot; %>
                    <line class="kisi" x1="<%= kiri %>" x2="<%= lebar %>" y1="<%= y %>" y2="<%= y %>"/>
                    <text x="<%= kiri - 8 %>" y="<%= y + 4 %>" text-anchor="end"><%= (g * langkah) / 1000 %>rb</text>
                    <% } %>
                    <text x="<%= kiri - 8 %>" y="<%= atas + tinggiPlot + 4 %>" text-anchor="end">0</text>
                    <% for (int j = jamAwal; j <= jamAkhir; j++) {
                        int nilai = perJam[j];
                        double x = kiri + (j - jamAwal) * slot + slot * 0.2;
                        double lebarBatang = slot * 0.6;
                        if (nilai > 0) {
                            double h = (double) nilai / puncakSumbu * tinggiPlot;
                            double y = atas + tinggiPlot - h;
                            boolean tepi = x + lebarBatang / 2 > lebar - 90; %>
                    <rect class="batang<%= j == jamSorot ? " sorot" : "" %>" style="--urut: <%= j - jamAwal %>" x="<%= x %>" y="<%= y %>" width="<%= lebarBatang %>" height="<%= h %>"><title><%= String.format("%02d:00", j) %>, <%= Transaksi.formatRupiah(nilai) %></title></rect>
                    <% if (j == jamSorot) { %>
                    <text class="nilai-batang" x="<%= tepi ? x + lebarBatang : x + lebarBatang / 2 %>" y="<%= y - 7 %>" text-anchor="<%= tepi ? "end" : "middle" %>"><%= Transaksi.formatRupiah(nilai) %></text>
                    <% }
                        }
                        if ((j - jamAwal) % 2 == 0) { %>
                    <text x="<%= x + lebarBatang / 2 %>" y="<%= tinggi - 8 %>" text-anchor="middle"><%= String.format("%02d", j) %></text>
                    <% }
                    } %>
                    <line class="sumbu" x1="<%= kiri %>" x2="<%= lebar %>" y1="<%= atas + tinggiPlot %>" y2="<%= atas + tinggiPlot %>"/>
                </svg>
                <% if (sorotSekarang) { %><p class="redup kecil">Biru: jam sekarang.</p><% } %>
            </section>
            <section class="kartu" aria-labelledby="judul-terlaris">
                <div class="kartu-kepala">
                    <h2 id="judul-terlaris">Menu terlaris</h2>
                    <span class="redup kecil">porsi terjual</span>
                </div>
                <ol class="peringkat">
                    <% int urut = 0;
                    for (Map.Entry<String, Integer> e : terlaris) { %>
                    <li>
                        <div class="baris"><span><%= aman(e.getKey()) %></span><span class="angka"><%= e.getValue() %></span></div>
                        <div class="garis" style="--urut: <%= urut++ %>; width: <%= e.getValue() * 100 / terlarisMaks %>%"></div>
                    </li>
                    <% } %>
                </ol>
            </section>
        </div>
        <% } %>
        <% } %>
        </main>
        <script src="gerak.js"></script>
    </body>
</html>
