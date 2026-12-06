-- TAHAP 6: AGREGASI DAN REPRESENTASI DATA (playstore_analytics)
-- 1. Pembentukan Tabel Analitik (Partisi, Clustering, Fitur Turunan, & Benchmark Kategori)
CREATE OR REPLACE TABLE `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`
PARTITION BY RANGE_BUCKET(release_year, GENERATE_ARRAY(2008, 2023, 1))
CLUSTER BY Category, Content_Rating
AS
WITH category_benchmark AS (
  SELECT
    Category,
    COUNT(*) AS category_app_count,
    APPROX_QUANTILES(Maximum_Installs, 2)[OFFSET(1)] AS category_median_installs
  FROM `bigdata-playstore-uas.bigdata_playstore.playstore_clean`
  GROUP BY Category
)
SELECT
  c.App_Id,
  c.App_Name,
  c.Category,
  c.Rating,
  c.Rating_Count,
  c.Installs,
  c.Minimum_Installs,
  c.Maximum_Installs,
  c.Free,
  c.Price,
  c.Currency,
  c.Size_MB,
  c.Minimum_Android,
  c.Released,
  DATE_TRUNC(c.Released, MONTH) AS release_month,
  EXTRACT(YEAR FROM c.Released) AS release_year,
  c.Last_Updated,
  c.Content_Rating,
  c.Ad_Supported,
  c.In_App_Purchases,
  c.Editors_Choice,
  c.Scraped_Time,
  CASE
    WHEN c.Maximum_Installs IS NULL THEN NULL
    WHEN c.Maximum_Installs < 1000 THEN 'Di bawah 1.000'
    WHEN c.Maximum_Installs < 100000 THEN '1.000 - 99.999'
    WHEN c.Maximum_Installs < 1000000 THEN '100.000 - 999.999'
    ELSE '1.000.000+'
  END AS install_tier,
  CASE
    WHEN c.Free IS TRUE OR COALESCE(c.Price, 0) = 0 THEN 'Gratis'
    WHEN c.Price < 2.0 THEN 'Berbayar (< $2)'
    WHEN c.Price < 10.0 THEN 'Berbayar ($2 - < $10)'
    ELSE 'Berbayar ($10+)'
  END AS price_tier,
  CASE
    WHEN c.Free IS TRUE AND COALESCE(c.Ad_Supported, FALSE) IS TRUE AND COALESCE(c.In_App_Purchases, FALSE) IS TRUE THEN 'Gratis + Iklan + IAP'
    WHEN c.Free IS TRUE AND COALESCE(c.Ad_Supported, FALSE) IS TRUE THEN 'Gratis + Iklan'
    WHEN c.Free IS TRUE AND COALESCE(c.In_App_Purchases, FALSE) IS TRUE THEN 'Gratis + IAP'
    WHEN c.Free IS TRUE THEN 'Gratis Murni'
    WHEN COALESCE(c.In_App_Purchases, FALSE) IS TRUE THEN 'Berbayar + IAP'
    ELSE 'Berbayar Murni'
  END AS monetization_model,
  CASE
    WHEN c.Size_MB IS NULL THEN 'Tidak diketahui / Bervariasi'
    WHEN c.Size_MB < 10 THEN '< 10 MB'
    WHEN c.Size_MB <= 50 THEN '10 - 50 MB'
    ELSE '> 50 MB'
  END AS size_tier,
  CASE
    WHEN c.Released IS NULL THEN NULL
    ELSE ROUND(DATE_DIFF(DATE '2021-06-16', c.Released, DAY) / 365.25, 2)
  END AS app_age_years,
  b.category_app_count,
  b.category_median_installs
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_clean` AS c
LEFT JOIN category_benchmark AS b
  ON c.Category = b.Category;

-- 2. Verifikasi Jumlah Baris dan Kelengkapan Fitur Waktu Rilis
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(release_month IS NULL) AS null_release_month_rows,
  COUNTIF(release_month IS NOT NULL) AS non_null_release_month_rows
FROM `bigdata-playstore-uas.bigdata_playstore.playstore_analytics`;
