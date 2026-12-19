# 白鼻心可攜版（baibixin_portable）

<p align="center">
  <img src="assets/baibixin-logo.png" alt="白鼻心 baibixin_portable Logo" width="220" />
</p>

<p align="center">
  <img src="assets/baibixin-hero.png" alt="白鼻心 baibixin_portable — Pure SQL/PL/pgSQL 台灣個資原位脫敏擴充（PG 14–19）" width="760" />
</p>

**台灣野生動物 × PostgreSQL 擴充家族第 8 號成員（可攜版）**

**純 SQL / PL/pgSQL 實作的白鼻心（`baibixin`）0.1.0 可攜版 — 支援 PostgreSQL 14–19、零 `pgcrypto` 依賴、提供 plain SQL / `CREATE EXTENSION` / `pg_tle` 三種安裝方式**

> 若您在自建 PostgreSQL 19 伺服器上追求極致原生執行速度，請搭配 Rust / `pgrx` 原生版：**[baibixin](https://github.com/bunko666-cloud/baibixin)**。兩者提供 100% 相同函式名稱、簽章、預設值、屬性與語意。

## 核心特色

- **純函式貼近資料執行**：全部 15 支公開函式皆為 `IMMUTABLE PARALLEL SAFE`（14 支 `STRICT`、`baibixin_mask_jsonb` 非 `STRICT`），直接在 PostgreSQL 內完成脫敏、去識別化與 JSONB 批次遮罩，不必把大量個資搬出資料庫處理。
- **零外部依賴（免 `pgcrypto`）**：RFC 2104 HMAC-SHA256 直接以 PostgreSQL 核心內建 `pg_catalog.sha256(bytea)`（PG 11+）實作，在 RDS / Aurora / Cloud SQL / 一般托管資料庫皆可開箱即用。
- **三種安裝模式（單一來源 `src/core.sql` 產生）**：
  1. **Plain SQL**（`sql/baibixin_portable_plain.sql`）：免 superuser、免檔案系統存取權限，一般建 schema 權限即可安裝。
  2. **Filesystem Extension**（`make install` + `CREATE EXTENSION baibixin_portable`）：標準擴充目錄安裝。
  3. **Trusted Language Extension (`pg_tle`)**（`sql/baibixin_portable_pgtle.sql`）：雲端託管環境（如 AWS RDS / Aurora `pg_tle`）一鍵註冊。
- **與 Rust `baibixin` 0.1.0 100% 三方對照零差異**：在 PostgreSQL 19.0 針對全部 15 支函式執行 **2,551 案例 × 3 種安裝模式（plain / fs / `pg_tle`）= 7,653 次比對，2,551 / 2,551 × 3 全數通過、0 差異**（含 `float8send` 位元級比對與 SQLSTATE 錯誤碼比對）。

## 公開函式清單（15 支，與 Rust `baibixin` 0.1.0 完全對齊）

| 層級 | 函式 | 說明 |
|---|---|---|
| 第一層（10 支） | `baibixin_mask_tw_id(text)` | 身分證／新舊式居留證格式遮罩 |
| | `baibixin_mask_tw_name(text)` | 中文姓名（含 42 個台灣複姓）與英文姓名遮罩 |
| | `baibixin_mask_tw_phone(text)` | 手機／市話（含 `+886`、分機、全形數字） |
| | `baibixin_mask_tw_address(text, text DEFAULT 'district')` | 縣市／鄉鎮市區／路街段三層地址遮罩 |
| | `baibixin_mask_email(text)` | Email 帳號遮罩 |
| | `baibixin_mask_card(text)` | 卡片號碼保留分隔符遮罩 |
| | `baibixin_mask_bank_account(text)` | 銀行帳號（保留銀行代碼與後 4 碼） |
| | `baibixin_mask_tw_plate(text)` | 台灣新舊式車牌遮罩 |
| | `baibixin_mask_tw_carrier(text)` | 電子發票手機條碼遮罩 |
| | `baibixin_mask_tw_tax_id(text)` | 8 碼統一編號遮罩 |
| 第二層（4 支） | `baibixin_pseudonym(text, text, text DEFAULT 'PSEUDO_')` | 確定性 HMAC-SHA256 假名（支援跨表 `JOIN`） |
| | `baibixin_generalize_date(date, text DEFAULT 'month')` | 日期泛化（`month` / `quarter` / `year` / `decade`） |
| | `baibixin_generalize_num(float8, float8)` | 左閉右開區間數值分桶 `[lo,hi)` |
| | `baibixin_noise_num(float8, float8, text, text)` | 確定性三角分布加噪（範圍 `[-scale, +scale]`） |
| 第三層（1 支） | `baibixin_mask_jsonb(jsonb, jsonb, text DEFAULT NULL)` | 規則驅動 JSONB 遞迴批次脫敏 |

## 安裝方式

### 1. Plain SQL（免 superuser）

```bash
psql -d mydb -f sql/baibixin_portable_plain.sql
# 解除安裝
psql -d mydb -f sql/uninstall_plain.sql
```

### 2. Filesystem Extension

```bash
sudo make install
psql -d mydb -c "CREATE SCHEMA baibixin_portable; CREATE EXTENSION baibixin_portable SCHEMA baibixin_portable;"
# 解除安裝
psql -d mydb -f sql/uninstall_extension.sql
```

### 3. `pg_tle`（Trusted Language Extensions）

```bash
psql -d mydb -c "CREATE EXTENSION IF NOT EXISTS pg_tle;"
psql -d mydb -f sql/baibixin_portable_pgtle.sql
psql -d mydb -c "CREATE SCHEMA baibixin_portable; CREATE EXTENSION baibixin_portable SCHEMA baibixin_portable;"
```

## 使用範例（合成測試資料）

```sql
SET search_path = baibixin_portable, public;

SELECT
  baibixin_mask_tw_name('歐陽修')              AS masked_name,
  baibixin_mask_tw_phone('0912-345-678')       AS masked_phone,
  baibixin_pseudonym('SYNTH-0001', 'demo-key') AS pseudo_id;

SELECT baibixin_mask_jsonb(
  '{"name":"范姜志明","phone":"0912-345-678","salary":65432,"cust_code":"SYNTH-0001"}'::jsonb,
  '{"name":"tw_name","phone":"tw_phone","salary":"generalize_num:10000","cust_code":"pseudonym"}'::jsonb,
  'demo-key'
);
```

## CI 驗證矩陣（PostgreSQL 14–19）

GitHub Actions 自動針對 **PostgreSQL 14、15、16、17、18、19** 各別實測 **plain SQL、filesystem `CREATE EXTENSION`、`pg_tle`** 三種安裝模式（共 18 種組合），逐一驗證全部 15 支函式功能、catalog 屬性、零 `pgcrypto` 依賴與完整解除安裝。

## 授權與貢獻者

- License: [PostgreSQL License](LICENSE)
- Contributors: See [CONTRIBUTORS.md](CONTRIBUTORS.md)
