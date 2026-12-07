# Logistics & Transportation Data Warehouse (Medallion Architecture + BigQuery ML)

Proyek Ujian Akhir Semester (UAS) mata kuliah **Data Warehouse** yang mengimplementasikan arsitektur *end-to-end* berbasis **Google BigQuery** dengan pendekatan **Medallion Architecture (Bronze, Silver, Gold)**, tata kelola privasi data (*PII Masking*), analisis **OLAP**, peramalan deret waktu (**BigQuery ML - `ARIMA_PLUS`**), serta visualisasi interaktif menggunakan **Looker Studio** pada domain **Logistik & Transportasi**.

---

## Anggota Kelompok

| No | Nama Lengkap | NIM |
| :--- | :--- | :--- |
| 1 | Bunga Budi Ambar Wati | H1D024006 |
| 2 | Refa Hasanah | H1D024021 |
| 3 | Nayla Octavia Ramadhani | H1D024115 |
| 4 | Jovita Fashya Islami | H1D024125 |

---

## Informasi Proyek BigQuery

- **Project ID:** `uas-dwh-refa21` *(sesuaikan dengan Project ID `uas-dwh` jika dijalankan di environment berbeda)*
- **Lokasi Dataset:** `US` (Multi-region) / Saved Queries di `us-central1`
- **Dataset:**
  - `bronze` — Data mentah hasil ingesti (14 tabel)
  - `silver` — Data terstandarisasi & tervalidasi (14 tabel + 4 *PII Masking Views*)
  - `gold` — *Data Mart* agregasi bisnis, hasil *forecasting*, dan model ML (5 tabel + 1 model ML)
- **Periode Data:** 2022–2024 (`85,410` total muatan/loads, `107` pengemudi aktif)

---

## Arsitektur End-to-End

```text
+-------------------+      +-----------------------------------+      +------------------------------------+
|   BRONZE LAYER    |      |           SILVER LAYER            |      |            GOLD LAYER              |
|   (Raw Data)      | ---> | (Cleaned, Validated & PII Masked) | ---> | (Business Aggregations & OLAP)     |
|  14 Tabel Mentah  |      |  14 Tabel + 4 Masked Views        |      |  4 Tabel Mart + ROLLUP/Window Func |
+-------------------+      +-----------------------------------+      +------------------------------------+
                                                                                        |
                                                                                        v
+-------------------+      +-----------------------------------+      +------------------------------------+
|  LOOKER STUDIO    | <--- |       FORECAST PERSISTENCE        | <--- |            BIGQUERY ML             |
| (BI Dashboard)    |      |  gold.monthly_load_forecast       |      |  ARIMA_PLUS (6-Month Horizon)      |
+-------------------+      +-----------------------------------+      +------------------------------------+
```

### 1. Bronze Layer (`uas-dwh-refa21.bronze`)
Menyimpan seluruh data mentah (*raw ingestion*) tanpa transformasi skema dari 14 entitas operasional logistik:
- **Master & Referensi:** `customers`, `drivers`, `trucks`, `trailers`, `facilities`, `routes`
- **Transaksi & Operasional:** `loads`, `trips`, `delivery_events`, `fuel_purchases`, `maintenance_records`, `safety_incidents`
- **Metrik Periodik:** `driver_monthly_metrics`, `truck_utilization_metrics`

### 2. Silver Layer (`uas-dwh-refa21.silver`)
Melakukan pembersihan data, validasi integritas, serta perlindungan informasi pribadi (*Personally Identifiable Information*):
- **Standardisasi Teks (`NULLIF(TRIM(...), '')`):** Membersihkan spasi berlebih dan mengonversi *empty string* menjadi `NULL` pada ke-14 tabel menggunakan pola `SELECT * REPLACE (...)`.
- **Data Quality & Referential Integrity Checks:**
  - Pemeriksaan keunikan *Primary Key* dan deteksi `NULL` di seluruh 14 tabel (`PASS` / `CHECK`).
  - Pengecekan duplikasi *composite key* (`driver_id, month` dan `truck_id, month`) serta inspeksi skema melalui `INFORMATION_SCHEMA.COLUMNS`.
  - Validasi *Foreign Key* / *orphan records* pada relasi `loads -> customers`, `loads -> routes`, `trips -> loads`, `trips -> drivers`, `trips -> trucks`, `delivery_events -> loads`, dan `delivery_events -> trips`.
- **PII Masking Views (4 Views):**
  - `v_customers_masked` — Menyamarkan `customer_name` menjadi format `Customer_<customer_id>`.
  - `v_drivers_masked` — Menyamarkan `first_name` (`Driver_<driver_id>`), `last_name` (`MASKED`), dan `license_number` (hanya 4 digit terakhir: `****XXXX`).
  - `v_fuel_purchases_masked` — Menyamarkan `fuel_card_number` (hanya 4 digit terakhir: `****XXXX`).
  - `v_trucks_masked` — Menyamarkan nomor rangka `vin` (hanya 4 karakter terakhir: `***************XXXX`).

### 3. Gold Layer (`uas-dwh-refa21.gold`) & Analisis OLAP
Menyediakan *Data Mart* siap pakai untuk analitik bisnis dan visualisasi:
- `customer_delivery_performance` — Total *loads*, total *trips*, *completed loads*, dan *cancelled loads* per pelanggan.
- `route_performance` — Kinerja pengiriman berdasarkan rute (`origin_city/state` hingga `destination_city/state`).
- `monthly_delivery_trend` — Tren pengiriman bulanan (`DATE_TRUNC(load_date, MONTH)`), status *in-transit*, serta `completion_rate_pct` menggunakan `SAFE_DIVIDE`.
- `driver_performance` — Produktivitas dan status penyelesaian pengiriman per pengemudi.
- **Kueri OLAP & Analitik Lanjutan:**
  - `GROUP BY ROLLUP(c.customer_type, l.load_status)` untuk agregasi hierarkis *subtotal* hingga *grand total*.
  - **Window Functions:** `SUM(...) OVER (ORDER BY delivery_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` (*running total*) dan `LAG(...)` untuk analisis selisih *Month-over-Month (MoM)*.

### 4. BigQuery ML (`gold.monthly_load_forecast_model`)
Implementasi peramalan permintaan muatan (*time-series forecasting*) berbasis data `gold.monthly_delivery_trend`:
- **Algoritma:** `ARIMA_PLUS` dengan `AUTO_ARIMA = TRUE` dan `DATA_FREQUENCY = 'MONTHLY'`.
- **Evaluasi Model:** Menggunakan `ML.ARIMA_EVALUATE` untuk memeriksa parameter kandidat model terbaik (AIC, seasonalitas, dan metrik eror).
- **Prediksi & Persistensi:** Menggunakan `ML.FORECAST` dengan `horizon = 6` bulan ke depan dan `confidence_level = 0.90`, lalu hasilnya disimpan permanen ke tabel `gold.monthly_load_forecast` serta digabungkan (`UNION ALL`) dengan data aktual untuk visualisasi.

### 5. Business Intelligence (`Looker Studio`)
Dashboard interaktif **Logistics Performance Dashboard (Customer Delivery Performance Analysis | 2022–2024)** yang menampilkan:
- **KPI Scorecard:** Total Loads (`85,410`), Completed Loads (`85,410`), dan Cancelled Loads (`0`).
- **Top Customers Bar Chart:** Distribusi jumlah muatan per pelanggan (mis. *First Group*, *First Logistics*, *XYZ Wholesale*, dll.).
- **Operational Logistics Performance:** Tabel kinerja 107 pengemudi (*Driver Performance*), perbandingan rute (*Route Performance*), grafik tren historis (*Monthly Delivery Trend*), dan grafik proyeksi 6 bulan (*Monthly Load Forecast*).

---

## Struktur Direktori Repositori

```text
.
├── .gitignore
├── README.md
├── docs/                                     # Tangkapan layar arsitektur & dashboard Looker Studio
└── sql/
    ├── README.md                             # Panduan urutan eksekusi & penjelasan skrip SQL
    ├── 01_silver_layer/
    │   ├── 01_create_silver_tables.sql       # Pembersihan 14 tabel Bronze -> Silver
    │   └── 02_create_pii_masking_views.sql   # Pembuatan 4 PII Masking Views
    ├── 02_data_quality/
    │   ├── 01_pk_and_duplicate_checks.sql    # Validasi PK, NULL, dan composite key
    │   └── 02_fk_orphan_checks.sql           # Validasi Foreign Key & investigasi relasi
    ├── 03_gold_layer/
    │   ├── 01_customer_delivery_performance.sql
    │   ├── 02_route_performance.sql
    │   ├── 03_monthly_delivery_trend.sql
    │   └── 04_driver_performance.sql
    ├── 04_olap_analytics/
    │   ├── 01_olap_rollup_customer_status.sql # Agregasi ROLLUP
    │   └── 02_window_func_monthly_trend.sql   # Running Total & MoM dengan LAG()
    └── 05_bigquery_ml/
        ├── 01_train_arima_plus.sql           # Training model gold.monthly_load_forecast_model
        ├── 02_evaluate_model.sql             # Evaluasi dengan ML.ARIMA_EVALUATE
        ├── 03_forecast_to_gold.sql           # ML.FORECAST (6 bulan) -> gold.monthly_load_forecast
        └── 04_actual_vs_forecast_view.sql    # Query UNION ALL Actual vs Forecast
```

---

## Cara Menjalankan Kueri

1. **Prasyarat:**
   - Memiliki akses ke Google Cloud Project (mis. `uas-dwh-refa21` atau project Anda sendiri) dengan **BigQuery API** aktif.
   - Dataset `bronze`, `silver`, dan `gold` sudah dibuat di lokasi yang sama (`US`), dan seluruh 14 tabel sumber telah dimuat ke dataset `bronze`.
   - *(Opsional)* Jika menggunakan Project ID berbeda (mis. `uas-dwh`), lakukan *Find & Replace* dari `uas-dwh-refa21` ke Project ID Anda sebelum menjalankan skrip.

2. **Urutan Eksekusi di BigQuery SQL Workspace:**
   - **Langkah 1 — Silver Layer:** Jalankan `sql/01_silver_layer/01_create_silver_tables.sql` (disarankan dijalankan berurutan agar mudah melacak jika ada galat skema), lalu `02_create_pii_masking_views.sql`.
   - **Langkah 2 — Data Quality Audit:** Jalankan skrip pada `sql/02_data_quality/` untuk memastikan seluruh tabel berstatus `PASS` dan mengecek integritas relasi antartabel.
   - **Langkah 3 — Gold Layer & OLAP:** Jalankan keempat skrip di `sql/03_gold_layer/`, dilanjutkan dengan kueri analisis di `sql/04_olap_analytics/`.
   - **Langkah 4 — BigQuery ML:** Jalankan skrip di `sql/05_bigquery_ml/` secara berurutan (`01` hingga `04`) untuk melatih model `ARIMA_PLUS`, mengevaluasi hasil, dan menyimpan prediksi 6 bulan ke tabel `gold.monthly_load_forecast`.

---

## Tautan Dashboard Looker Studio

- **Dashboard Interaktif:** `[Masukkan Tautan Dashboard Looker Studio di Sini]`
- **Sumber Data Terhubung:**
  - `uas-dwh-refa21.gold.customer_delivery_performance`
  - `uas-dwh-refa21.gold.driver_performance`
  - `uas-dwh-refa21.gold.route_performance`
  - `uas-dwh-refa21.gold.monthly_delivery_trend`
  - `uas-dwh-refa21.gold.monthly_load_forecast`
