(function () {
    const rupiah = function (n) {
        return "Rp" + n.toLocaleString("id-ID");
    };
    const hitungKembalian = function () {
        const input = document.getElementById("bayar");
        if (!input) {
            return;
        }
        const keluar = document.getElementById("kembalian");
        const label = document.getElementById("label-kembalian");
        const total = Number.parseInt(document.getElementById("total").dataset.total, 10);
        const nilai = input.value.trim();
        const terisi = /^\d+$/.test(nilai);
        const selisih = terisi ? Number.parseInt(nilai, 10) - total : 0;
        label.textContent = selisih < 0 ? "Kurang" : "Kembalian";
        keluar.textContent = terisi ? rupiah(Math.abs(selisih)) : "-";
        keluar.classList.toggle("negatif", selisih < 0);
        keluar.classList.toggle("terisi", terisi);
    };
    document.addEventListener("input", function (e) {
        if (e.target.id === "bayar") {
            hitungKembalian();
        }
    });
    document.addEventListener("click", function (e) {
        const tombol = e.target.closest("[data-nominal]");
        if (tombol) {
            const input = document.getElementById("bayar");
            input.value = tombol.dataset.nominal;
            hitungKembalian();
            input.focus({ preventScroll: true });
        }
    });
    document.addEventListener("submit", function (e) {
        if (e.target.classList.contains("bayar")) {
            e.target.querySelector("button[type=submit]").disabled = true;
        }
    });
    document.addEventListener("tukar", hitungKembalian);
    hitungKembalian();
}());
