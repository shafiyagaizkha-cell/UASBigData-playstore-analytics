# UASBigData-playstore-analytics
UAS Big Data 2026: Analisis Popularitas, Harga, dan Faktor-Faktor yang Berkaitan dengan Jumlah Unduhan Aplikasi pada Google Play Store Menggunakan Google BigQuery dan Looker Studio.

# bigdata-playstore-analytics
UAS Big Data 2026: Analisis Popularitas, Harga, dan Faktor-Faktor yang Berkaitan dengan Jumlah Unduhan Aplikasi pada Google Play Store Menggunakan Google BigQuery dan Looker Studio.

# Analisis Popularitas, Harga, dan Faktor-Faktor yang Berkaitan dengan Jumlah Unduhan Aplikasi pada Google Play Store

* **Penulis:** Gaizkha Shafiya Yunindra (09021282429082)
* **Program Studi / Kelas:** Teknik Informatika / L2 (Regular B)
* **Dosen Pengampu:** Mukhlis Febriady, M.Kom.
* **Dataset:** Google Play Store Apps (`gauthamp10/google-playstore-apps` di Kaggle — 2.312.944 baris, 24 atribut, snapshot Juni 2021)
* **Tautan Dashboard Looker Studio:** [Dashboard Analisis Google Play Store (BigQuery)](https://datastudio.google.com/reporting/a5a8941e-659e-4bf8-b6e4-5e68055d29d1)

---

## Ringkasan Proyek
Proyek ini mengolah seluruh dataset publik **Google Play Store Apps** (2.312.944 baris) menggunakan pola **ELT** bertingkat di **Google Colab** dan **Google BigQuery** (`playstore_raw`, `playstore_clean`, dan `playstore_analytics` dengan partisi `RANGE_BUCKET` pada `release_year` 2008–2023 serta *clustering* `Category, Content_Rating`), dilengkapi analisis deskriptif (`A1`–`A8`), korelasi peringkat Spearman, klasifikasi BigQuery ML (`model_install_class` dengan `LOGISTIC_REG`), dan dashboard interaktif **Looker Studio**.

### Temuan Utama
1. **Ketimpangan unduhan ekstrem:** Sebanyak 54,21% aplikasi (1.253.806 aplikasi) berada pada kelas unduhan `< 1.000`, sedangkan 1% aplikasi teratas menghimpun `642.073.247.120` unduhan (86,70% dari `740.608.631.191` unduhan). Kategori `Tools` mencatat total unduhan tertinggi (`119.849.500.546` dari 143.988 aplikasi), meski median per kategorinya (`1.228`) lebih kecil dibanding segmen khusus seperti `Video Players & Editors` (median `7.453`).
2. **Peran harga dan model monetisasi:** Aplikasi `Gratis` (98,06%) memiliki median unduhan lebih tinggi (`634`) dibanding kelompok berbayar (`126–326`), sedangkan model yang menyertakan *in-app purchases* seperti `Gratis + Iklan + IAP` (median `17.443`, rata-rata rating `3,398`) dan `Berbayar + IAP` (rata-rata rating `3,674`, median `4.664`) mencatat performa lebih tinggi dibanding `Gratis Murni` (median `264`, rating `1,797`).
3. **Keterkaitan faktor numerik dan prediksi:** `Rating_Count` ($\rho = 0,8297$) dan `Rating` ($\rho = 0,6496$) berkorelasi peringkat paling kuat dengan `Maximum_Installs` dibanding `app_age_years` ($\rho = 0,3548$) dan `Size_MB` ($\rho = 0,0641`), sementara model BigQuery ML `model_install_class` ($\ge 10.000$ unduhan) mencapai ROC AUC `0,8497`, Recall `0,7677`, Accuracy `0,7588`, Precision `0,4722`, dan F1-Score `0,5847`.

---

## Struktur Repository
| Tahap | Topik | Lokasi Berkas di Repository |
| :--- | :--- | :--- |
| **Tahap 1** | Evaluasi Kasus dan Definisi Masalah | `dokumen/tahap1_EvaluasiMasalah.md` |
| **Tahap 2** | Identifikasi Data | `dokumen/tahap2_IdentifikasiData.md` |
| **Tahap 3** | Akuisisi dan Penyaringan Data | `UAS_Big_Data_tahap_3.ipynb` |
| **Tahap 4** | Ekstraksi dan Penyimpanan Data | `UAS_Big_Data_tahap_4.ipynb` |
| **Tahap 5** | Validasi dan Pembersihan Data | `UAS_Big_Data_tahap_5.ipynb` |
| **Tahap 6** | Agregasi dan Representasi Data (`playstore_analytics`) | `sql/tahap_6_agregasi_representasi.sql` |
| **Tahap 7** | Analisis Data (`A1`–`A8`) & BigQuery ML (`model_install_class`) | `sql/tahap_7_analisis_data.sql` & `sql/tahap_7_bigquery_ml.sql` |
| **Tahap 8** | Visualisasi Dashboard Looker Studio | `dokumen/tahap8_Visualisasi.md` |
| **Tahap 9** | Pemanfaatan Hasil, Insight, Rekomendasi & Etika | `dokumen/tahap9_PemanfaatanHasil.md` |

---

## Ringkasan Langkah Reproduksi
1. Unduh berkas `Google-Playstore.csv` dari dataset Kaggle `gauthamp10/google-playstore-apps` dan simpan secara *read-only* di Google Drive (`data/raw/Google-Playstore.csv`).
2. Jalankan *notebook* Tahap 3–5 di Google Colab untuk verifikasi metadata/SHA-256, pemuatan `playstore_raw` (24 kolom `STRING`), dan pembentukan `playstore_clean` (20 kolom, `CLUSTER BY Category, Free`).
3. Eksekusi `sql/tahap_6_agregasi_representasi.sql` di BigQuery untuk membuat tabel `playstore_analytics` (29 kolom, partisi `RANGE_BUCKET` pada `release_year` 2008–2023, `CLUSTER BY Category, Content_Rating`).
4. Eksekusi `sql/tahap_7_analisis_data.sql` (`A1`–`A8`) dan `sql/tahap_7_bigquery_ml.sql` (`model_install_class` & `ML.EVALUATE`).
5. Hubungkan `playstore_analytics` ke Looker Studio dan gunakan filter `Category`, `monetization_model`, serta `release_year` untuk mengeksplorasi visual `V1`–`V7`.

---

## Catatan Etika & Lisensi
* Dataset digunakan untuk keperluan akademik sesuai lisensi **ODbL** dan **DbCL v1.0** dengan mencantumkan atribusi kepada penyedia dataset (Gautham Prakash).
* Atribut kontak dan kebijakan pengembang (`Developer_Id`, `Developer_Website`, `Developer_Email`, `Privacy_Policy`) tidak disertakan pada lapisan *clean* dan *analytics*, serta tidak ada kredensial atau data sensitif yang disimpan di repository.
