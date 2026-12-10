(function () {
    var totalEl = document.getElementById("total");
    var input = document.getElementById("bayar");
    var keluar = document.getElementById("kembalian");
    if (!totalEl || !input || !keluar) {
        return;
    }
    var total = Number.parseInt(totalEl.getAttribute("data-total"), 10);
    var rupiah = function (n) {
        return "Rp" + n.toLocaleString("id-ID");
    };
    var hitungKembalian = function () {
        var nilai = input.value.trim();
        keluar.classList.remove("negatif");
        if (nilai === "" || !/^\d+$/.test(nilai)) {
            keluar.textContent = "-";
            return;
        }
        var bayar = Number.parseInt(nilai, 10);
        if (bayar < total) {
            keluar.textContent = "Kurang " + rupiah(total - bayar);
            keluar.classList.add("negatif");
        } else {
            keluar.textContent = rupiah(bayar - total);
        }
    };
    input.addEventListener("input", hitungKembalian);
    document.querySelectorAll("[data-nominal]").forEach(function (tombol) {
        tombol.addEventListener("click", function () {
            input.value = tombol.getAttribute("data-nominal");
            hitungKembalian();
            input.focus();
        });
    });
    hitungKembalian();
    input.form.addEventListener("submit", function () {
        var tombol = input.form.querySelector("button[type=submit]");
        if (tombol) {
            tombol.disabled = true;
        }
    });
}());
