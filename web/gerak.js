(function () {
    const isi = document.getElementById("isi");
    const wadahToast = document.querySelector(".toast-wadah");
    const bisaGerak = "startViewTransition" in document && CSS.supports("selector(:active-view-transition-type(a))");
    const LAMA_TOAST = 6000;
    let antrean = Promise.resolve();
    let formDitanya = null;

    const gerak = function (tipe, ubah) {
        if (!bisaGerak) {
            ubah();
            return Promise.resolve();
        }
        const transisi = document.startViewTransition({ update: ubah, types: [tipe] });
        transisi.ready.catch(function () {});
        return transisi.finished;
    };

    const tutupToast = function (toast) {
        toast.classList.add("pergi");
        Promise.allSettled(toast.getAnimations().map(function (a) { return a.finished; })).then(function () {
            toast.remove();
        });
    };

    const siapkanToast = function (toast) {
        if (!toast.classList.contains("toast-sukses")) {
            return;
        }
        let jam = 0;
        const mulai = function () {
            clearTimeout(jam);
            jam = setTimeout(tutupToast, LAMA_TOAST, toast);
        };
        const tahan = function () {
            clearTimeout(jam);
        };
        toast.addEventListener("mouseenter", tahan);
        toast.addEventListener("focusin", tahan);
        toast.addEventListener("mouseleave", mulai);
        toast.addEventListener("focusout", mulai);
        mulai();
    };

    const tampilkanToast = function (daftar) {
        wadahToast.querySelectorAll(".toast").forEach(tutupToast);
        daftar.forEach(function (toast) {
            wadahToast.append(toast);
            siapkanToast(toast);
        });
    };

    const aturRingkas = function () {
        const ringkas = isi.querySelector(".ringkas-hp");
        if (ringkas) {
            const atas = document.getElementById("bayar").getBoundingClientRect().top;
            ringkas.classList.toggle("turun", atas < window.innerHeight);
        }
    };

    const siapkan = function () {
        const panel = isi.querySelector("dialog[open]");
        if (panel) {
            panel.close();
            panel.showModal();
            const gagal = wadahToast.querySelector(".toast-gagal:not(.pergi)");
            if (gagal) {
                const teks = document.createElement("p");
                teks.className = "error";
                teks.setAttribute("role", "alert");
                teks.textContent = gagal.textContent.trim();
                panel.querySelector("form").prepend(teks);
                gagal.remove();
            }
        }
        aturRingkas();
    };

    const pasang = function (baru) {
        const fokus = document.activeElement;
        const idFokus = fokus ? fokus.id : "";
        const didalam = isi.contains(fokus);
        const uang = document.getElementById("bayar");
        const nilaiUang = uang ? uang.value : "";
        isi.replaceChildren(...baru.getElementById("isi").childNodes);
        const uangBaru = document.getElementById("bayar");
        if (uangBaru) {
            uangBaru.value = nilaiUang;
        }
        if (didalam) {
            const target = idFokus ? document.getElementById(idFokus) : null;
            (target || isi).focus({ preventScroll: true });
        }
        tampilkanToast(baru.querySelectorAll(".toast"));
        siapkan();
        document.dispatchEvent(new Event("tukar"));
    };

    const tutupDialog = function (dialog) {
        history.replaceState(null, "", location.pathname);
        return gerak("dialog", function () { dialog.close(); });
    };

    const ambil = async function (alamat, opsi, tipe) {
        const respons = await fetch(alamat, opsi);
        if (!respons.ok) {
            throw new Error(respons.status);
        }
        if (new URL(respons.url).pathname !== location.pathname) {
            location.href = respons.url;
            return;
        }
        const baru = new DOMParser().parseFromString(await respons.text(), "text/html");
        const terbuka = isi.querySelector("dialog[open]");
        const tetapTerbuka = baru.querySelector("dialog[open]");
        if (terbuka && !tetapTerbuka) {
            await tutupDialog(terbuka);
        }
        history.replaceState(null, "", respons.url);
        const selesai = gerak(tetapTerbuka ? "dialog" : tipe, function () { pasang(baru); });
        if (tipe === "struk") {
            await selesai;
            document.getElementById("struk").scrollIntoView({ block: "nearest" });
        }
    };

    const muat = function (alamat, opsi, tipe, pemicu) {
        if (pemicu) {
            pemicu.setAttribute("aria-busy", "true");
        }
        antrean = antrean.then(function () {
            return ambil(alamat, opsi, tipe);
        }).catch(function () {
            const toast = document.createElement("div");
            toast.className = "toast toast-gagal";
            toast.setAttribute("role", "alert");
            toast.textContent = "Koneksi terputus. Periksa jaringan, lalu coba lagi.";
            tampilkanToast([toast]);
        }).finally(function () {
            if (pemicu) {
                pemicu.removeAttribute("aria-busy");
            }
        });
    };

    const kirimForm = function (form, pemicu) {
        const data = new URLSearchParams(new FormData(form));
        const alamat = form.getAttribute("action");
        if (form.method === "get") {
            muat(alamat + "?" + data, {}, form.dataset.tukar, pemicu);
        } else {
            muat(alamat, { method: "POST", body: data }, form.dataset.tukar, pemicu);
        }
    };

    document.addEventListener("submit", function (e) {
        const form = e.target;
        if (!form.dataset.tukar) {
            return;
        }
        e.preventDefault();
        if (form.dataset.tanya) {
            formDitanya = form;
            const konfirmasi = document.getElementById("konfirmasi");
            document.getElementById("judul-konfirmasi").textContent = "Hapus " + form.dataset.tanya + "?";
            gerak("dialog", function () { konfirmasi.showModal(); });
            return;
        }
        kirimForm(form, e.submitter);
    });

    document.addEventListener("click", function (e) {
        const batal = e.target.closest("[data-batal]");
        if (batal) {
            e.preventDefault();
            tutupDialog(batal.closest("dialog"));
            return;
        }
        const setuju = e.target.closest("[data-setuju]");
        if (setuju && formDitanya) {
            kirimForm(formDitanya, setuju);
            formDitanya = null;
            return;
        }
        const tutup = e.target.closest("[data-tutup]");
        if (tutup) {
            tutupToast(tutup.closest(".toast"));
            return;
        }
        const tautan = e.target.closest("a[data-tukar]");
        if (tautan && e.button === 0 && !e.metaKey && !e.ctrlKey && !e.shiftKey && !e.altKey) {
            e.preventDefault();
            muat(tautan.href, {}, tautan.dataset.tukar, tautan);
        }
    });

    document.addEventListener("cancel", function (e) {
        if (e.target instanceof HTMLDialogElement) {
            e.preventDefault();
            tutupDialog(e.target);
        }
    }, true);

    window.addEventListener("pageshow", function (e) {
        if (e.persisted) {
            location.reload();
        }
    });
    window.addEventListener("scroll", aturRingkas, { passive: true });
    window.addEventListener("resize", aturRingkas);
    wadahToast.querySelectorAll(".toast").forEach(siapkanToast);
    siapkan();
}());
