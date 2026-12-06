# Bab 2. Identifikasi Data (Tahap 2)

## 2.1 Sumber Data

| Aspek | Keterangan |
| :--- | :--- |
| Nama dataset | Google Play Store Apps |
| Penyedia dan tautan | Gautham Prakash di Kaggle - https://www.kaggle.com/datasets/gauthamp10/google-playstore-apps |
| Lisensi dan ketentuan penggunaan | Basis data berlisensi Open Database License (ODbL) dan isinya berlisensi Database Contents License (DbCL) v1.0 (label di Kaggle: "Database: Open Database, Contents: Database Contents"). Penggunaan untuk keperluan akademik diperbolehkan dengan mencantumkan atribusi kepada pembuat dataset (Prakash, n.d.) dan mengikuti ketentuan kedua lisensi. Data asli berasal dari katalog publik Google Play Store. |
| Rentang waktu dan cakupan | Snapshot metadata katalog publik Google Play Store hasil scraping pada Juni 2021, berisi 2.312.944 baris data. |
| Format | CSV (Comma-Separated Values) |
| Struktur | Terstruktur (tabel datar berkolom dengan sejumlah atribut teks khusus seperti ukuran, rentang unduhan, dan tanggal). |

## 2.2 Bukti Karakteristik 5V

| V | Bukti pada Dataset | Memenuhi |
| :--- | :--- | :--- |
| Volume | Jumlah baris: 2.312.944; ukuran: 676,46 MB | Ya |
| Velocity | Snapshot batch (Scrapy, Juni 2021) atas katalog Play Store yang terus berubah akibat rilis dan pembaruan aplikasi baru. | Ya |
| Variety | Terdiri atas 24 kolom mencakup teks (App Name, App Id, Category, Size, Installs, Currency, Minimum Android, Developer Id, Developer Website, Developer Email, Released, Last Updated, Content Rating, Privacy Policy), numerik (Rating, Rating Count, Minimum Installs, Maximum Installs, Price), boolean (Free, Ad Supported, In App Purchases, Editors Choice), dan waktu (Scraped Time). | Ya |
| Veracity | Potensi missing values, format tidak seragam ("14M", "Varies with device", "10,000+", tanggal teks), kemungkinan duplikasi entri, serta bias usia aplikasi akibat snapshot Juni 2021. | Ya |
| Value | Membantu pengembang, pemilik produk, dan analis pasar dalam memilih kategori, skema harga/monetisasi, serta memahami faktor yang berkaitan dengan jumlah unduhan | Ya |

## 2.3 Data Dictionary Awal

| Nama Kolom | Tipe Data | Deskripsi | Contoh Nilai |
| :--- | :--- | :--- | :--- |
| App Name | String | Nama aplikasi di Play Store | Gakondo |
| App Id | String | Package name unik aplikasi | com.ishakwe.gakondo |
| Category | String | Kategori utama aplikasi pada Google Play Store | Adventure |
| Rating | Float | Rata-rata skor rating pengguna (skala 0-5) | 4.4 |
| Rating Count | Integer | Jumlah total rating yang diberikan pengguna | 1250 |
| Installs | String | Rentang jumlah unduhan dalam format teks | 10,000+ |
| Minimum Installs | Integer | Batas bawah jumlah unduhan numerik | 10000 |
| Maximum Installs | Integer | Perkiraan jumlah unduhan maksimum/aktual | 18432 |
| Free | Boolean | Penanda aplikasi gratis (True) /berbayar (False) | True |
| Price | Float | Harga Aplikasi | 0.0 |
| Currency | String | Kode mata uang untuk harga aplikasi | USD |
| Size | String | Ukuran berkas beserta satuan / keterangan | 10M |
| Minimum Android | String | Versi minimum OS Android yang didukung | 7.1 and up |
| Developer Id | String | Nama atau pengenal pengembang aplikasi | [disamarkan] |
| Developer Website | String | Tautan situs web resmi pengembang (jika tersedia) | https://[disamarkan] |
| Developer Email | String | Alamat surel kontak pengembang (jika tersedia) | [disamarkan] @gmail.com |
| Released | String | Tanggal rilis awal aplikasi dalam format teks | Feb 26, 2020 |
| Last Updated | String | Tanggal pembaruan terakhir dalam format teks | Feb 26, 2020 |
| Content Rating | String | Klasifikasi batas usia pengguna untuk aplikasi | Everyone |
| Privacy Policy | String | Tautan kebijakan privasi aplikasi | https:// [disamarkan] |
| Ad Supported | Boolean | Penanda apakah aplikasi menampilkan iklan | False |
| In App Purchases | Boolean | Penanda apakah aplikasi memiliki pembelian dalam aplikasi | False |
| Editors Choice | Boolean | Penanda apakah aplikasi masuk pilihan editor | False |
| Scraped Time | Timestamp / String | Waktu pengambilan data dari sumber | 2021-06-15 20:19:35 |

## 2.4 Aspek Legal dan Etika
Penggunaan dataset mengikuti lisensi ODbL (basis data) dan DbCL v1.0 (isi) dengan mencantumkan atribusi kepada Gautham Prakash (Prakash, n.d.) serta tetap menghormati ketentuan layanan katalog publik Google Play Store tanpa klaim kepemilikan data. Dataset tidak memuat identitas konsumen akhir, namun memiliki atribut terkait pengembang (Developer Id, Developer Website, Developer Email, Privacy Policy) yang pada pengembang perorangan dapat menyentuh ranah data kontak/pribadi dan tidak dibutuhkan untuk menjawab Q1–Q3.

Oleh karena itu, lapisan raw dipertahankan utuh tanpa diubah dengan akses terbatas pada penulis, sementara atribut kontak pengembang tidak disertakan (dibuang) pada lapisan clean dan analytics, serta tidak ditampilkan di laporan maupun dashboard. Selain itu, karena data merupakan snapshot Juni 2021, hasil analisis diposisikan sebagai gambaran kondisi pada periode tersebut dengan memperhitungkan bias usia aplikasi dan ketidakhadiran aplikasi yang sudah dihapus sebelum Juni 2021 atau setelahnya.
