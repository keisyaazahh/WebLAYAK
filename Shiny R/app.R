library(shiny); library(bslib); library(dplyr)
library(ggplot2); library(plotly); library(DT)
library(tidyr); library(e1071)

# BAGIAN 1
judul_penelitian <- paste("Eksplorasi dan Visualisasi Kesenjangan Akses Hunian Layak dan Fasilitas Dasar",
                          "Rumah Tangga Antarprovinsi di Indonesia Tahun 2021 — 2025")
info_kelas <- "Kelompok 3 | SD-A2 | S1 Teknologi Sains Data | FTMM Universitas Airlangga"

anggota <- data.frame(
  nama = c("Nakeisya Zahratul Adhara", "Alisya Silvi Indriani", "Erlita Tanaya Bungarindra", "Aila Noor Salsabilla"),
  nim  = c("164251091", "164251021", "164251032", "164251028"),
  foto = c("kei", "alisya", "erlita", "aila"))

# Tab "Sumber & Metode": paragraf sumber data
teks_sumber <- c(
  "Data sekunder dari Badan Pusat Statistik (BPS) tahun 2021 — 2025, tingkat provinsi.",
  "Unit analisis: provinsi. Variabel berupa persentase rumah tangga (Y dan X1-X6).",
  "Data bersih terdiri atas 160 baris untuk 32 provinsi dengan batas wilayah konsisten dan 18 baris untuk 6 provinsi Papua."
)

# Tab "Sumber & Metode": langkah pre-processing dan analisis (tampil bernomor)
langkah_metode <- c(
  "Pemeriksaan struktur dan tipe data, termasuk koreksi tipe Tahun menjadi bilangan bulat.",
  "Penghapusan baris nasional (INDONESIA) dan baris duplikat.",
  "Koreksi penulisan nama provinsi (mis. DKI Jakarta, DI Yogyakarta).",
  "Penanganan nilai tidak tersedia struktural: empat provinsi baru Papua belum ada pada 2021 — 2023, sehingga dipakai complete-case analysis dan Papua dianalisis terpisah (bukan imputasi).",
  "Identifikasi outlier dengan aturan 1,5 x IQR; nilai ekstrem yang asli tetap dipertahankan sebagai influential observation.",
  "Pembuatan variabel baru X1: persentase rumah tangga dengan luas lantai >= 50 m2. Pengelompokan wilayah kepulauan (Sumatera, Jawa, Bali & Nusa Tenggara, Kalimantan, Sulawesi, Maluku) untuk pewarnaan grafik.",
  "Wilayah Papua dipisah menjadi periode pra-pemekaran (2021 — 2023, Papua induk) dan pasca-pemekaran (2024 — 2025) karena keduanya tidak sebanding.",
  "Statistik deskriptif (termasuk skewness, kurtosis, outlier IQR, dan ukuran kesenjangan antarprovinsi) serta visualisasi.",
  "Uji Friedman (blok = provinsi, perlakuan = tahun) untuk menguji perubahan antartahun, dilanjutkan uji Wilcoxon bertanda berpasangan untuk setiap pasangan tahun dengan koreksi Holm.",
  "Korelasi Spearman sebagai korelasi utama (berbasis peringkat sehingga lebih kokoh terhadap nilai ekstrem) dengan Pearson sebagai pembanding.",
  "Standarisasi z-score sebelum klaster k-means, lalu klaster k-means."
)

# Tab "Sumber & Metode": keterbatasan
teks_keterbatasan <- c(
  "Data berupa persentase agregat provinsi, sehingga kesimpulan bersifat ekologis (tidak berlaku untuk rumah tangga individu).",
  "Provinsi paling tertinggal (Papua Pegunungan, Papua Tengah) tidak masuk analisis tren karena baru tersedia 2024-2025.",
  "Papua dianalisis secara deskriptif, dengan korelasi Spearman dan visualisasi saja: jumlah observasinya sedikit (n = 18 pada data gabungan), ada patahan struktural akibat pemekaran, dan komposisi provinsi berubah antartahun."
)

# Tab "Sumber & Metode": daftar pustaka (format APA 7)
referensi <- c(
  "Badan Pusat Statistik. (2025). Statistik perumahan dan permukiman menurut provinsi, 2021–2025 [Data set]. https://www.bps.go.id",
  "Badan Pusat Statistik. (2026a, 22 Agustus). BPS rilis perdana Statistik Perumahan 2026: Akses rumah layak huni meningkat. https://www.bps.go.id/id/news/2026/08/22/937/bps-rilis-perdana-statistik-perumahan-2026-akses-rumah-layak-huni-meningkat.html",
  "Badan Pusat Statistik. (2026b, 29 April). Statistik berbicara untuk hunian nyata di Papua. https://www.bps.go.id/id/news/2026/04/29/904/statistik-berbicara-untuk-hunian-nyata-di-papua.html",
  "Cheng, C., Messerschmidt, L., Bravo, I., Waldbauer, M., Bhavikatti, R., Schenk, C., Grujic, V., Model, T., Kubinec, R., & Barcelo, J. (2024). A general primer for data harmonization. Scientific Data, 11, 152. https://doi.org/10.1038/s41597-024-02956-3",
  "Friedman, M. (1937). The use of ranks to avoid the assumption of normality implicit in the analysis of variance. Journal of the American Statistical Association, 32(200), 675–701. https://doi.org/10.1080/01621459.1937.10503522",
  "Johnson, R. A., & Bhattacharyya, G. K. (2019). Statistics: Principles and methods (8th ed.). Wiley.",
  "Mitra, R., McGough, S. F., Chakraborti, T., Holmes, C., Copping, R., Hagenbuch, N., Biedermann, S., Noonan, J., Lehmann, B., Shenvi, A., dkk. (2023). Learning from data with structured missingness. Nature Machine Intelligence, 5, 13–23. https://doi.org/10.1038/s42256-022-00596-z",
  "Ross, R. K., Breskin, A., & Westreich, D. (2020). When is a complete-case approach to missing data valid? The importance of effect-measure modification. American Journal of Epidemiology, 189(12), 1583-1589. https://doi.org/10.1093/aje/kwaa124",
  "Shapiro, S. S., & Wilk, M. B. (1965). An analysis of variance test for normality (complete samples). Biometrika, 52(3–4), 591–611. https://doi.org/10.1093/biomet/52.3-4.591",
  "United Nations. (n.d.). Goal 11: Make cities and human settlements inclusive, safe, resilient and sustainable. Department of Economic and Social Affairs. https://sdgs.un.org/goals/goal11",
  "Vitriana, A. (2022). Implementation of SDGs Target 11.1 in metropolitan areas of West Java Indonesia. IOP Conference Series: Earth and Environmental Science, 1058(1), 012025. https://doi.org/10.1088/1755-1315/1058/1/012025"
)

acuan_nasional <- 68.4

# BAGIAN 2. DATA (format RDS)
f_utama <- "data_utama.rds"
f_papua <- "data_papua.rds"

if (!file.exists(f_utama) || !file.exists(f_papua))
  stop("File RDS tidak ditemukan di folder: ", getwd(),
       ". Taruh dua file RDS di folder yang sama dengan app.R.")

prep_rds <- function(df) {
  df |>
    mutate(Provinsi = trimws(as.character(Provinsi)),
           Provinsi = sub("^Dki ", "DKI ", Provinsi),
           Provinsi = sub("^Di ", "DI ", Provinsi),
           Tahun = as.integer(Tahun)) |>
    distinct(Provinsi, Tahun, .keep_all = TRUE)
}

utama <- prep_rds(readRDS(f_utama))
papua <- prep_rds(readRDS(f_papua))

# Wilayah kepulauan (untuk pewarnaan grafik)
wilayah_map <- c(
  "Aceh"="Sumatera","Sumatera Utara"="Sumatera","Sumatera Barat"="Sumatera","Riau"="Sumatera",
  "Jambi"="Sumatera","Sumatera Selatan"="Sumatera","Bengkulu"="Sumatera","Lampung"="Sumatera",
  "Kep. Bangka Belitung"="Sumatera","Kep. Riau"="Sumatera",
  "DKI Jakarta"="Jawa","Jawa Barat"="Jawa","Jawa Tengah"="Jawa","DI Yogyakarta"="Jawa",
  "Jawa Timur"="Jawa","Banten"="Jawa",
  "Bali"="Bali & Nusa Tenggara","Nusa Tenggara Barat"="Bali & Nusa Tenggara",
  "Nusa Tenggara Timur"="Bali & Nusa Tenggara",
  "Kalimantan Barat"="Kalimantan","Kalimantan Tengah"="Kalimantan","Kalimantan Selatan"="Kalimantan",
  "Kalimantan Timur"="Kalimantan","Kalimantan Utara"="Kalimantan",
  "Sulawesi Utara"="Sulawesi","Sulawesi Tengah"="Sulawesi","Sulawesi Selatan"="Sulawesi",
  "Sulawesi Tenggara"="Sulawesi","Gorontalo"="Sulawesi","Sulawesi Barat"="Sulawesi",
  "Maluku"="Maluku","Maluku Utara"="Maluku")
utama$Wilayah <- unname(wilayah_map[utama$Provinsi])
if (anyNA(utama$Wilayah)) {
  message("[LAYAK] Provinsi belum masuk peta wilayah: ",
          paste(unique(utama$Provinsi[is.na(utama$Wilayah)]), collapse = ", "))
  utama$Wilayah[is.na(utama$Wilayah)] <- "Lainnya"
}
papua$Wilayah <- "Papua"
# Papua 2021-2023 = Papua induk (sebelum pemekaran), 2024-2025 = hasil pemekaran: tidak sebanding
papua$Periode <- ifelse(papua$Tahun <= 2023, "Pra-pemekaran (2021-2023)", "Pasca-pemekaran (2024-2025)")
papua$Provinsi_Label <- ifelse(papua$Provinsi == "Papua" & papua$Tahun <= 2023, "Papua (induk)", papua$Provinsi)
kol_bantu <- c("Wilayah", "Periode", "Provinsi_Label")   # tidak ikut ditampilkan/diunduh di tab Data
semua <- bind_rows(utama, papua) |>
  mutate(Kelompok = ifelse(Kelompok_Data == "Papua", "Provinsi Papua", "32 provinsi lain"))

vars <- c("Hunian layak (Y)"           = "Y_Hunian_Layak",
          "Luas lantai >= 50 m2 (X1)"  = "X1_Luas_Lantai_ge50",
          "Rumah milik sendiri (X2)"   = "X2_Kepemilikan_Rumah_Sendiri",
          "Ketahanan bangunan (X3)"    = "X3_Ketahanan_Bangunan_Gabungan",
          "Listrik penerangan (X4)"    = "X4_Penerangan_Listrik",
          "Air minum layak (X5)"       = "X5_Air_Minum_Layak",
          "Sanitasi layak (X6)"        = "X6_Sanitasi_Layak")
lab <- setNames(names(vars), vars)
xvars <- vars[-1]
tahun <- sort(unique(utama$Tahun)); th_akhir <- max(tahun); th_awal <- min(tahun)

kamus <- data.frame(
  Kode = c("Y", "X1", "X2", "X3", "X4", "X5", "X6"),
  Kolom = unname(vars),
  Keterangan = c("Persentase rumah tangga dengan akses hunian layak",
                 "Persentase rumah tangga dengan luas lantai >= 50 m2 (gabungan 3 kategori luas lantai)",
                 "Persentase rumah tangga dengan rumah milik sendiri",
                 "Persentase rumah memenuhi syarat ketahanan bangunan (kota + desa)",
                 "Persentase rumah tangga dengan sumber penerangan listrik",
                 "Persentase rumah tangga dengan akses air minum layak",
                 "Persentase rumah tangga dengan akses sanitasi layak"),
  Satuan = "%")

# BAGIAN 3. WARNA & GAYA (palet terinspirasi drama Start-Up)
navy <- "#13216A"; merah <- "#D9262E"; hijau <- "#2E9B47"; teal <- "#17706B"
kuning <- "#F5C342"; emas <- "#C9930A"; oranye <- "#EE6A2C"; pink <- "#E8508A"; biru <- "#2B59C3"
pelangi <- c(pink, oranye, kuning, hijau, teal, biru)
pal_kat <- c(pink, teal, oranye, biru, hijau, merah, emas, navy)
css_pelangi <- "linear-gradient(90deg,#E8508A,#EE6A2C,#F5C342,#2E9B47,#17706B,#2B59C3)"

tema_gg <- theme_minimal(base_size = 13) +
  theme(text = element_text(colour = navy), axis.text = element_text(colour = "#3b4470"),
        panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#ebe6da"),
        plot.title = element_text(face = "bold"))
fmt <- function(x, d = 1) formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = ".")
gp  <- function(g, ...) ggplotly(g, ...) |> config(displaylogo = FALSE) |>
  layout(hoverlabel = list(bgcolor = "white", bordercolor = "#13216A", font = list(size = 13, color = "#13216A")))

tip <- function(prov, nilai, tahun = NULL, d = 2)
  paste0(prov, if (!is.null(tahun)) paste0(" (", tahun, ")") else "", ": ", fmt(nilai, d), "%")

bin_hist <- function(d, v, bins) {
  x <- d[[v]]; h <- hist(x, breaks = bins, plot = FALSE)
  idx <- cut(x, h$breaks, include.lowest = TRUE, labels = FALSE)
  isi <- vapply(seq_along(h$counts), function(i) {
    w <- which(idx == i)
    if (!length(w)) "" else if (length(w) <= 8)
      paste0("<br>", paste(tip(d$Provinsi[w], x[w], if ("Tahun" %in% names(d)) d$Tahun[w]), collapse = "<br>"))
    else ""
  }, character(1))
  data.frame(xmin = head(h$breaks, -1), xmax = h$breaks[-1], n = h$counts) |>
    mutate(teks = paste0("Rentang ", fmt(xmin), " – ", fmt(xmax), "%<br>Jumlah: ", n, isi))
}

tautan <- function(teks) HTML(gsub("(https?://[^[:space:]<]+[^[:space:]<.,;)])",
                                   '<a href="\\1" target="_blank">\\1</a>', teks))

# BAGIAN 3b. FUNGSI & TABEL ANALISIS
vsemua <- c(unname(xvars), "Y_Hunian_Layak")
pal_wilayah <- setNames(pal_kat, c("Sumatera", "Jawa", "Bali & Nusa Tenggara", "Kalimantan",
                                   "Sulawesi", "Maluku", "Papua", "Lainnya"))

deskriptif <- function(d, v = vsemua) {
  s <- do.call(rbind, lapply(v, function(a) {
    x <- d[[a]]; q <- unname(quantile(x, c(.25, .75))); iq <- q[2] - q[1]
    data.frame(Variabel = unname(lab[a]), n = length(x), Mean = mean(x), Median = median(x),
               SD = sd(x), CV_persen = 100 * sd(x) / mean(x), Min = min(x), Q1 = q[1], Q3 = q[2],
               Max = max(x), IQR = iq, Skewness = e1071::skewness(x, type = 2),
               Kurtosis = e1071::kurtosis(x, type = 2),
               Jml_Outlier_IQR = sum(x < q[1] - 1.5 * iq | x > q[2] + 1.5 * iq), row.names = NULL)
  }))
  s[-1] <- lapply(s[-1], round, 2)
  s
}
desk_utama <- deskriptif(utama)
desk_papua <- deskriptif(papua)

desk_tahun <- utama |> group_by(Tahun) |>
  summarise(across(all_of(vsemua), list(mean = mean, sd = sd), .names = "{.col}__{.fn}"), .groups = "drop") |>
  mutate(across(-Tahun, ~ round(.x, 2)))

desk_papua_periode <- papua |> group_by(Periode) |>
  summarise(n = n(), across(all_of(vsemua), ~ round(mean(.x), 2), .names = "mean_{.col}"), .groups = "drop")

rank_utama <- utama |> group_by(Provinsi, Wilayah) |>
  summarise(Y_rata2 = mean(Y_Hunian_Layak), Y_2021 = Y_Hunian_Layak[Tahun == 2021],
            Y_2025 = Y_Hunian_Layak[Tahun == 2025], Perubahan = Y_2025 - Y_2021, .groups = "drop") |>
  arrange(desc(Y_rata2)) |> mutate(Peringkat = row_number()) |>
  mutate(across(where(is.numeric), ~ round(.x, 2)))

kesenjangan <- utama |> group_by(Tahun) |>
  summarise(Min = min(Y_Hunian_Layak), Max = max(Y_Hunian_Layak), Rentang = Max - Min,
            Rasio_Max_Min = Max / Min,
            CV_persen = sd(Y_Hunian_Layak) / mean(Y_Hunian_Layak) * 100, .groups = "drop") |>
  mutate(across(-Tahun, ~ round(.x, 2)))

mat_fr <- function(a) utama |> arrange(Tahun) |> select(Provinsi, Tahun, nilai = all_of(a)) |>
  pivot_wider(names_from = Tahun, values_from = nilai) |> select(-Provinsi) |> as.matrix()

friedman_satu <- function(a) {
  m <- mat_fr(a); ft <- friedman.test(m); n <- nrow(m); k <- ncol(m)
  data.frame(Variabel = unname(lab[a]), n_blok = n, k_tahun = k, Chi2 = unname(ft$statistic),
             df = unname(ft$parameter), p_value = ft$p.value,
             Kendall_W = unname(ft$statistic) / (n * (k - 1)))
}
hasil_friedman <- do.call(rbind, lapply(vsemua, friedman_satu))
hasil_friedman$Signifikan_5persen <- ifelse(hasil_friedman$p_value < 0.05, "Ya", "Tidak")
hasil_friedman <- hasil_friedman |>
  mutate(across(c(Chi2, Kendall_W), ~ round(.x, 3)), p_value = signif(p_value, 3))

wilcoxon_pasangan <- function(a) {
  m  <- mat_fr(a)
  ps <- t(combn(colnames(m), 2))
  h  <- do.call(rbind, lapply(seq_len(nrow(ps)), function(i) {
    x <- m[, ps[i, 2]]; y <- m[, ps[i, 1]]; s <- x - y
    u <- suppressWarnings(wilcox.test(x, y, paired = TRUE))
    data.frame(Variabel = a, Tahun_A = ps[i, 1], Tahun_B = ps[i, 2],
               Median_selisih = round(median(s), 2),
               Naik = sum(s > 0), Turun = sum(s < 0), Tetap = sum(s == 0),
               V = unname(u$statistic), p_value = u$p.value, row.names = NULL)
  }))
  h$p_Holm  <- p.adjust(h$p_value, method = "holm")
  h$p_value <- signif(h$p_value, 3)
  h$p_Holm  <- signif(h$p_Holm, 3)
  h
}
posthoc_all <- do.call(rbind, lapply(vsemua, wilcoxon_pasangan))
posthoc_all$Signifikan <- ifelse(posthoc_all$p_Holm < 0.05, "Ya", "Tidak")

# Helper teks interpretasi otomatis
fmt_p <- function(p) ifelse(p < 0.001, "< 0,001", fmt(p, 3))
kategori_w <- function(w) ifelse(w < 0.1, "sangat lemah", ifelse(w < 0.3, "lemah",
                                                                 ifelse(w < 0.5, "sedang", "kuat")))
kategori_r <- function(r) {
  a <- abs(r)
  ifelse(a < 0.2, "sangat lemah",
         ifelse(a < 0.4, "lemah",
                ifelse(a < 0.6, "sedang",
                       ifelse(a < 0.8, "kuat", "sangat kuat"))))
}
label_cak <- function(cak) switch(cak,
                                  utama = "32 provinsi dengan batas wilayah konsisten",
                                  papua = "wilayah Papua",
                                  "seluruh provinsi yang tersedia")
interp_box <- function(...) div(class = "interpretasi", tags$b("Interpretasi: "), ...)

rank_long <- do.call(rbind, lapply(vsemua, function(a) {
  rr <- colMeans(t(apply(mat_fr(a), 1, rank)))
  data.frame(Variabel = a, Tahun = as.integer(names(rr)), Rata_rank = round(unname(rr), 2))
}))
rank_wide <- rank_long |> mutate(Variabel = unname(lab[Variabel])) |>
  pivot_wider(names_from = Tahun, values_from = Rata_rank)

korelasi <- function(d, metode) {
  p <- length(vsemua)
  r <- matrix(NA_real_, p, p, dimnames = list(vsemua, vsemua)); pv <- r
  for (i in 1:p) for (j in 1:p) {
    if (i == j) { r[i, j] <- 1; next }
    ct <- tryCatch(suppressWarnings(cor.test(d[[vsemua[i]]], d[[vsemua[j]]], method = metode, exact = FALSE)),
                   error = function(e) NULL)
    if (!is.null(ct)) { r[i, j] <- unname(ct$estimate); pv[i, j] <- ct$p.value }
  }
  list(r = r, p = pv)
}

# BAGIAN 4. ANGKA RINGKAS UNTUK BERANDA
r_tahun <- utama |> group_by(Tahun) |> summarise(m = mean(Y_Hunian_Layak), .groups = "drop")
m_awal <- r_tahun$m[1]; m_akhir <- r_tahun$m[nrow(r_tahun)]
s_akhir <- semua |> filter(Tahun == th_akhir) |> arrange(desc(Y_Hunian_Layak))
p_atas <- s_akhir[1, ]; p_bawah <- s_akhir[nrow(s_akhir), ]
n_bawah <- sum(s_akhir$Y_Hunian_Layak < acuan_nasional)
kor_akhir <- sapply(xvars, function(v) cor(utama[[v]], utama$Y_Hunian_Layak, method = "spearman"))
i_kuat <- which.max(abs(kor_akhir))
x_kuat <- unname(xvars[i_kuat]); r_kuat <- unname(kor_akhir[i_kuat])
pg <- papua |> filter(Tahun == th_akhir) |> arrange(Y_Hunian_Layak) |> slice(1)

# BAGIAN 5. KOMPONEN TAMPILAN
css <- tags$style(HTML(paste0("
body {background: #FAF6EE;}
.bslib-sidebar-layout > .sidebar {background-image: linear-gradient(180deg, #0F1B3D 0%, #1A2D68 55%, #136F68 100%); color: #fff;}
.brand {font-family: Georgia, serif; font-size: 2.5rem; font-weight: 800; letter-spacing: .16em; line-height: 1;
        background: ", css_pelangi, "; -webkit-background-clip: text; background-clip: text; color: transparent;}
.brand-sub {font-size: .7rem; letter-spacing: .06em; color: #C9D6F2; margin-top: .3rem;}
.menu-label {font-size: .68rem; letter-spacing: .14em; color: #9FB1DE; margin: 1.1rem 0 .4rem; font-weight: 700;}
#menu .radio {margin: 0;}
#menu .radio label {display: block; padding: .55rem .8rem; border-radius: .6rem; cursor: pointer; color: #E8EEFC; transition: background .15s;}
#menu .radio label:hover {background: rgba(255,255,255,.08);}
#menu input[type=radio] {display: none;}
#menu .radio label:has(input:checked) {background: rgba(255,255,255,.17); box-shadow: inset 4px 0 0 #F5A524; color: #fff; font-weight: 700;}
#menu .fa {width: 1.3rem;}
.anggota {display: flex; align-items: center; gap: .6rem; margin: .45rem 0;}
.avatar img {width: 100%; height: 100%; object-fit: cover; border-radius: 50%;}
.avatar {width: 40px; height: 40px; overflow: hidden; border-radius: 50%; display: flex; align-items: center; justify-content: center;
         font-weight: 700; font-size: .78rem; color: #fff; flex-shrink: 0; border: 2px solid rgba(255,255,255,.6);}
.anggota .nm {font-size: .84rem; line-height: 1.15; color: #fff;} .anggota .nim {font-size: .72rem; color: #B3C2E6;}
.info-sumber {background: rgba(255,255,255,.09); border-radius: .7rem; padding: .7rem .8rem; font-size: .77rem; color: #DCE5F8; margin-top: 1rem;}
.banner {position: relative; border-radius: 1rem; overflow: hidden; color: #fff; padding: 1.5rem 1.6rem 1.3rem; margin-bottom: 1rem;
         background: linear-gradient(120deg, #0F1B3D 0%, #24429F 50%, #136F68 100%);
         display: flex; gap: 1rem; align-items: center; justify-content: space-between; flex-wrap: wrap;}
.banner::before {content: ''; position: absolute; left: 0; right: 0; top: 0; height: 6px; background: ", css_pelangi, ";}
.banner-label {font-size: .72rem; letter-spacing: .14em; color: #F5A524; font-weight: 700;}
.banner h2 {color: #fff; margin: .2rem 0 .35rem; font-size: 1.55rem;}
.banner p {margin: 0; color: #DCE5F8; max-width: 60rem;}
.sdgs {background: linear-gradient(135deg, #F5A524, #FF7A59); color: #0F1B3D; border-radius: .7rem; padding: .55rem .8rem;
      display: flex; gap: .55rem; align-items: center;}
.sdgs .no {font-size: 2rem; font-weight: 800; line-height: 1;} .sdgs .tx {font-size: .68rem; line-height: 1.2; font-weight: 700;}
.temuan {border-radius: .9rem; height: 100%; padding: 1rem 1.1rem; border: 1px solid #ece7dc; border-top: 5px solid var(--aksen);
         background: linear-gradient(180deg, color-mix(in srgb, var(--aksen) 13%, #fff) 0%, #fff 60%);
         box-shadow: 0 2px 10px rgba(15,27,61,.06);}
.temuan-label {font-size: .68rem; letter-spacing: .1em; color: #6b7280; font-weight: 700;}
.temuan-angka {font-size: 1.9rem; font-weight: 800; color: var(--aksen); line-height: 1.15; margin: .3rem 0;}
.temuan-judul {font-weight: 700; color: #0F1B3D; margin-bottom: .3rem;}
.temuan p {font-size: .87rem; color: #4b5563; margin: 0;}
.card {border-radius: .9rem; border: 1px solid #ece7dc; box-shadow: 0 2px 10px rgba(15,27,61,.05);}
.card-header {background: transparent; font-weight: 700; color: #0F1B3D; border-bottom: 3px solid; border-image: ", css_pelangi, " 1;}
.nav-link.active {color: #0F1B3D !important; font-weight: 700;}
.kontrol {background: #fff; border-radius: .9rem; border: 1px solid #ece7dc; padding: .9rem 1rem .1rem; margin-bottom: 1rem;}
.catatan {color: #5b6670; font-size: .9rem;}
.interpretasi {background: #FFF8E6; border-left: 4px solid #F5C342; border-radius: .5rem; padding: .75rem 1rem; margin: .85rem 0; color: #0F1B3D; font-size: .93rem; line-height: 1.58;}
")))

banner <- function(label, judul, deskripsi = "")
  div(class = "banner",
      div(div(class = "banner-label", label), h2(judul), p(deskripsi)),
      div(class = "sdgs", div(class = "no", "11"),
          div(class = "tx", "SDGs 11", br(), "Kota & Permukiman", br(), "Berkelanjutan")))

temuan <- function(no, label, angka, judul, isi, warna)
  div(class = "temuan", style = paste0("--aksen:", warna),
      div(class = "temuan-label", paste0("TEMUAN ", no, " | ", label)),
      div(class = "temuan-angka", angka), div(class = "temuan-judul", judul), p(isi))

kontrol <- function(...) div(class = "kontrol", layout_columns(fill = FALSE, ...))

inisial <- function(n) toupper(paste(substr(strsplit(n, " ")[[1]][1:2], 1, 1), collapse = ""))
cari_foto <- function(kunci) {
  if (!dir.exists("www")) return(NA_character_)
  f <- list.files("www", pattern = "\\.(jpe?g|png|webp|gif)$", ignore.case = TRUE)
  h <- f[startsWith(tolower(f), tolower(kunci))]
  if (length(h)) h[1] else NA_character_
}
anggota$file_foto <- vapply(anggota$foto, cari_foto, character(1))
if (dir.exists("www")) addResourcePath("foto_layak", normalizePath("www"))
message("[LAYAK] Folder kerja: ", getwd())
message("[LAYAK] Folder www ada: ", dir.exists("www"),
        " | Isi www: ", if (dir.exists("www")) paste(list.files("www"), collapse = ", ") else "-",
        " | Foto terpakai: ", paste(na.omit(anggota$file_foto), collapse = ", "))
daftar_anggota <- lapply(seq_len(nrow(anggota)), function(i)
  div(class = "anggota",
      div(class = "avatar", style = paste0("background:", pal_kat[i]),
          if (!is.na(anggota$file_foto[i])) img(src = paste0("foto_layak/", utils::URLencode(anggota$file_foto[i])), alt = anggota$nama[i])
          else inisial(anggota$nama[i])),
      div(div(class = "nm", anggota$nama[i]), div(class = "nim", anggota$nim[i]))))

menu_pilihan <- c("beranda", "data", "eksplorasi", "friedman", "korelasi", "klaster", "papua", "metode")
menu_nama <- list(
  tagList(icon("house"), "Beranda"), tagList(icon("table"), "Data"),
  tagList(icon("chart-column"), "Eksplorasi"), tagList(icon("ranking-star"), "Uji Friedman"),
  tagList(icon("chart-line"), "Korelasi"),
  tagList(icon("circle-nodes"), "Klaster"), tagList(icon("location-dot"), "Sorotan Papua"),
  tagList(icon("book-open"), "Sumber & Metode"))

pilih_var  <- function(id, label = "Indikator") selectInput(id, label, vars)
pilih_th   <- function(id, label = "Tahun") sliderInput(id, label, th_awal, th_akhir, th_akhir, step = 1, sep = "")
pilih_cak  <- function(id, sel = "semua", papua = FALSE)
  radioButtons(id, "Cakupan provinsi",
               c("Semua yang tersedia" = "semua", "32 provinsi (tanpa Papua)" = "utama",
                 if (papua) c("Papua saja" = "papua")),
               selected = sel, inline = TRUE)

# BAGIAN 6. UI
tema <- bs_theme(version = 5, bg = "#FAF6EE", fg = navy, primary = teal, secondary = oranye,
                 base_font = "system-ui, -apple-system, 'Segoe UI', sans-serif",
                 heading_font = "Georgia, 'Times New Roman', serif")

ui <- page_sidebar(
  window_title = "LAYAK", theme = tema, fillable = FALSE,
  sidebar = sidebar(
    width = 285, bg = navy, open = "desktop",
    div(class = "brand", "LAYAK"),
    div(class = "brand-sub", "Living | Access | Yield | Adequacy | Knowledge"),
    div(class = "menu-label", "MENU NAVIGASI"),
    radioButtons("menu", NULL, choiceNames = menu_nama, choiceValues = menu_pilihan),
    div(class = "menu-label", "ANGGOTA KELOMPOK 3"),
    daftar_anggota,
    div(class = "info-sumber", tags$b("Sumber & cakupan data"), br(),
        "Badan Pusat Statistik (BPS), ", th_awal, "—", th_akhir, ". 38 provinsi; tren memakai 32 provinsi ",
        "dengan batas wilayah konsisten. Variabel: Y + X1-X6.")),
  tags$head(css),
  
  navset_hidden(id = "halaman",
                
                # BERANDA
                nav_panel_hidden("beranda",
                                 banner("BERANDA | RINGKASAN TEMUAN", "Sudah layakkah hunian rumah tangga Indonesia?",
                                        paste0(judul_penelitian, ". ", info_kelas, ".")),
                                 layout_column_wrap(width = "290px", fill = FALSE, heights_equal = "row",
                                                    temuan(1, paste0("TREN ", th_awal, "—", th_akhir), paste0(fmt(m_awal), " -> ", fmt(m_akhir)),
                                                           "Rata-rata hunian layak 32 provinsi",
                                                           paste0("Berubah ", if (m_akhir >= m_awal) "+" else "", fmt(m_akhir - m_awal),
                                                                  " poin pada provinsi dengan batas wilayah konsisten."), teal),
                                                    temuan(2, paste0("DISPARITAS ", th_akhir), paste0(fmt(p_atas$Y_Hunian_Layak), " vs ", fmt(p_bawah$Y_Hunian_Layak)),
                                                           paste(p_atas$Provinsi, "vs", p_bawah$Provinsi),
                                                           paste0("Selisih ", fmt(p_atas$Y_Hunian_Layak - p_bawah$Y_Hunian_Layak),
                                                                  " poin antara provinsi tertinggi dan terendah (", nrow(s_akhir), " provinsi)."), pink),
                                                    temuan(3, "ACUAN NASIONAL", paste(n_bawah, "dari", nrow(s_akhir)),
                                                           paste0("Provinsi di bawah angka nasional ", fmt(acuan_nasional), "%"),
                                                           paste0("Jumlah provinsi pada ", th_akhir, " yang persentase hunian layaknya di bawah angka nasional BPS."), oranye),
                                                    temuan(4, "PREDIKTOR TERKUAT", paste0("rho = ", fmt(r_kuat, 2)), lab[[x_kuat]],
                                                           paste0("Korelasi Spearman terkuat dengan hunian layak (32 provinsi, ", th_awal, " — ", th_akhir, ", n = ", nrow(utama), ")."), hijau),
                                                    temuan(5, "SOROTAN PAPUA", paste0(fmt(pg$Y_Hunian_Layak), "%"), paste(pg$Provinsi, th_akhir),
                                                           paste0("Hunian layak terendah; sanitasi layak hanya ", fmt(pg$X6_Sanitasi_Layak), "%."), merah)),
                                 br(),
                                 layout_columns(col_widths = c(7, 5),
                                                card(card_header(paste0("Rata-rata hunian layak 32 provinsi, ", th_awal, " — ", th_akhir)),
                                                     plotlyOutput("b_tren", height = "340px"),
                                                     p(class = "catatan", "Garis = rata-rata; pita = rentang kuartil 1 sampai kuartil 3 antarprovinsi.")),
                                                card(card_header(paste0("5 tertinggi & 5 terendah, ", th_akhir)),
                                                     plotlyOutput("b_top", height = "340px"),
                                                     p(class = "catatan", paste0("Garis putus-putus = angka nasional ", fmt(acuan_nasional), "%.")))),
                                 uiOutput("b_interp")),
                
                # DATA
                # DATA
                nav_panel_hidden("data",
                                 banner("DATA", "Dataset bersih yang dianalisis",
                                        "Data utama 32 provinsi (2021 — 2025) dan data khusus 6 provinsi Papua, beserta kamus variabel."),
                                 navset_card_tab(
                                   nav_panel("32 provinsi",
                                             div(class = "d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2",
                                                 span(class = "catatan", "Dataset utama: 32 provinsi × 5 tahun (160 baris observasi)."),
                                                 downloadButton("d1", "Unduh CSV (32 Provinsi)", class = "btn-primary btn-sm")),
                                             DTOutput("t1")),
                                   nav_panel("6 provinsi Papua",
                                             div(class = "d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2",
                                                 span(class = "catatan", "Dataset khusus wilayah Papua: pra dan pasca pemekaran (18 baris observasi)."),
                                                 downloadButton("d2", "Unduh CSV (Papua)", class = "btn-primary btn-sm")),
                                             DTOutput("t2")),
                                   nav_panel("Kamus variabel", tableOutput("kamus")))),
                
                # EKSPLORASI
                nav_panel_hidden("eksplorasi",
                                 banner("EKSPLORASI", "Statistik deskriptif, peringkat, distribusi, dan tren",
                                        "Pilih indikator, tahun, dan cakupan provinsi. Tren dan boxplot antartahun selalu memakai 32 provinsi."),
                                 kontrol(col_widths = c(3, 3, 3, 3),
                                         pilih_var("v"), pilih_th("thn"), pilih_cak("cak", papua = TRUE),
                                         selectizeInput("pv", "Provinsi (tab Tren)", sort(unique(semua$Provinsi)),
                                                        selected = c("DKI Jakarta", "Jawa Timur", "Bali", "Nusa Tenggara Timur"), multiple = TRUE)),
                                 navset_card_tab(
                                   nav_panel("Statistik deskriptif", DTOutput("desk"), uiOutput("desk_interp"),
                                             p(class = "catatan", "Tahun dan cakupan mengikuti pilihan di atas. CV = koefisien variasi (SD / rata-rata x 100%).",
                                               "Skewness/kurtosis tipe 2; outlier dengan aturan 1,5 x IQR.")),
                                   nav_panel("Deskriptif gabungan 2021 — 2025",
                                             h6("32 provinsi x 5 tahun (n = 160)"), DTOutput("desk_gab_u"),
                                             h6(class = "mt-3", "Papua (6 provinsi, n = 18)"), DTOutput("desk_gab_p"),
                                             h6(class = "mt-3", "Rata-rata dan SD per tahun (32 provinsi)"), DTOutput("desk_th"),
                                             uiOutput("desk_gab_interp")),
                                   nav_panel("Kesenjangan",
                                             h6("Kesenjangan hunian layak antarprovinsi per tahun (32 provinsi)"), DTOutput("kes"),
                                             uiOutput("kes_interp"),
                                             p(class = "catatan", "Rentang = maks - min; rasio = maks / min; CV = SD / rata-rata x 100%.")),
                                   nav_panel("Peringkat", uiOutput("rank_ui"), uiOutput("rank_p_interp"),
                                             p(class = "catatan", "Warna gradasi mengikuti nilai. Garis tepi biru tua = provinsi Papua.",
                                               "Garis putus-putus = angka nasional (untuk Y) atau rata-rata (untuk X).")),
                                   nav_panel("Peringkat rata-rata 2021 — 2025",
                                             plotlyOutput("rank_avg", height = "780px"), uiOutput("rank_avg_interp"), DTOutput("rank_tbl"),
                                             p(class = "catatan", "32 provinsi, diwarnai menurut wilayah kepulauan.")),
                                   nav_panel("Distribusi",
                                             layout_columns(col_widths = c(6, 6),
                                                            div(plotlyOutput("hist", height = "380px"),
                                                                p(class = "catatan", "Garis penuh = rata-rata, putus-putus = median (tahun terpilih).")),
                                                            plotlyOutput("box", height = "380px")),
                                             uiOutput("outlier"), uiOutput("dist_interp")),
                                   nav_panel("Histogram semua indikator",
                                             radioButtons("ds_h", NULL, c("32 provinsi (n = 160)" = "utama", "Papua (n = 18)" = "papua"), inline = TRUE),
                                             plotlyOutput("hist_all", height = "640px"), uiOutput("hist_all_interp")),
                                   nav_panel("Boxplot semua indikator",
                                             plotlyOutput("box_all", height = "640px"), br(),
                                             plotlyOutput("box_prov", height = "820px"), uiOutput("box_all_interp")),
                                   nav_panel("Tren", plotlyOutput("tren", height = "450px"), uiOutput("tren_interp"),
                                             p(class = "catatan", "Garis putus-putus biru tua = rata-rata 32 provinsi.")),
                                   nav_panel("Tren semua provinsi", plotlyOutput("spag", height = "480px"), uiOutput("spag_interp"),
                                             p(class = "catatan", "Garis hitam tebal = rata-rata 32 provinsi; warna = wilayah kepulauan.")),
                                   nav_panel("Tren rata-rata indikator", plotlyOutput("line_all", height = "560px"), uiOutput("line_all_interp")))),
                
                # UJI FRIEDMAN
                nav_panel_hidden("friedman",
                                 banner("UJI FRIEDMAN", "Apakah indikator berubah antartahun?",
                                        "Blok = provinsi (n = 32), perlakuan = tahun (k = 5). Uji nonparametrik untuk data panel seimbang, dilanjutkan uji Wilcoxon bertanda berpasangan per pasangan tahun."),
                                 kontrol(col_widths = 6, pilih_var("vf", "Indikator (tab Wilcoxon dan rank)")),
                                 navset_card_tab(
                                   nav_panel("Uji Friedman", DTOutput("fr_tab"), uiOutput("fr_interp"),
                                             p(class = "catatan", "Kendall's W = Chi2 / (n x (k - 1)): ukuran besarnya efek tahun (0 = tidak ada, 1 = semua provinsi berubah searah).")),
                                   nav_panel("Uji lanjut Wilcoxon", DTOutput("wil_tab"), uiOutput("wil_interp"),
                                             p(class = "catatan", "Uji Wilcoxon bertanda berpasangan untuk setiap pasangan tahun pada 32 provinsi yang sama. Median selisih = tahun B dikurangi tahun A; Naik/Turun/Tetap = jumlah provinsi. Karena ada 10 perbandingan, p-value dikoreksi Holm (p_Holm); signifikan bila p_Holm < 0,05.")),
                                   nav_panel("Rata-rata rank per tahun", plotlyOutput("rank_plot", height = "380px"), uiOutput("rank_interp"), DTOutput("rank_tab"),
                                             p(class = "catatan", "Rank 1 = nilai terendah di antara 5 tahun untuk provinsi tersebut; rata-rata rank dihitung antarprovinsi.")))),
                
                # KORELASI
                nav_panel_hidden("korelasi",
                                 banner("KORELASI", "Hubungan hunian layak dengan fasilitas dasar",
                                        "Korelasi Spearman (Pearson sebagai pembanding) dan scatter plot."),
                                 kontrol(col_widths = c(3, 3, 3, 3),
                                         selectInput("thn_c", "Periode", c("Semua tahun (gabungan 32 provinsi)" = 0, tahun), selected = 0),
                                         pilih_cak("cak_c", "utama", papua = TRUE),
                                         radioButtons("met", "Metode korelasi", c("Spearman" = "spearman", "Pearson" = "pearson"), selected = "spearman", inline = TRUE),
                                         selectInput("xv", "Sumbu X (scatter)", xvars, selected = x_kuat)),
                                 uiOutput("c_note"),
                                 navset_card_tab(
                                   nav_panel("Heatmap korelasi", plotlyOutput("heat", height = "520px"), uiOutput("kor_interp"),
                                             p(class = "catatan", "Metode korelasi mengikuti pilihan di atas. Spearman = korelasi utama; Pearson sebagai pembanding. Uji signifikansi (p-value) untuk X terhadap Y ada di tab Korelasi X terhadap Y.")),
                                   nav_panel("Korelasi X terhadap Y", DTOutput("kor_xy"), uiOutput("kor_xy_interp")),
                                   nav_panel("Scatter vs Y", plotlyOutput("sc", height = "480px"), uiOutput("sc_interp")))),
                
                # KLASTER
                nav_panel_hidden("klaster",
                                 banner("KLASTER", "Pengelompokan provinsi dengan k-means",
                                        "Variabel distandarisasi (z-score), k-means dengan nstart = 25 dan seed 123. Klaster 1 = rata-rata hunian layak tertinggi."),
                                 kontrol(col_widths = c(4, 4, 4),
                                         pilih_th("thn_k"), sliderInput("k", "Jumlah klaster (k)", 2, 6, 3, step = 1), pilih_cak("cak_k", papua = TRUE)),
                                 uiOutput("k_note"),
                                 navset_card_tab(
                                   nav_panel("Peta klaster (PCA)", plotlyOutput("pca", height = "500px"), uiOutput("klaster_interp")),
                                   nav_panel("Profil klaster", DTOutput("prof"), br(), tableOutput("anggota_k"), uiOutput("prof_interp")),
                                   nav_panel("Menentukan k",
                                             layout_columns(col_widths = c(6, 6),
                                                            plotlyOutput("elbow", height = "360px"), plotlyOutput("sil", height = "360px")),
                                             uiOutput("k_eval_interp"),
                                             p(class = "catatan", "Elbow: pilih k saat penurunan SS mulai melandai.",
                                               "Silhouette: semakin tinggi, semakin baik pemisahan klaster.")))),
                
                # SOROTAN PAPUA
                nav_panel_hidden("papua",
                                 banner("SOROTAN PAPUA", "Enam provinsi Papua setelah pemekaran 2022",
                                        paste("Dianalisis terpisah karena pemekaran membuat data Papua tidak sebanding antartahun.",
                                              "Rendahnya hunian layak di Papua sudah terlihat sebelum pemekaran.")),
                                 kontrol(col_widths = c(6, 6),
                                         pilih_var("vp"),
                                         selectInput("thn_p", "Tahun (grafik perbandingan)", tahun, th_akhir)),
                                 navset_card_tab(
                                   nav_panel("Tren Papua & Papua Barat", plotlyOutput("p_tren", height = "430px"), uiOutput("p_tren_interp"),
                                             p(class = "catatan", "Garis putus-putus: data mulai mengikuti wilayah hasil pemekaran.",
                                               "Lonjakan Papua 2024 adalah efek perubahan wilayah, bukan perbaikan kondisi.")),
                                   nav_panel("Tren semua wilayah Papua", plotlyOutput("p_tren_all", height = "430px"), uiOutput("p_tren_all_interp"),
                                             p(class = "catatan", "Garis putus-putus: data mulai mengikuti wilayah hasil pemekaran.",
                                               "Papua (induk) 2021 — 2023 tidak sebanding dengan Papua 2024 — 2025; lonjakan 2024 adalah efek perubahan wilayah, bukan perbaikan kondisi.")),
                                   nav_panel("Papua vs rata-rata 32 provinsi", plotlyOutput("p_bar", height = "430px"), uiOutput("p_bar_interp"), uiOutput("p_note")),
                                   nav_panel("Pra vs pasca pemekaran", plotlyOutput("p_box", height = "640px"),
                                             h6(class = "mt-3", "Rata-rata per periode"), DTOutput("p_per"), uiOutput("p_per_interp")))),
                
                # SUMBER & METODE
                nav_panel_hidden("metode",
                                 banner("SUMBER & METODE", "Sumber data, metode, dan keterbatasan"),
                                 layout_columns(col_widths = c(6, 6),
                                                card(card_header("Sumber data"), tags$ul(lapply(teks_sumber, function(t) tags$li(tautan(t))))),
                                                card(card_header("Keterbatasan"), tags$ul(lapply(teks_keterbatasan, tags$li)))),
                                 card(card_header("Tahapan pre-processing & analisis"), tags$ol(lapply(langkah_metode, tags$li))),
                                 card(card_header("Daftar pustaka"), lapply(referensi, function(r) p(class = "catatan", tautan(r)))))
  )
)

# BAGIAN 7. SERVER
server <- function(input, output, session) {
  observeEvent(input$menu, nav_select("halaman", input$menu))
  
  pilih_data <- function(th, cak) {
    d <- switch(cak, utama = utama, papua = papua, semua)
    d |> filter(Tahun == as.integer(th))
  }
  
  # Beranda
  output$b_tren <- renderPlotly({
    r <- utama |> group_by(Tahun) |>
      summarise(rata = mean(Y_Hunian_Layak), q1 = quantile(Y_Hunian_Layak, .25),
                q3 = quantile(Y_Hunian_Layak, .75), .groups = "drop")
    g <- ggplot(r, aes(Tahun)) +
      geom_ribbon(aes(ymin = q1, ymax = q3), fill = teal, alpha = .18) +
      geom_line(aes(y = rata), colour = navy, linewidth = 1.2) +
      geom_point(aes(y = rata, text = paste0("Tahun ", Tahun, "<br>Rata-rata: ", fmt(rata, 2), "%<br>Kuartil 1–3: ",
                                             fmt(q1, 2), " – ", fmt(q3, 2), "%")), colour = oranye, size = 3.5) +
      labs(x = NULL, y = "Hunian layak (%)") + tema_gg
    gp(g, tooltip = "text")
  })
  output$b_top <- renderPlotly({
    d <- bind_rows(head(s_akhir, 5), tail(s_akhir, 5)) |> arrange(Y_Hunian_Layak) |>
      mutate(Provinsi = factor(Provinsi, levels = Provinsi))
    g <- ggplot(d, aes(Provinsi, Y_Hunian_Layak, fill = Y_Hunian_Layak,
                       text = tip(Provinsi, Y_Hunian_Layak))) +
      geom_col() + geom_hline(yintercept = acuan_nasional, linetype = "dashed", colour = navy) +
      scale_fill_gradientn(colours = pelangi, limits = c(0, 100), guide = "none") +
      coord_flip() + labs(x = NULL, y = "Hunian layak (%)") + tema_gg
    gp(g, tooltip = "text")
  })
  output$b_interp <- renderUI({
    interp_box(
      paste0("Secara keseluruhan, rata-rata akses hunian layak pada 32 provinsi konsisten meningkat dari ",
             fmt(m_awal), "% (", th_awal, ") menjadi ", fmt(m_akhir), "% (", th_akhir, "). "),
      paste0("Namun, ketimpangan spasial tetap tajam pada ", th_akhir, ": ", p_atas$Provinsi, " memimpin di posisi teratas (",
             fmt(p_atas$Y_Hunian_Layak), "%), sedangkan ", p_bawah$Provinsi, " berada di posisi terendah (",
             fmt(p_bawah$Y_Hunian_Layak), "%), dan masih terdapat ", n_bawah, " dari ", nrow(s_akhir),
             " provinsi yang belum mencapai acuan nasional ", fmt(acuan_nasional), "%."))
  })
  
  # Data
  out_dt <- function(d) datatable(d, rownames = FALSE, filter = "top",
                                  options = list(pageLength = 10, scrollX = TRUE))
  output$t1 <- renderDT(out_dt(select(utama, -any_of(kol_bantu)))); output$t2 <- renderDT(out_dt(select(papua, -any_of(kol_bantu))))
  output$d1 <- downloadHandler(function() "Data_Bersih_Utama_32_Provinsi_2021-2025.csv",
                               function(f) write.csv(select(utama, -any_of(kol_bantu)), f, row.names = FALSE))
  output$d2 <- downloadHandler(function() "Data_Bersih_Papua_2021-2025.csv",
                               function(f) write.csv(select(papua, -any_of(kol_bantu)), f, row.names = FALSE))
  output$kamus <- renderTable(kamus, striped = TRUE)
  
  # Eksplorasi
  dt_ringkas <- function(d) datatable(d, rownames = FALSE, options = list(dom = "t", scrollX = TRUE, pageLength = 20))
  output$desk <- renderDT(dt_ringkas(deskriptif(pilih_data(input$thn, input$cak))))
  output$desk_interp <- renderUI({
    d <- pilih_data(input$thn, input$cak); v <- input$v; x <- d[[v]]
    mn <- mean(x); md <- median(x); sdv <- sd(x); cv <- 100 * sdv / mn
    sk <- e1071::skewness(x, type = 2)
    arah_sk <- if (is.na(sk) || abs(sk) < 0.2) "relatif simetris"
    else if (sk < 0) "menceng ke kiri (skewness negatif; terdapat nilai rendah yang menarik rata-rata ke bawah)"
    else "menceng ke kanan (skewness positif; terdapat nilai tinggi di atas mayoritas provinsi)"
    p_min <- d$Provinsi[which.min(x)]; p_max <- d$Provinsi[which.max(x)]
    interp_box(
      paste0("Pada tahun ", input$thn, " (", label_cak(input$cak), ", n = ", nrow(d), "), indikator ", lab[[v]],
             " memiliki rata-rata ", fmt(mn, 2), "% dan median ", fmt(md, 2), "% (SD = ", fmt(sdv, 2),
             "%; CV = ", fmt(cv, 2), "%). "),
      paste0("Nilai terendah tercatat di ", p_min, " (", fmt(min(x), 2), "%) dan tertinggi di ", p_max,
             " (", fmt(max(x), 2), "%), dengan sebaran distribusi ", arah_sk, "."))
  })
  
  output$desk_gab_u <- renderDT(dt_ringkas(desk_utama))
  output$desk_gab_p <- renderDT(dt_ringkas(desk_papua))
  output$desk_th    <- renderDT(dt_ringkas(desk_tahun))
  output$desk_gab_interp <- renderUI({
    y_u <- desk_utama[desk_utama$Variabel == lab[["Y_Hunian_Layak"]], ]
    y_p <- desk_papua[desk_papua$Variabel == lab[["Y_Hunian_Layak"]], ]
    cv_max <- desk_utama[which.max(desk_utama$CV_persen), ]
    interp_box(
      paste0("Selama ", th_awal, "–", th_akhir, ", rata-rata gabungan akses hunian layak (Y) pada 32 provinsi adalah ",
             fmt(y_u$Mean, 2), "% (median ", fmt(y_u$Median, 2), "%; SD = ", fmt(y_u$SD, 2), "%), jauh lebih tinggi dibandingkan wilayah Papua dengan rata-rata ",
             fmt(y_p$Mean, 2), "% (median ", fmt(y_p$Median, 2), "%). "),
      paste0("Di antara 32 provinsi, ketimpangan relatif tertinggi terjadi pada ", cv_max$Variabel,
             " dengan koefisien variasi (CV) mencapai ", fmt(cv_max$CV_persen, 2), "%."))
  })
  
  output$kes <- renderDT(dt_ringkas(kesenjangan))
  output$kes_interp <- renderUI({
    k1 <- kesenjangan[1, ]; k2 <- kesenjangan[nrow(kesenjangan), ]
    arah <- if (k2$Rentang < k1$Rentang) "menyempit" else "melebar"
    interp_box(
      paste0("Pada 32 provinsi konsisten, rentang kesenjangan hunian layak antara provinsi tertinggi dan terendah ",
             arah, " dari ", fmt(k1$Rentang, 2), " poin pada ", k1$Tahun, " menjadi ", fmt(k2$Rentang, 2),
             " poin pada ", k2$Tahun, ". "),
      paste0("Koefisien variasi (CV) berubah dari ", fmt(k1$CV_persen, 2), "% menjadi ", fmt(k2$CV_persen, 2),
             "%, sementara rasio capaian tertinggi terhadap terendah berada di angka ", fmt(k2$Rasio_Max_Min, 2), " kali pada ", k2$Tahun, "."))
  })
  
  output$rank_tbl   <- renderDT(datatable(rank_utama, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE)))
  output$rank_avg <- renderPlotly({
    g <- ggplot(rank_utama, aes(reorder(Provinsi, Y_rata2), Y_rata2, fill = Wilayah,
                                text = paste0(Provinsi, "<br>Rata-rata 2021 — 2025: ", fmt(Y_rata2, 2), "%"))) +
      geom_col() + coord_flip() + scale_fill_manual(values = pal_wilayah) +
      labs(x = NULL, y = "Hunian layak, rata-rata 2021 — 2025 (%)", fill = "Wilayah") + tema_gg
    gp(g, tooltip = "text")
  })
  output$rank_avg_interp <- renderUI({
    top3 <- head(rank_utama, 3); bot3 <- tail(rank_utama, 3)
    naik_max <- rank_utama[which.max(rank_utama$Perubahan), ]
    interp_box(
      paste0("Berdasarkan rata-rata periode ", th_awal, "–", th_akhir, " pada 32 provinsi, tiga besar ditempati oleh ",
             paste0(top3$Provinsi, " (", fmt(top3$Y_rata2, 2), "%)", collapse = ", "), ". "),
      paste0("Sebaliknya, tiga provinsi dengan rata-rata terendah adalah ",
             paste0(bot3$Provinsi, " (", fmt(bot3$Y_rata2, 2), "%)", collapse = ", "), ". "),
      paste0("Lonjakan tertinggi selama 5 tahun dicatat oleh ", naik_max$Provinsi, " sebesar +", fmt(naik_max$Perubahan, 2), " poin."))
  })
  
  output$rank_ui <- renderUI({
    n <- nrow(pilih_data(input$thn, input$cak))
    plotlyOutput("rank", height = paste0(max(420, 21 * n), "px"))
  })
  output$rank <- renderPlotly({
    v <- input$v
    d <- pilih_data(input$thn, input$cak) |> arrange(.data[[v]]) |>
      mutate(Provinsi = factor(Provinsi, levels = Provinsi),
             tepi = ifelse(Kelompok_Data == "Papua", navy, "transparent"),
             tip = paste0(Provinsi, " (", Tahun, ")<br>", lab[[v]], ": ", fmt(.data[[v]], 2), "%"))
    garis <- if (v == "Y_Hunian_Layak") acuan_nasional else mean(d[[v]])
    g <- ggplot(d, aes(Provinsi, .data[[v]], fill = .data[[v]], text = tip)) +
      geom_col(aes(colour = tepi), linewidth = .9) + scale_colour_identity() +
      geom_hline(yintercept = garis, linetype = "dashed", colour = navy) +
      scale_fill_gradientn(colours = pelangi, guide = "none") + coord_flip() +
      labs(x = NULL, y = paste0(lab[[v]], " (garis = ", fmt(garis), ")")) + tema_gg
    gp(g, tooltip = "text")
  })
  output$rank_p_interp <- renderUI({
    v <- input$v; d <- pilih_data(input$thn, input$cak) |> arrange(desc(.data[[v]]))
    garis <- if (v == "Y_Hunian_Layak") acuan_nasional else mean(d[[v]])
    lbl_g <- if (v == "Y_Hunian_Layak") paste0("acuan nasional (", fmt(garis), "%)") else paste0("rata-rata kelompok (", fmt(garis), "%)")
    n_bwh <- sum(d[[v]] < garis)
    interp_box(
      paste0("Pada tahun ", input$thn, " (", label_cak(input$cak), "), peringkat tertinggi untuk ", lab[[v]],
             " diraih oleh ", d$Provinsi[1], " (", fmt(d[[v]][1], 2), "%), sedangkan posisi terendah ditempati oleh ",
             d$Provinsi[nrow(d)], " (", fmt(d[[v]][nrow(d)], 2), "%). "),
      paste0("Sebanyak ", n_bwh, " dari ", nrow(d), " provinsi berada di bawah garis ", lbl_g, "."))
  })
  
  output$hist <- renderPlotly({
    v <- input$v; d <- pilih_data(input$thn, input$cak); x <- d[[v]]
    h <- bin_hist(d, v, grDevices::nclass.Sturges(x))
    g <- ggplot(h) +
      geom_rect(aes(xmin = xmin, xmax = xmax, ymin = 0, ymax = n, fill = (xmin + xmax) / 2, text = teks),
                colour = "white") +
      scale_fill_gradientn(colours = pelangi, guide = "none") +
      geom_vline(xintercept = mean(x), colour = navy, linewidth = 1) +
      geom_vline(xintercept = median(x), colour = navy, linetype = "dashed") +
      labs(x = lab[[v]], y = "Frekuensi") + tema_gg
    gp(g, tooltip = "text")
  })
  output$box <- renderPlotly({
    v <- input$v
    d <- utama |> mutate(teks = tip(Provinsi, .data[[v]], Tahun))
    g <- ggplot(d, aes(factor(Tahun), .data[[v]], fill = factor(Tahun))) +
      geom_boxplot(colour = navy, alpha = .6, outlier.shape = NA) +
      geom_jitter(aes(text = teks), width = .15, height = 0, size = 1.8, colour = navy, alpha = .7) +
      scale_fill_manual(values = colorRampPalette(c(pink, kuning, teal))(length(tahun)), guide = "none") +
      labs(x = "Tahun (32 provinsi)", y = lab[[v]]) + tema_gg
    gp(g, tooltip = "text")
  })
  output$outlier <- renderUI({
    v <- input$v; d <- pilih_data(input$thn, input$cak)
    q <- quantile(d[[v]], c(.25, .75)); iqr <- diff(q)
    o <- d |> filter(.data[[v]] < q[1] - 1.5 * iqr | .data[[v]] > q[2] + 1.5 * iqr)
    p(class = "catatan", tags$b("Outlier (aturan 1,5 x IQR, tahun terpilih): "),
      if (nrow(o)) paste0(o$Provinsi, " (", fmt(o[[v]]), ")", collapse = ", ") else "tidak ada.")
  })
  output$dist_interp <- renderUI({
    v <- input$v; d <- pilih_data(input$thn, input$cak); x <- d[[v]]
    q <- unname(quantile(x, c(.25, .75)))
    interp_box(
      paste0("Pada tahun ", input$thn, ", separuh provinsi (rentang antarkuartil Q1–Q3) untuk ", lab[[v]],
             " terkonsentrasi pada kisaran ", fmt(q[1], 2), "% hingga ", fmt(q[2], 2), "% dengan median ", fmt(median(x), 2), "%. "),
      "Pada panel boxplot antartahun (32 provinsi), pergeseran posisi kotak ke atas menandakan perbaikan distribusi secara umum dari tahun ke tahun.")
  })
  
  output$hist_all <- renderPlotly({
    pap <- identical(input$ds_h, "papua"); d <- if (pap) papua else utama
    h <- do.call(rbind, lapply(vsemua, function(a)
      bin_hist(d, a, if (pap) 8 else 15) |> mutate(Variabel = unname(lab[a])))) |>
      mutate(Variabel = factor(Variabel, levels = unname(lab[vsemua])))
    g <- ggplot(h) +
      geom_rect(aes(xmin = xmin, xmax = xmax, ymin = 0, ymax = n, text = teks),
                fill = if (pap) oranye else teal, colour = "white") +
      facet_wrap(~ Variabel, scales = "free", ncol = 3) +
      labs(title = if (pap) "Distribusi indikator - Papua (n = 18)" else "Distribusi indikator - 32 provinsi, 2021 — 2025",
           x = "Persentase rumah tangga (%)", y = "Frekuensi") + tema_gg
    gp(g, tooltip = "text")
  })
  output$hist_all_interp <- renderUI({
    pap <- identical(input$ds_h, "papua")
    interp_box(
      if (!pap)
        "Pada gabungan 32 provinsi (n = 160), indikator fasilitas dasar seperti listrik penerangan (X4), air minum layak (X5), dan sanitasi layak (X6) cenderung menumpuk di sisi kanan (menceng ke kiri) karena sebagian besar provinsi sudah memiliki capaian tinggi, sedangkan luas lantai (X1) dan hunian layak (Y) menyebar lebih merata di tengah."
      else
        "Pada data gabungan wilayah Papua (n = 18), sebaran seluruh indikator bergeser ke rentang nilai yang jauh lebih rendah dan terpecah akibat perbedaan profil antara wilayah pra-pemekaran dan provinsi hasil pemekaran baru.")
  })
  
  output$box_all <- renderPlotly({
    long <- utama |> select(Provinsi, Tahun, all_of(vsemua)) |>
      pivot_longer(-c(Provinsi, Tahun), names_to = "Variabel", values_to = "Nilai") |>
      mutate(Variabel = factor(unname(lab[Variabel]), levels = unname(lab[vsemua])),
             teks = tip(Provinsi, Nilai, Tahun))
    g <- ggplot(long, aes(factor(Tahun), Nilai, fill = factor(Tahun))) +
      geom_boxplot(outlier.shape = NA, colour = navy, alpha = .6, show.legend = FALSE) +
      geom_jitter(aes(text = teks), width = .15, height = 0, size = 1, colour = navy, alpha = .6) +
      facet_wrap(~ Variabel, scales = "free_y", ncol = 3) +
      scale_fill_manual(values = colorRampPalette(c(pink, kuning, teal))(length(tahun))) +
      labs(title = "Boxplot indikator per tahun - 32 provinsi", x = NULL, y = "Persentase (%)") + tema_gg +
      theme(legend.position = "none")
    gp(g, tooltip = "text")
  })
  output$box_prov <- renderPlotly({
    d <- utama |> mutate(teks = tip(Provinsi, Y_Hunian_Layak, Tahun))
    g <- ggplot(d, aes(reorder(Provinsi, Y_Hunian_Layak, median), Y_Hunian_Layak, fill = Wilayah)) +
      geom_boxplot(outlier.shape = NA, alpha = .7) +
      geom_point(aes(text = teks), size = 1.6, colour = navy, alpha = .7) +
      coord_flip() + scale_fill_manual(values = pal_wilayah) +
      labs(title = "Hunian layak (%) per provinsi, 2021 — 2025", x = NULL, y = "Hunian layak (%)") + tema_gg
    gp(g, tooltip = "text")
  })
  output$box_all_interp <- renderUI({
    interp_box(
      "Grafik atas memperlihatkan konsistensi peningkatan median antartahun pada hampir seluruh indikator di 32 provinsi, terutama pada akses sanitasi (X6) dan hunian layak (Y). ",
      "Grafik bawah menunjukkan stabilitas posisi relatif tiap provinsi selama 2021–2025: kotak yang sempit menandakan capaian provinsi relatif stabil, sedangkan kotak yang lebar mencerminkan perubahan signifikan dalam 5 tahun.")
  })
  
  output$spag <- renderPlotly({
    r <- utama |> group_by(Tahun) |> summarise(Y = mean(Y_Hunian_Layak), .groups = "drop")
    d <- utama |> mutate(teks = tip(Provinsi, Y_Hunian_Layak, Tahun))
    g <- ggplot(d, aes(Tahun, Y_Hunian_Layak, group = Provinsi, colour = Wilayah)) +
      geom_line(alpha = .55) + geom_point(aes(text = teks), size = 1.4, alpha = .7) +
      geom_line(data = r, aes(Tahun, Y, group = 1), inherit.aes = FALSE, colour = "black", linewidth = 1.6) +
      geom_point(data = r, aes(Tahun, Y, text = tip("Rata-rata 32 provinsi", Y, Tahun)),
                 inherit.aes = FALSE, size = 3) +
      scale_colour_manual(values = pal_wilayah) + scale_x_continuous(breaks = tahun) +
      labs(x = NULL, y = "Hunian layak (%)") + tema_gg
    gp(g, tooltip = "text")
  })
  output$spag_interp <- renderUI({
    interp_box(
      paste0("Kurva seluruh 32 provinsi membentuk pola lintasan yang cenderung sejajar dan menanjak mengikuti garis hitam rata-rata (",
             fmt(m_awal), "% pada ", th_awal, " ke ", fmt(m_akhir), "% pada ", th_akhir, "). "),
      "Hal ini menunjukkan bahwa peningkatan akses hunian layak terjadi secara meluas di berbagai wilayah kepulauan, meskipun posisi awal antarprovinsi berbeda jauh.")
  })
  
  output$line_all <- renderPlotly({
    r <- utama |> group_by(Tahun) |> summarise(across(all_of(vsemua), mean), .groups = "drop") |>
      pivot_longer(-Tahun, names_to = "Variabel", values_to = "Rata2") |>
      mutate(Variabel = factor(unname(lab[Variabel]), levels = unname(lab[vsemua])),
             teks = paste0(Variabel, "<br>", tip("Rata-rata", Rata2, Tahun)))
    g <- ggplot(r, aes(Tahun, Rata2)) + geom_line(colour = navy, linewidth = 1) +
      geom_point(aes(text = teks), size = 2.5, colour = oranye) +
      facet_wrap(~ Variabel, scales = "free_y", ncol = 3) + scale_x_continuous(breaks = tahun) +
      labs(title = "Rata-rata 32 provinsi per indikator, 2021 — 2025", x = NULL, y = "Rata-rata (%)") + tema_gg
    gp(g, tooltip = "text")
  })
  output$line_all_interp <- renderUI({
    d_awal <- desk_tahun[1, ]; d_akhir <- desk_tahun[nrow(desk_tahun), ]
    delta <- sapply(vsemua, function(a) d_akhir[[paste0(a, "__mean")]] - d_awal[[paste0(a, "__mean")]])
    v_naik <- names(which.max(delta)); v_turun <- names(which.min(delta))
    interp_box(
      paste0("Selama ", th_awal, "–", th_akhir, ", kenaikan rata-rata tertinggi pada 32 provinsi terjadi pada ",
             lab[[v_naik]], " (+", fmt(max(delta), 2), " poin). "),
      if (min(delta) < 0)
        paste0("Sebaliknya, ", lab[[v_turun]], " mengalami penurunan rata-rata sebesar ", fmt(min(delta), 2), " poin.")
      else
        paste0("Seluruh indikator mengalami kenaikan rata-rata, dengan peningkatan paling landai pada ", lab[[v_turun]], " (+", fmt(min(delta), 2), " poin)."))
  })
  
  # Uji Friedman
  output$fr_tab <- renderDT(dt_ringkas(hasil_friedman))
  output$fr_interp <- renderUI({
    h <- hasil_friedman
    sig <- h$Variabel[h$p_value < 0.05]; tdk <- h$Variabel[h$p_value >= 0.05]
    wmax <- h[which.max(h$Kendall_W), ]; wmin <- h[which.min(h$Kendall_W), ]
    interp_box(
      if (length(tdk) == 0)
        paste0("Ketujuh indikator berubah secara signifikan selama ", th_awal, " — ", th_akhir,
               " (semua p < 0,05), sehingga H0 ditolak untuk seluruh indikator. ")
      else
        paste0(length(sig), " dari ", nrow(h), " indikator berubah signifikan (", paste(sig, collapse = ", "),
               "), sedangkan ", paste(tdk, collapse = ", "), " tidak berubah signifikan. "),
      paste0("Kendall's W berkisar ", fmt(min(h$Kendall_W), 2), " sampai ", fmt(max(h$Kendall_W), 2),
             ". Perubahan paling konsisten terjadi pada ", wmax$Variabel, " (W = ", fmt(wmax$Kendall_W, 2),
             ", ", kategori_w(wmax$Kendall_W), ") dan paling lemah pada ", wmin$Variabel,
             " (W = ", fmt(wmin$Kendall_W, 2), ", ", kategori_w(wmin$Kendall_W), "). ",
             "W yang besar berarti sebagian besar provinsi berubah ke arah yang sama. ",
             "Pasangan tahun yang berbeda dapat dilihat di tab Uji lanjut Wilcoxon."))
  })
  output$wil_tab <- renderDT({
    t <- posthoc_all |> filter(Variabel == input$vf) |> mutate(Variabel = unname(lab[Variabel]))
    dt_ringkas(t)
  })
  output$wil_interp <- renderUI({
    t  <- posthoc_all |> filter(Variabel == input$vf)
    nm <- lab[[input$vf]]; n_prov <- length(unique(utama$Provinsi))
    arah <- function(md) ifelse(md > 0, "naik", ifelse(md < 0, "turun", "relatif tetap"))
    ujung <- t[t$Tahun_A == as.character(th_awal) & t$Tahun_B == as.character(th_akhir), ]
    urut  <- t[as.integer(t$Tahun_B) - as.integer(t$Tahun_A) == 1, ]
    urut_sig <- urut[urut$p_Holm < 0.05, ]; urut_tdk <- urut[urut$p_Holm >= 0.05, ]
    psg <- function(d) paste0(d$Tahun_A, "–", d$Tahun_B)
    interp_box(
      paste0("Untuk ", nm, ", ", sum(t$p_Holm < 0.05), " dari ", nrow(t),
             " pasangan tahun berbeda signifikan setelah koreksi Holm. "),
      paste0("Dari ", th_awal, " ke ", th_akhir, ", ", nm, " ", arah(ujung$Median_selisih), " pada ",
             ujung$Naik, " dari ", n_prov, " provinsi (median selisih ", fmt(ujung$Median_selisih, 2),
             " poin; p Holm ", fmt_p(ujung$p_Holm), "). "),
      if (nrow(urut_tdk) == 0)
        "Perubahan antara tahun yang berurutan selalu signifikan, artinya indikator ini bergerak setiap tahun. "
      else if (nrow(urut_sig) == 0)
        "Perubahan antara tahun yang berurutan tidak ada yang signifikan; perbedaan baru terlihat dalam rentang beberapa tahun. "
      else
        paste0("Pada tahun yang berurutan, perubahan signifikan terjadi pada ", paste(psg(urut_sig), collapse = ", "),
               ", sedangkan ", paste(psg(urut_tdk), collapse = ", "), " tidak berbeda signifikan. "),
      if (any(t$p_Holm >= 0.05))
        paste0("Pasangan tahun yang tidak berbeda: ", paste(psg(t[t$p_Holm >= 0.05, ]), collapse = ", "), ".")
      else "Seluruh pasangan tahun berbeda signifikan.")
  })
  output$rank_interp <- renderUI({
    r <- rank_long |> filter(Variabel == input$vf) |> arrange(Tahun)
    interp_box(paste0("Rata-rata rank ", lab[[input$vf]], " bergerak dari ", fmt(r$Rata_rank[1], 2),
                      " pada ", r$Tahun[1], " menjadi ", fmt(r$Rata_rank[nrow(r)], 2), " pada ", r$Tahun[nrow(r)],
                      ". Rank tertinggi ada pada ", r$Tahun[which.max(r$Rata_rank)],
                      " dan terendah pada ", r$Tahun[which.min(r$Rata_rank)],
                      ". Semakin dekat ke 5, semakin banyak provinsi yang mencapai nilai tertingginya pada tahun tersebut."))
  })
  output$rank_plot <- renderPlotly({
    r <- rank_long |> filter(Variabel == input$vf)
    g <- ggplot(r, aes(Tahun, Rata_rank)) + geom_line(colour = navy, linewidth = 1.1) +
      geom_point(aes(text = paste0("Tahun ", Tahun, "<br>Rata-rata rank: ", fmt(Rata_rank, 2))), colour = oranye, size = 3.5) +
      scale_x_continuous(breaks = tahun) +
      labs(x = NULL, y = "Rata-rata rank (1-5)", title = lab[[input$vf]]) + tema_gg
    gp(g, tooltip = "text")
  })
  output$rank_tab <- renderDT(dt_ringkas(rank_wide))
  
  output$tren <- renderPlotly({
    req(input$pv); v <- input$v
    d <- semua |> filter(Provinsi %in% input$pv) |> select(Provinsi, Tahun, nilai = all_of(v)) |>
      mutate(teks = tip(Provinsi, nilai, Tahun))
    r <- utama |> group_by(Tahun) |> summarise(nilai = mean(.data[[v]]), .groups = "drop")
    g <- ggplot(d, aes(Tahun, nilai, colour = Provinsi, group = Provinsi)) +
      geom_line(data = r, aes(Tahun, nilai), inherit.aes = FALSE, colour = navy, linetype = "dashed", linewidth = 1) +
      geom_point(data = r, aes(Tahun, nilai, text = tip("Rata-rata 32 provinsi", nilai, Tahun)),
                 inherit.aes = FALSE, colour = navy, size = 1.8) +
      geom_line(linewidth = 1.1) + geom_point(aes(text = teks), size = 2.5) +
      scale_colour_manual(values = rep(pal_kat, length.out = length(input$pv))) +
      labs(x = NULL, y = lab[[v]], colour = NULL) + tema_gg
    gp(g, tooltip = "text")
  })
  output$tren_interp <- renderUI({
    req(input$pv); v <- input$v
    d <- semua |> filter(Provinsi %in% input$pv) |> group_by(Provinsi) |>
      summarise(awal = .data[[v]][which.min(Tahun)], akhir = .data[[v]][which.max(Tahun)],
                delta = akhir - awal, .groups = "drop")
    ref_akhir <- mean(utama[[v]][utama$Tahun == th_akhir])
    atas <- d$Provinsi[d$akhir >= ref_akhir]; bawah <- d$Provinsi[d$akhir < ref_akhir]
    interp_box(
      paste0("Pada indikator ", lab[[v]], ", perubahan capaian provinsi terpilih antara tahun awal dan akhir pengamatan adalah: ",
             paste0(d$Provinsi, " (", ifelse(d$delta >= 0, "+", ""), fmt(d$delta, 2), " poin)", collapse = ", "), ". "),
      if (length(atas) && length(bawah))
        paste0("Pada akhir periode, ", paste(atas, collapse = ", "), " berada di atas rata-rata 32 provinsi (",
               fmt(ref_akhir, 2), "%), sedangkan ", paste(bawah, collapse = ", "), " berada di bawahnya.")
      else if (length(atas))
        paste0("Seluruh provinsi terpilih berada di atas rata-rata 32 provinsi (", fmt(ref_akhir, 2), "%).")
      else
        paste0("Seluruh provinsi terpilih berada di bawah rata-rata 32 provinsi (", fmt(ref_akhir, 2), "%)."))
  })
  
  # Korelasi
  dc <- reactive({
    if (input$thn_c == "0") switch(input$cak_c, papua = papua, utama = utama, semua)
    else pilih_data(input$thn_c, input$cak_c)
  })
  pesan_n <- function(d) need(nrow(d) >= 3, paste0(
    "Hanya ", nrow(d), " provinsi pada pilihan ini (Papua 2021 — 2023 baru 2 provinsi). Pilih tahun 2024 atau 2025."))
  nama_met <- reactive(if (input$met == "spearman") "Spearman" else "Pearson")
  
  output$c_note <- renderUI({
    req(input$cak_c == "papua")
    p(class = "catatan", tags$b("Catatan Papua saja: "), "n = ", nrow(dc()), " provinsi/observasi. Korelasi dengan",
      " data sesedikit ini sangat tidak stabil (satu provinsi bisa mengubah hasil), jadi baca sebagai ilustrasi deskriptif.")
  })
  output$heat <- renderPlotly({
    d <- dc(); validate(pesan_n(d)); k <- korelasi(d, input$met)
    urut <- unname(vars)
    cm <- k$r[urut, urut]; nm <- unname(lab[urut])
    plot_ly(x = nm, y = nm, z = cm, type = "heatmap", zmin = -1, zmax = 1,
            colors = colorRamp(c(merah, "#FFFFFF", teal)),
            text = round(cm, 2), texttemplate = "%{text}",
            hovertemplate = "%{y}<br>vs %{x}<br>Koefisien: %{z:.2f}<extra></extra>") |>
      layout(xaxis = list(title = ""), yaxis = list(title = "", autorange = "reversed")) |>
      config(displaylogo = FALSE)
  })
  output$kor_xy <- renderDT({
    d <- dc(); validate(pesan_n(d)); k <- korelasi(d, input$met)
    xx <- unname(xvars)
    t <- data.frame(Variabel = unname(lab[xx]), koef = round(k$r[xx, "Y_Hunian_Layak"], 3),
                    p_value = signif(k$p[xx, "Y_Hunian_Layak"], 3), row.names = NULL)
    names(t)[2] <- if (input$met == "spearman") "rho_Spearman" else "r_Pearson"
    t$Signifikan_5persen <- ifelse(t$p_value < .05, "Ya", "Tidak")
    dt_ringkas(t)
  })
  
  ringkasan_korelasi_ui <- reactive({
    d <- dc(); validate(pesan_n(d)); k <- korelasi(d, input$met)
    xx <- unname(xvars)
    rv <- k$r[xx, "Y_Hunian_Layak"]; pv <- k$p[xx, "Y_Hunian_Layak"]
    imax <- which.max(abs(rv)); imin <- which.min(abs(rv))
    x_max <- lab[[xx[imax]]]; r_max <- rv[imax]; p_max <- pv[imax]
    x_min <- lab[[xx[imin]]]; r_min <- rv[imin]
    n_sig <- sum(pv < 0.05, na.rm = TRUE)
    simbol <- if (input$met == "spearman") "rho" else "r"
    per_lbl <- if (input$thn_c == "0") paste0("periode gabungan ", th_awal, "–", th_akhir) else paste0("tahun ", input$thn_c)
    interp_box(
      paste0("Menggunakan korelasi ", nama_met(), " pada ", per_lbl, " (", label_cak(input$cak_c), ", n = ", nrow(d),
             "), indikator yang paling erat hubungannya dengan hunian layak (Y) adalah ", x_max,
             " (", simbol, " = ", fmt(r_max, 2), ", kategori ", kategori_r(r_max), ", arah ",
             ifelse(r_max >= 0, "positif", "negatif"), ", p ", fmt_p(p_max), "). "),
      paste0("Sebaliknya, hubungan paling lemah terlihat pada ", x_min, " (", simbol, " = ", fmt(r_min, 2),
             "). Secara keseluruhan, ", n_sig, " dari 6 fasilitas dasar berkorelasi signifikan dengan hunian layak pada taraf 5%."))
  })
  output$kor_interp <- renderUI(ringkasan_korelasi_ui())
  output$kor_xy_interp <- renderUI(ringkasan_korelasi_ui())
  
  output$sc <- renderPlotly({
    d <- dc(); validate(pesan_n(d)); xv <- input$xv
    cc <- suppressWarnings(cor(d[[xv]], d$Y_Hunian_Layak, method = input$met))
    g <- ggplot(d, aes(.data[[xv]], Y_Hunian_Layak)) +
      geom_smooth(method = "lm", formula = y ~ x, colour = oranye, fill = kuning, alpha = .3) +
      geom_point(aes(colour = Y_Hunian_Layak,
                     text = paste0(Provinsi, " (", Tahun, ")<br>", lab[[xv]], ": ", fmt(.data[[xv]], 2),
                                   "%<br>Hunian layak: ", fmt(Y_Hunian_Layak, 2), "%")), size = 2.8) +
      scale_colour_gradientn(colours = pelangi, guide = "none") +
      labs(x = lab[[xv]], y = "Hunian layak (Y)",
           title = paste0(if (input$met == "spearman") "rho" else "r", " = ", fmt(cc, 2), "  (n = ", nrow(d), ")")) +
      tema_gg
    gp(g, tooltip = "text")
  })
  output$sc_interp <- renderUI({
    d <- dc(); validate(pesan_n(d)); xv <- input$xv
    ct <- suppressWarnings(cor.test(d[[xv]], d$Y_Hunian_Layak, method = input$met, exact = FALSE))
    cc <- unname(ct$estimate); pv <- ct$p.value
    simbol <- if (input$met == "spearman") "rho" else "r"
    interp_box(
      paste0("Hubungan antara ", lab[[xv]], " dan hunian layak (Y) menunjukkan koefisien ", nama_met(),
             " sebesar ", simbol, " = ", fmt(cc, 2), " (", kategori_r(cc), ", ",
             ifelse(cc >= 0, "searah/positif", "berlawanan arah/negatif"), "; p ", fmt_p(pv), "). "),
      if (!is.na(pv) && pv < 0.05)
        paste0("Pola sebaran titik mengonfirmasi bahwa provinsi dengan capaian ", lab[[xv]],
               " yang lebih tinggi cenderung memiliki persentase hunian layak yang lebih tinggi pula.")
      else
        paste0("Sebaran titik cenderung menyebar acak sehingga kenaikan ", lab[[xv]],
               " tidak diikuti perubahan hunian layak secara konsisten pada cakupan ini."))
  })
  
  # Klaster (dihitung sekali per kombinasi tahun & cakupan)
  km <- reactive({
    d <- pilih_data(input$thn_k, input$cak_k)
    validate(need(nrow(d) > input$k, paste0(
      "Jumlah provinsi (", nrow(d), ") harus lebih banyak dari k (", input$k, "). Kecilkan k atau pilih tahun lain.")))
    v <- unname(vars)[vapply(unname(vars), function(a) isTRUE(sd(d[[a]]) > 0), logical(1))]
    X <- scale(d[, v])
    set.seed(123); fit <- kmeans(X, input$k, nstart = 25)
    urut <- rank(-tapply(d$Y_Hunian_Layak, fit$cluster, mean), ties.method = "first")
    pc <- prcomp(X)
    d$Klaster <- factor(urut[fit$cluster]); d$PC1 <- pc$x[, 1]; d$PC2 <- pc$x[, 2]
    list(d = d, X = X, pc = pc, kmax = min(8, nrow(d) - 1))
  })
  eval_k <- reactive({
    k <- km(); X <- k$X; kmax <- k$kmax
    w <- sapply(1:kmax, function(i) { set.seed(123); kmeans(X, i, nstart = 5)$tot.withinss })
    s <- NULL
    if (requireNamespace("cluster", quietly = TRUE) && kmax >= 3) {
      dd <- dist(X)
      s <- sapply(2:kmax, function(i) {
        set.seed(123); cl <- kmeans(X, i, nstart = 5)$cluster
        mean(cluster::silhouette(cl, dd)[, "sil_width"])
      })
    }
    list(kmax = kmax, w = w, s = s)
  })
  output$k_note <- renderUI({
    req(input$cak_k == "papua")
    p(class = "catatan", tags$b("Catatan Papua saja: "), "hanya ", nrow(pilih_data(input$thn_k, "papua")),
      " provinsi, jadi hasil klaster bersifat ilustratif. Pada 2021 — 2023 hanya ada 2 provinsi.")
  })
  output$pca <- renderPlotly({
    k <- km(); ve <- round(100 * k$pc$sdev^2 / sum(k$pc$sdev^2), 1)
    g <- ggplot(k$d, aes(PC1, PC2, colour = Klaster)) +
      geom_point(aes(text = paste0(Provinsi, "<br>Klaster ", Klaster, "<br>Hunian layak: ",
                                   fmt(Y_Hunian_Layak, 2), "%")), size = 3.5, alpha = .9) +
      scale_colour_manual(values = pal_kat) +
      labs(x = paste0("PC1 (", ve[1], "%)"), y = paste0("PC2 (", ve[2], "%)")) + tema_gg
    gp(g, tooltip = "text")
  })
  output$prof <- renderDT({
    t <- km()$d |> group_by(Klaster) |>
      summarise(n = n(), across(all_of(unname(vars)), ~ round(mean(.x), 1)), .groups = "drop")
    names(t)[-(1:2)] <- names(vars)
    datatable(t, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })
  output$anggota_k <- renderTable({
    km()$d |> group_by(Klaster) |> summarise(Provinsi = paste(sort(Provinsi), collapse = ", "), .groups = "drop")
  })
  
  ringkasan_klaster_ui <- reactive({
    k <- km(); ve <- round(100 * k$pc$sdev^2 / sum(k$pc$sdev^2), 1)
    prof <- k$d |> group_by(Klaster) |>
      summarise(n = n(), Y = mean(Y_Hunian_Layak), X3 = mean(X3_Ketahanan_Bangunan_Gabungan),
                X5 = mean(X5_Air_Minum_Layak), X6 = mean(X6_Sanitasi_Layak), .groups = "drop") |>
      arrange(Klaster)
    k1 <- prof[1, ]; kn <- prof[nrow(prof), ]
    rincian <- paste0("Klaster ", prof$Klaster, " (", prof$n, " provinsi, rata-rata Y = ", fmt(prof$Y, 1), "%)", collapse = "; ")
    interp_box(
      paste0("Pada tahun ", input$thn_k, " (", label_cak(input$cak_k), "), ", nrow(k$d),
             " provinsi terbagi ke dalam ", input$k, " klaster dengan proporsi keragaman PCA sebesar ",
             fmt(ve[1] + ve[2], 1), "% pada dua komponen utama (PC1 ", fmt(ve[1], 1), "%, PC2 ", fmt(ve[2], 1), "%). "),
      paste0("Sebaran klaster: ", rincian, ". "),
      paste0("Klaster 1 merupakan kelompok dengan kondisi hunian paling mapan (rata-rata Y = ", fmt(k1$Y, 1),
             "%, ketahanan bangunan ", fmt(k1$X3, 1), "%), sedangkan Klaster ", kn$Klaster,
             " merupakan kelompok paling tertinggal (rata-rata Y = ", fmt(kn$Y, 1),
             "%, air minum layak ", fmt(kn$X5, 1), "%, sanitasi layak ", fmt(kn$X6, 1), "%)."))
  })
  output$klaster_interp <- renderUI(ringkasan_klaster_ui())
  output$prof_interp <- renderUI(ringkasan_klaster_ui())
  
  output$elbow <- renderPlotly({
    ev <- eval_k()
    g <- ggplot(data.frame(k = 1:ev$kmax, w = ev$w), aes(k, w)) + geom_line(colour = navy, linewidth = 1) +
      geom_point(aes(colour = k, text = paste0("k = ", k, "<br>Total within SS: ", fmt(w, 2))), size = 4) +
      scale_colour_gradientn(colours = pelangi, guide = "none") +
      scale_x_continuous(breaks = 1:ev$kmax) +
      labs(x = "Jumlah klaster (k)", y = "Total within-cluster SS", title = "Metode elbow") + tema_gg
    gp(g, tooltip = "text")
  })
  output$sil <- renderPlotly({
    validate(need(requireNamespace("cluster", quietly = TRUE),
                  "Pasang paket cluster untuk grafik silhouette: install.packages('cluster')"))
    ev <- eval_k(); validate(need(!is.null(ev$s), "Provinsi terlalu sedikit untuk grafik silhouette."))
    g <- ggplot(data.frame(k = 2:ev$kmax, s = ev$s), aes(k, s)) + geom_line(colour = navy, linewidth = 1) +
      geom_point(aes(colour = k, text = paste0("k = ", k, "<br>Silhouette: ", fmt(s, 3))), size = 4) +
      scale_colour_gradientn(colours = pelangi, guide = "none") +
      scale_x_continuous(breaks = 2:ev$kmax) +
      labs(x = "Jumlah klaster (k)", y = "Rata-rata silhouette", title = "Skor silhouette") + tema_gg
    gp(g, tooltip = "text")
  })
  output$k_eval_interp <- renderUI({
    ev <- eval_k()
    sil_txt <- if (!is.null(ev$s)) {
      ks <- 2:ev$kmax
      paste0("Berdasarkan skor rata-rata silhouette tertinggi (", fmt(max(ev$s), 3),
             "), pemisahan antar-klaster paling optimal tercapai pada k = ", ks[which.max(ev$s)], ". ")
    } else ""
    interp_box(
      sil_txt,
      "Pada grafik Elbow, titik siku (elbow) menunjukkan jumlah klaster saat penambahan klaster baru tidak lagi menurunkan keragaman dalam klaster (within-cluster SS) secara drastis.")
  })
  
  # Sorotan Papua
  output$p_tren <- renderPlotly({
    v <- input$vp; d <- papua |> filter(Provinsi %in% c("Papua", "Papua Barat")) |>
      mutate(teks = tip(Provinsi_Label, .data[[v]], Tahun))
    g <- ggplot(d, aes(Tahun, .data[[v]], colour = Provinsi, group = Provinsi)) +
      geom_vline(xintercept = 2023.5, linetype = "dashed", colour = "grey45") +
      geom_line(linewidth = 1.2) + geom_point(aes(text = teks), size = 3) +
      scale_colour_manual(values = c(Papua = merah, `Papua Barat` = teal)) +
      labs(x = NULL, y = lab[[v]], colour = NULL) + tema_gg
    gp(g, tooltip = "text")
  })
  output$p_tren_interp <- renderUI({
    v <- input$vp
    p23 <- papua[[v]][papua$Provinsi == "Papua" & papua$Tahun == 2023]
    p24 <- papua[[v]][papua$Provinsi == "Papua" & papua$Tahun == 2024]
    pb21 <- papua[[v]][papua$Provinsi == "Papua Barat" & papua$Tahun == 2021]
    pb25 <- papua[[v]][papua$Provinsi == "Papua Barat" & papua$Tahun == 2025]
    interp_box(
      paste0("Pada indikator ", lab[[v]], ", angka Provinsi Papua melompat dari ", fmt(p23, 2), "% (2023) menjadi ",
             fmt(p24, 2), "% (2024) tepat setelah garis batas pemekaran. "),
      paste0("Lonjakan tersebut mencerminkan perubahan cakupan wilayah administratif setelah provinsi-provinsi dengan capaian lebih rendah memekarkan diri, bukan lonjakan perbaikan fisik dalam satu tahun. ",
             "Sementara itu, Papua Barat bergerak dari ", fmt(pb21, 2), "% (2021) menjadi ", fmt(pb25, 2), "% (2025)."))
  })
  
  output$p_tren_all <- renderPlotly({
    v <- input$vp; d <- papua
    d$Provinsi_Label <- factor(d$Provinsi_Label, levels = unique(d$Provinsi_Label[order(d$Tahun)]))
    g <- ggplot(d, aes(Tahun, .data[[v]], colour = Provinsi_Label, group = Provinsi_Label)) +
      geom_vline(xintercept = 2023.5, linetype = "dashed", colour = "grey45") +
      annotate("text", x = 2023.55, y = max(d[[v]]), label = "Pemekaran", hjust = 0, size = 3.2) +
      geom_line(linewidth = 1.2) + geom_point(aes(text = tip(Provinsi_Label, .data[[v]], Tahun)), size = 3) +
      scale_colour_manual(values = rep(pal_kat, length.out = nlevels(d$Provinsi_Label))) +
      scale_x_continuous(breaks = tahun) +
      labs(x = NULL, y = lab[[v]], colour = NULL) + tema_gg
    gp(g, tooltip = "text")
  })
  output$p_tren_all_interp <- renderUI({
    v <- input$vp; d25 <- papua |> filter(Tahun == th_akhir) |> arrange(.data[[v]])
    interp_box(
      paste0("Setelah pemekaran wilayah (2024–", th_akhir, "), ketimpangan internal di tanah Papua pada indikator ",
             lab[[v]], " terlihat jelas: ", d25$Provinsi[1], " mencatat capaian terendah sebesar ",
             fmt(d25[[v]][1], 2), "%, sedangkan ", d25$Provinsi[nrow(d25)], " mencapai ", fmt(d25[[v]][nrow(d25)], 2), "% pada ", th_akhir, "."))
  })
  
  output$p_bar <- renderPlotly({
    v <- input$vp; th <- as.integer(input$thn_p)
    d <- papua |> filter(Tahun == th); ref <- mean(utama[[v]][utama$Tahun == th])
    g <- ggplot(d, aes(reorder(Provinsi, .data[[v]]), .data[[v]], fill = .data[[v]],
                       text = paste0(tip(Provinsi, .data[[v]], Tahun), "<br>Rata-rata 32 provinsi: ", fmt(ref, 2), "%"))) +
      geom_col() +
      geom_hline(yintercept = ref, linetype = "dashed", colour = navy) +
      scale_fill_gradientn(colours = pelangi, limits = c(0, 100), guide = "none") + coord_flip() +
      labs(x = NULL, y = paste0(lab[[v]], " (garis = rata-rata 32 provinsi: ", fmt(ref), ")")) + tema_gg
    gp(g, tooltip = "text")
  })
  output$p_bar_interp <- renderUI({
    v <- input$vp; th <- as.integer(input$thn_p)
    d <- papua |> filter(Tahun == th) |> arrange(.data[[v]])
    ref <- mean(utama[[v]][utama$Tahun == th])
    n_bwh <- sum(d[[v]] < ref)
    interp_box(
      paste0("Pada tahun ", th, ", sebanyak ", n_bwh, " dari ", nrow(d), " provinsi di wilayah Papua berada di bawah rata-rata 32 provinsi (",
             fmt(ref, 2), "%) untuk indikator ", lab[[v]], ". "),
      paste0("Selisih terbesar terhadap rata-rata 32 provinsi dialami oleh ", d$Provinsi[1], " (", fmt(d[[v]][1], 2),
             "%, tertinggal ", fmt(ref - d[[v]][1], 2), " poin)."))
  })
  
  output$p_box <- renderPlotly({
    long <- papua |> select(Provinsi_Label, Tahun, Periode, all_of(vsemua)) |>
      pivot_longer(-c(Provinsi_Label, Tahun, Periode), names_to = "Variabel", values_to = "Nilai") |>
      mutate(Variabel = factor(unname(lab[Variabel]), levels = unname(lab[vsemua])),
             teks = tip(Provinsi_Label, Nilai, Tahun))
    g <- ggplot(long, aes(Periode, Nilai, fill = Periode)) +
      geom_boxplot(show.legend = FALSE, colour = navy, outlier.shape = NA, alpha = .7) +
      geom_jitter(aes(text = teks), width = .1, height = 0, size = 1.5) +
      facet_wrap(~ Variabel, scales = "free_y", ncol = 3) +
      scale_fill_manual(values = c(kuning, teal)) +
      labs(title = "Indikator wilayah Papua: pra vs pasca pemekaran", x = NULL, y = "Persentase (%)") + tema_gg +
      theme(axis.text.x = element_text(angle = 15, hjust = 1), legend.position = "none")
    gp(g, tooltip = "text")
  })
  output$p_per <- renderDT(dt_ringkas(desk_papua_periode))
  output$p_per_interp <- renderUI({
    pra <- desk_papua_periode[grep("Pra", desk_papua_periode$Periode), ]
    pas <- desk_papua_periode[grep("Pasca", desk_papua_periode$Periode), ]
    interp_box(
      paste0("Pada periode pasca-pemekaran (2024–2025, n = ", pas$n, "), sebaran nilai antarprovinsi Papua menjadi jauh lebih lebar karena terpisahnya wilayah pegunungan dan pedalaman. "),
      paste0("Rata-rata hunian layak tercatat ", fmt(pra$mean_Y_Hunian_Layak, 2), "% pada pra-pemekaran (n = ", pra$n,
             ") dan ", fmt(pas$mean_Y_Hunian_Layak, 2), "% pada pasca-pemekaran; ketertinggalan paling mencolok terlihat pada akses sanitasi layak (rata-rata ",
             fmt(pas$mean_X6_Sanitasi_Layak, 2), "%) dan air minum layak (", fmt(pas$mean_X5_Air_Minum_Layak, 2), "%)."))
  })
  output$p_note <- renderUI({
    p(class = "catatan", if (as.integer(input$thn_p) < 2024)
      "Pada 2021 — 2023 data baru tersedia untuk Papua dan Papua Barat (wilayah sebelum pemekaran)."
      else "Pada 2024-2025 keenam provinsi Papua sudah tersedia dengan wilayah hasil pemekaran.")
  })
}

shinyApp(ui, server)
