-- TAHAP 7: ANALISIS DATA & PEMODELAN BIGQUERY ML (A1 - A8 & model_install_class)

-- A1. Sebaran Jumlah Aplikasi, Total Unduhan, dan Median Unduhan per Kategori (Top 10)
SELECT
  Category,
  COUNT(*) AS total_apps,
  SUM(Maximum_Installs) AS total_max_installs,
  APPROX_QUANTILES(Maximum_Installs, 2)[OFFSET(1)] AS median_max_installs,
  ROUND(AVG(Rating), 3) AS avg_rating
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
GROUP BY Category
ORDER BY total_max_installs DESC
LIMIT 10;

-- A2. Ketimpangan Distribusi Unduhan: Proporsi < 1.000 dan Kontribusi 1% Teratas
WITH ranked_apps AS (
  SELECT
    App_Id,
    Maximum_Installs,
    install_tier,
    PERCENT_RANK() OVER (ORDER BY Maximum_Installs DESC) AS pct_rank_desc,
    SUM(Maximum_Installs) OVER () AS grand_total_installs
  FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
  WHERE Maximum_Installs IS NOT NULL
)
SELECT
  COUNT(*) AS total_valid_apps,
  COUNTIF(install_tier = 'Di bawah 1.000') AS apps_under_1000,
  ROUND(COUNTIF(install_tier = 'Di bawah 1.000') * 100.0 / COUNT(*), 2) AS pct_under_1000,
  SUM(CASE WHEN pct_rank_desc <= 0.01 THEN Maximum_Installs ELSE 0 END) AS top_1pct_installs,
  ANY_VALUE(grand_total_installs) AS total_installs_all_apps,
  ROUND(
    SUM(CASE WHEN pct_rank_desc <= 0.01 THEN Maximum_Installs ELSE 0 END) * 100.0
    / NULLIF(ANY_VALUE(grand_total_installs), 0),
    2
  ) AS pct_share_top_1pct
FROM ranked_apps;

-- A3. Distribusi Kelas Tingkat Unduhan (install_tier)
SELECT
  COALESCE(install_tier, 'Tidak diketahui') AS install_tier,
  COUNT(*) AS total_apps,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_apps,
  SUM(Maximum_Installs) AS total_max_installs
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
GROUP BY install_tier
ORDER BY total_apps DESC;

-- A4. Ringkasan Statistik Karakteristik Numerik Aplikasi (Rating, Size_MB, dan app_age_years)
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(Rating IS NOT NULL) AS non_null_rating,
  ROUND(AVG(Rating), 3) AS avg_rating,
  ROUND(APPROX_QUANTILES(Rating, 2)[OFFSET(1)], 2) AS median_rating,
  ROUND(AVG(Size_MB), 2) AS avg_size_mb,
  ROUND(APPROX_QUANTILES(Size_MB, 2)[OFFSET(1)], 2) AS median_size_mb,
  COUNTIF(Size_MB IS NULL) AS null_size_mb,
  ROUND(AVG(app_age_years), 2) AS avg_age_years,
  ROUND(APPROX_QUANTILES(app_age_years, 2)[OFFSET(1)], 2) AS median_age_years,
  COUNTIF(app_age_years IS NULL) AS null_age_years
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`;

-- A5. Perbandingan Unduhan dan Rating Menurut Kelompok Harga (price_tier)
SELECT
  price_tier,
  COUNT(*) AS total_apps,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_apps,
  APPROX_QUANTILES(Maximum_Installs, 2)[OFFSET(1)] AS median_max_installs,
  ROUND(AVG(Maximum_Installs), 0) AS avg_max_installs,
  ROUND(AVG(Rating), 3) AS avg_rating,
  ROUND(AVG(Price), 2) AS avg_price_usd
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
GROUP BY price_tier
ORDER BY
  CASE price_tier
    WHEN 'Gratis' THEN 1
    WHEN 'Berbayar (< $2)' THEN 2
    WHEN 'Berbayar ($2 - < $10)' THEN 3
    ELSE 4
  END;

-- A6. Perbandingan Unduhan dan Rating Menurut Model Monetisasi (monetization_model)
SELECT
  monetization_model,
  COUNT(*) AS total_apps,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_apps,
  APPROX_QUANTILES(Maximum_Installs, 2)[OFFSET(1)] AS median_max_installs,
  ROUND(AVG(Rating), 3) AS avg_rating
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
GROUP BY monetization_model
ORDER BY median_max_installs DESC;

-- A7. Korelasi Peringkat Spearman Faktor Numerik terhadap Jumlah Unduhan
WITH ranked AS (
  SELECT
    Maximum_Installs,
    Rating,
    Rating_Count,
    Size_MB,
    app_age_years,
    RANK() OVER (ORDER BY Maximum_Installs) AS r_installs,
    CASE WHEN Rating IS NOT NULL THEN RANK() OVER (ORDER BY Rating) END AS r_rating,
    CASE WHEN Rating_Count IS NOT NULL THEN RANK() OVER (ORDER BY Rating_Count) END AS r_rating_count,
    CASE WHEN Size_MB IS NOT NULL THEN RANK() OVER (ORDER BY Size_MB) END AS r_size,
    CASE WHEN app_age_years IS NOT NULL THEN RANK() OVER (ORDER BY app_age_years) END AS r_age
  FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
  WHERE Maximum_Installs IS NOT NULL
)
SELECT
  ROUND(CORR(r_installs, r_rating_count), 4) AS spearman_rating_count,
  ROUND(CORR(r_installs, r_size), 4) AS spearman_size_mb,
  ROUND(CORR(r_installs, r_age), 4) AS spearman_app_age_years,
  ROUND(CORR(r_installs, r_rating), 4) AS spearman_rating
FROM ranked;

-- A8. Evaluasi Kinerja Relatif terhadap Tolok Ukur Kategori dan Konsentrasi 1% Teratas (Window Function)
WITH bench AS (
  SELECT
    App_Id,
    Category,
    Maximum_Installs,
    category_median_installs,
    CASE WHEN Maximum_Installs > category_median_installs THEN 1 ELSE 0 END AS above_cat_median,
    PERCENT_RANK() OVER (ORDER BY Maximum_Installs DESC) AS pct_rank_desc,
    SUM(Maximum_Installs) OVER () AS total_installs
  FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
  WHERE Maximum_Installs IS NOT NULL AND category_median_installs IS NOT NULL
)
SELECT
  COUNT(*) AS total_evaluated_apps,
  SUM(above_cat_median) AS apps_above_cat_median,
  ROUND(SUM(above_cat_median) * 100.0 / COUNT(*), 2) AS pct_above_cat_median,
  SUM(CASE WHEN pct_rank_desc <= 0.01 THEN Maximum_Installs ELSE 0 END) AS top_1pct_installs,
  ROUND(
    SUM(CASE WHEN pct_rank_desc <= 0.01 THEN Maximum_Installs ELSE 0 END) * 100.0
    / NULLIF(ANY_VALUE(total_installs), 0),
    2
  ) AS pct_top_1pct_share
FROM bench;

-- 7.4 Pemodelan BigQuery ML: Klasifikasi Kelas Unduhan (>= 10.000)
CREATE OR REPLACE MODEL `bigdata-playstore-uas.bigdata_playstore.model_install_class`
OPTIONS(
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['is_popular'],
  auto_class_weights = TRUE,
  max_iterations = 15
) AS
SELECT
  IF(Maximum_Installs >= 10000, 1, 0) AS is_popular,
  Category,
  Rating,
  Rating_Count,
  Size_MB,
  app_age_years,
  Free,
  Ad_Supported,
  In_App_Purchases,
  Content_Rating
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
WHERE Maximum_Installs IS NOT NULL
  AND Rating IS NOT NULL
  AND Rating_Count IS NOT NULL
  AND Size_MB IS NOT NULL
  AND app_age_years IS NOT NULL;

SELECT
  ROUND(precision, 4) AS precision,
  ROUND(recall, 4) AS recall,
  ROUND(accuracy, 4) AS accuracy,
  ROUND(f1_score, 4) AS f1_score,
  ROUND(roc_auc, 4) AS roc_auc
FROM ML.EVALUATE(MODEL `bigdata-playstore-uas.bigdata_playstore.model_install_class`);
