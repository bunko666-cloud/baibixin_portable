# Changelog

## 0.1.0 — 2026-12-19

- 首次完成：Rust `baibixin` 0.1.0 的純 SQL / PL/pgSQL 可攜版，15 支公開函式同名、同簽章、同預設值、同屬性（全部 `IMMUTABLE PARALLEL SAFE`；14 支 `STRICT`，`baibixin_mask_jsonb` 非 `STRICT`）。
- HMAC-SHA256 使用核心 `sha256(bytea)`，不依賴 pgcrypto。
- 提供 plain SQL、檔案系統擴充、pg_tle 三種安裝方式。
