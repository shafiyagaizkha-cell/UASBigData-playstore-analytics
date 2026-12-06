# Bab 1. Evaluasi Kasus dan Definisi Masalah (Tahap 1)

## 1.1 Latar Belakang
Google Play Store merupakan salah satu ekosistem distribusi aplikasi seluler terbesar dengan persaingan tinggi, sehingga jumlah unduhan menjadi indikator utama visibilitas dan popularitas aplikasi. Riset app store analysis menunjukkan bahwa metadata publik seperti harga, ulasan dan rating, serta unduhan membantu memahami dinamika pasar aplikasi (Harman et al., 2012; Martin et al., 2017), termasuk keterkaitan harga, rating, dan popularitas pada toko aplikasi (Finkelstein et al., 2017).

Pengembang perlu menentukan kategori, model harga (gratis atau berbayar), monetisasi (iklan dan in-app purchases), ukuran berkas, serta kompatibilitas versi Android tanpa mengandalkan intuisi semata. Dugaan awal penelitian ini adalah distribusi unduhan sangat timpang: mayoritas aplikasi memiliki unduhan rendah, sementara sebagian kecil menguasai porsi unduhan dominan. Pola populasi seperti ini memerlukan analisis menyeluruh atas seluruh dataset, bukan sampel kecil.

Penelitian ini menggunakan dataset publik Google Play Store Apps di Kaggle (2.312.944 baris, 24 atribut, snapshot Juni 2021) dengan Google BigQuery sebagai penyimpanan dan mesin kueri serta Looker Studio sebagai media visualisasi, mengikuti siklus analitik big data (Erl et al., 2016). Rumusan masalahnya adalah bagaimana struktur popularitas aplikasi per kategori serta karakteristik apa saja (harga, rating, ukuran, model monetisasi, dan usia aplikasi) yang berkaitan dengan jumlah unduhan.

## 1.2 Pertanyaan Analisis dan Indikator

| No | Pertanyaan Analisis | KPI / Metrik | Jenis Analisis |
| :--- | :--- | :--- | :--- |
| Q1 | Bagaimana sebaran jumlah aplikasi dan unduhan per kategori serta ketimpangan distribusi unduhan antaraplikasi? | Jumlah aplikasi per Category; median dan total Maximum Installs per kategori; persentase aplikasi dengan unduhan di bawah 1.000; kontribusi 1% aplikasi teratas terhadap total unduhan. | Deskriptif |
| Q2 | Apakah harga dan model monetisasi (gratis atau berbayar, iklan, pembelian dalam aplikasi) berkaitan dengan perbedaan jumlah unduhan dan rating? | Median unduhan dan rata-rata Rating per kelompok Price; selisih median unduhan aplikasi gratis dan berbayar; median unduhan menurut Ad Supported dan In App Purchases | Diagnostik |
| Q3 | Faktor apa saja (rating, jumlah rating, ukuran, versi Android minimum, content rating, dan usia aplikasi) yang paling berkaitan dengan tinggi-rendahnya unduhan? | Median unduhan per kelompok faktor; koefisien korelasi Spearman antara faktor numerik dan unduhan; akurasi dan F1 model klasifikasi kelas unduhan | Diagnostik, dengan pendukung prediktif |

## 1.3 Tujuan dan Manfaat

**Tujuan:**
1. Memetakan sebaran jumlah aplikasi dan unduhan per kategori di Google Play Store.
2. Mengidentifikasi kaitan harga dan model monetisasi dengan jumlah unduhan serta rating.
3. Menentukan karakteristik aplikasi yang paling berkaitan dengan tingkat unduhan.
4. Membangun dashboard interaktif untuk mengeksplorasi hasil analisis.
5. Menerapkan siklus analitik big data secara terstruktur menggunakan BigQuery dan Looker Studio.

**Manfaat:**
1. Bagi pengembang aplikasi: Acuan memilih kategori, skema harga, dan model monetisasi.
2. Bagi pemilik produk dan analis pasar: Gambaran persaingan dan konsentrasi unduhan antar-kategori.
3. Bagi penulis: Praktik pengelolaan dataset besar dengan kualitas beragam pada infrastruktur cloud.

## 1.4 Justifikasi Pendekatan Big Data

| Pertimbangan | Penjelasan |
| :--- | :--- |
| Ukuran data dan laju pertumbuhan | Dataset berisi 2.312.944 baris dan 24 kolom dengan ukuran berkas 676,46 MB. Jumlah aplikasi di Play Store juga terus berubah setiap bulan (AppBrain, 2026), sehingga pendekatan yang dipilih harus dapat diulang dan diskalakan saat data diperbarui. |
| Keterbatasan alat konvensional | Tantangan big data tidak hanya ukuran, tetapi juga varietas dan kualitas data (Gandomi & Haider, 2015)—seperti ukuran "14M" atau "Varies with device", unduhan "10,000+", dan tanggal teks. Pembersihan dan agregasi berulang di satu mesin lokal memakan waktu/memori dan menyulitkan reproduksi. |
| Manfaat platform yang dipilih | BigQuery mengeksekusi SQL di sisi server, mendukung partisi dan clustering untuk menekan volume data yang dipindai serta menghemat pemakaian kuota, dan terhubung ke Looker Studio untuk visualisasi dan berbagi laporan (Google Cloud, n.d.-a). |
| Biaya dan kelayakan (free tier, kuota) | BigQuery Sandbox menyediakan penyimpanan gratis 10 GiB dan pemrosesan kueri 1 TiB/bulan (Google Cloud, n.d.-d), mencukupi untuk dataset di bawah 1 GB. Konektor native BigQuery di Looker Studio memerlukan penagihan Google Cloud (Google Cloud, n.d.-b), sehingga kueri/tabel diarahkan ke ringkasan yang efisien. |
