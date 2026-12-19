-- baibixin_portable 0.1.0 plain psql installer (no extension directory access needed; no superuser needed if you may CREATE in the database)
-- Usage: psql -X -d YOURDB -f sql/baibixin_portable_plain.sql
-- Creates schema "baibixin_portable" and creates the functions there directly (not registered as an extension).
-- To use another schema name, replace the identifier baibixin_portable below (schema name only) before running.
\set ON_ERROR_STOP on
BEGIN;
CREATE SCHEMA IF NOT EXISTS baibixin_portable;
SET LOCAL search_path = baibixin_portable, pg_catalog;

-- baibixin_portable 0.1.0: pure SQL/PL/pgSQL portable edition of baibixin 0.1.0
-- Same function names, signatures, defaults, volatility, strictness, and semantics as the Rust/pgrx baibixin extension.
-- Runs on stock PostgreSQL 14-19 (LANGUAGE sql / plpgsql only), installable via plain SQL, CREATE EXTENSION, or pg_tle.
-- HMAC-SHA256 uses the core built-in pg_catalog.sha256(bytea) (PostgreSQL 11+): no pgcrypto dependency.

-- =========================================================================
-- Internal helpers
-- =========================================================================

-- Unicode White_Space trim, identical to Rust str::trim().
CREATE FUNCTION baibixin_portable._baibixin_trim(s text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT pg_catalog.btrim(s, E' \t\n\x0B\f\r' || chr(133) || chr(160) || chr(5760) ||
    chr(8192) || chr(8193) || chr(8194) || chr(8195) || chr(8196) || chr(8197) || chr(8198) ||
    chr(8199) || chr(8200) || chr(8201) || chr(8202) || chr(8232) || chr(8233) || chr(8239) ||
    chr(8287) || chr(12288))
$f$;

-- Rust str::to_uppercase(): PostgreSQL upper() agrees except for characters whose
-- uppercase mapping expands to several characters; those are mapped explicitly.
CREATE FUNCTION baibixin_portable._baibixin_upper(s text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  r text := '';
  ch text;
  i integer;
  n integer := pg_catalog.length(s);
BEGIN
  FOR i IN 1..n LOOP
    ch := pg_catalog.substr(s, i, 1);
    r := r || CASE ch
        WHEN 'ß' THEN 'SS'
        WHEN 'ŉ' THEN 'ʼN'
        WHEN 'ǰ' THEN 'J̌'
        WHEN 'ΐ' THEN 'Ϊ́'
        WHEN 'ΰ' THEN 'Ϋ́'
        WHEN 'և' THEN 'ԵՒ'
        WHEN 'ẖ' THEN 'H̱'
        WHEN 'ẗ' THEN 'T̈'
        WHEN 'ẘ' THEN 'W̊'
        WHEN 'ẙ' THEN 'Y̊'
        WHEN 'ẚ' THEN 'Aʾ'
        WHEN 'ὐ' THEN 'Υ̓'
        WHEN 'ὒ' THEN 'Υ̓̀'
        WHEN 'ὔ' THEN 'Υ̓́'
        WHEN 'ὖ' THEN 'Υ̓͂'
        WHEN 'ᾀ' THEN 'ἈΙ'
        WHEN 'ᾁ' THEN 'ἉΙ'
        WHEN 'ᾂ' THEN 'ἊΙ'
        WHEN 'ᾃ' THEN 'ἋΙ'
        WHEN 'ᾄ' THEN 'ἌΙ'
        WHEN 'ᾅ' THEN 'ἍΙ'
        WHEN 'ᾆ' THEN 'ἎΙ'
        WHEN 'ᾇ' THEN 'ἏΙ'
        WHEN 'ᾈ' THEN 'ἈΙ'
        WHEN 'ᾉ' THEN 'ἉΙ'
        WHEN 'ᾊ' THEN 'ἊΙ'
        WHEN 'ᾋ' THEN 'ἋΙ'
        WHEN 'ᾌ' THEN 'ἌΙ'
        WHEN 'ᾍ' THEN 'ἍΙ'
        WHEN 'ᾎ' THEN 'ἎΙ'
        WHEN 'ᾏ' THEN 'ἏΙ'
        WHEN 'ᾐ' THEN 'ἨΙ'
        WHEN 'ᾑ' THEN 'ἩΙ'
        WHEN 'ᾒ' THEN 'ἪΙ'
        WHEN 'ᾓ' THEN 'ἫΙ'
        WHEN 'ᾔ' THEN 'ἬΙ'
        WHEN 'ᾕ' THEN 'ἭΙ'
        WHEN 'ᾖ' THEN 'ἮΙ'
        WHEN 'ᾗ' THEN 'ἯΙ'
        WHEN 'ᾘ' THEN 'ἨΙ'
        WHEN 'ᾙ' THEN 'ἩΙ'
        WHEN 'ᾚ' THEN 'ἪΙ'
        WHEN 'ᾛ' THEN 'ἫΙ'
        WHEN 'ᾜ' THEN 'ἬΙ'
        WHEN 'ᾝ' THEN 'ἭΙ'
        WHEN 'ᾞ' THEN 'ἮΙ'
        WHEN 'ᾟ' THEN 'ἯΙ'
        WHEN 'ᾠ' THEN 'ὨΙ'
        WHEN 'ᾡ' THEN 'ὩΙ'
        WHEN 'ᾢ' THEN 'ὪΙ'
        WHEN 'ᾣ' THEN 'ὫΙ'
        WHEN 'ᾤ' THEN 'ὬΙ'
        WHEN 'ᾥ' THEN 'ὭΙ'
        WHEN 'ᾦ' THEN 'ὮΙ'
        WHEN 'ᾧ' THEN 'ὯΙ'
        WHEN 'ᾨ' THEN 'ὨΙ'
        WHEN 'ᾩ' THEN 'ὩΙ'
        WHEN 'ᾪ' THEN 'ὪΙ'
        WHEN 'ᾫ' THEN 'ὫΙ'
        WHEN 'ᾬ' THEN 'ὬΙ'
        WHEN 'ᾭ' THEN 'ὭΙ'
        WHEN 'ᾮ' THEN 'ὮΙ'
        WHEN 'ᾯ' THEN 'ὯΙ'
        WHEN 'ᾲ' THEN 'ᾺΙ'
        WHEN 'ᾳ' THEN 'ΑΙ'
        WHEN 'ᾴ' THEN 'ΆΙ'
        WHEN 'ᾶ' THEN 'Α͂'
        WHEN 'ᾷ' THEN 'Α͂Ι'
        WHEN 'ᾼ' THEN 'ΑΙ'
        WHEN 'ῂ' THEN 'ῊΙ'
        WHEN 'ῃ' THEN 'ΗΙ'
        WHEN 'ῄ' THEN 'ΉΙ'
        WHEN 'ῆ' THEN 'Η͂'
        WHEN 'ῇ' THEN 'Η͂Ι'
        WHEN 'ῌ' THEN 'ΗΙ'
        WHEN 'ῒ' THEN 'Ϊ̀'
        WHEN 'ΐ' THEN 'Ϊ́'
        WHEN 'ῖ' THEN 'Ι͂'
        WHEN 'ῗ' THEN 'Ϊ͂'
        WHEN 'ῢ' THEN 'Ϋ̀'
        WHEN 'ΰ' THEN 'Ϋ́'
        WHEN 'ῤ' THEN 'Ρ̓'
        WHEN 'ῦ' THEN 'Υ͂'
        WHEN 'ῧ' THEN 'Ϋ͂'
        WHEN 'ῲ' THEN 'ῺΙ'
        WHEN 'ῳ' THEN 'ΩΙ'
        WHEN 'ῴ' THEN 'ΏΙ'
        WHEN 'ῶ' THEN 'Ω͂'
        WHEN 'ῷ' THEN 'Ω͂Ι'
        WHEN 'ῼ' THEN 'ΩΙ'
        WHEN 'ﬀ' THEN 'FF'
        WHEN 'ﬁ' THEN 'FI'
        WHEN 'ﬂ' THEN 'FL'
        WHEN 'ﬃ' THEN 'FFI'
        WHEN 'ﬄ' THEN 'FFL'
        WHEN 'ﬅ' THEN 'ST'
        WHEN 'ﬆ' THEN 'ST'
        WHEN 'ﬓ' THEN 'ՄՆ'
        WHEN 'ﬔ' THEN 'ՄԵ'
        WHEN 'ﬕ' THEN 'ՄԻ'
        WHEN 'ﬖ' THEN 'ՎՆ'
        WHEN 'ﬗ' THEN 'ՄԽ'
        ELSE pg_catalog.upper(ch)
    END;
  END LOOP;
  RETURN r;
END;
$f$;

-- Rust str::to_lowercase(): PostgreSQL lower() agrees except U+0130.
CREATE FUNCTION baibixin_portable._baibixin_lower(s text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT pg_catalog.lower(pg_catalog.replace(s, chr(304), chr(105) || chr(775)))
$f$;

CREATE FUNCTION baibixin_portable._baibixin_chars(s text) RETURNS text[]
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT coalesce(pg_catalog.array_agg(pg_catalog.substr(s, g, 1) ORDER BY g), '{}'::text[])
  FROM pg_catalog.generate_series(1, pg_catalog.length(s)) g
$f$;

-- splitmix64-free: bytea from big-endian 64-bit value given as numeric
CREATE FUNCTION baibixin_portable._baibixin_be64(b bytea, off integer) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  v numeric := 0;
  i integer;
BEGIN
  FOR i IN 0..7 LOOP
    v := v * 256 + pg_catalog.get_byte(b, off + i);
  END LOOP;
  RETURN v;
END;
$f$;

-- RFC 2104 HMAC-SHA256 using core sha256(bytea).
CREATE FUNCTION baibixin_portable._baibixin_hmac_sha256(key_text text, msg_text text) RETURNS bytea
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  k bytea := pg_catalog.convert_to(key_text, 'UTF8');
  m bytea := pg_catalog.convert_to(msg_text, 'UTF8');
  ipad bytea := ''::bytea;
  opad bytea := ''::bytea;
  kb integer;
  i integer;
BEGIN
  IF pg_catalog.octet_length(k) > 64 THEN
    k := pg_catalog.sha256(k);
  END IF;
  IF pg_catalog.octet_length(k) < 64 THEN
    k := k || pg_catalog.decode(pg_catalog.repeat('00', 64 - pg_catalog.octet_length(k)), 'hex');
  END IF;
  FOR i IN 0..63 LOOP
    kb := pg_catalog.get_byte(k, i);
    ipad := ipad || pg_catalog.set_byte('\x00'::bytea, 0, kb # 54);
    opad := opad || pg_catalog.set_byte('\x00'::bytea, 0, kb # 92);
  END LOOP;
  RETURN pg_catalog.sha256(opad || pg_catalog.sha256(ipad || m));
END;
$f$;

-- 64-bit unsigned value -> 8-byte big-endian bytea
CREATE FUNCTION baibixin_portable._baibixin_u64_bytea(v numeric) RETURNS bytea
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  r bytea := ''::bytea;
  x numeric := v;
BEGIN
  FOR i IN 0..7 LOOP
    r := pg_catalog.set_byte('\x00'::bytea, 0, mod(x, 256)::integer) || r;
    x := pg_catalog.div(x, 256);
  END LOOP;
  RETURN r;
END;
$f$;

-- Exact decimal value of a non-negative finite float8 given its 64-bit pattern.
CREATE FUNCTION baibixin_portable._baibixin_bits_numeric(bits numeric) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  eb integer := pg_catalog.div(bits, 4503599627370496::numeric)::integer;
  mant numeric := mod(bits, 4503599627370496::numeric);
BEGIN
  IF eb = 0 THEN
    RETURN mant * 2::numeric ^ (-1074);
  END IF;
  RETURN (mant + 4503599627370496::numeric) * 2::numeric ^ (eb - 1075);
END;
$f$;

-- Compare candidate k * 10^q with boundary n * 2^e2b. Returns -1, 0, 1. Exact integer arithmetic.
CREATE FUNCTION baibixin_portable._baibixin_cmp_bound(k numeric, q integer, n numeric, e2b integer) RETURNS integer
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  lhs numeric;
  rhs numeric;
  sh integer;
BEGIN
  IF q >= 0 THEN
    sh := q - e2b;
    IF sh >= 0 THEN
      lhs := k * (5::numeric ^ q) * (2::numeric ^ sh);
      rhs := n;
    ELSE
      lhs := k * (5::numeric ^ q);
      rhs := n * (2::numeric ^ (-sh));
    END IF;
  ELSE
    sh := e2b - q;
    IF sh >= 0 THEN
      lhs := k;
      rhs := n * (2::numeric ^ sh) * (5::numeric ^ (-q));
    ELSE
      lhs := k * (2::numeric ^ (-sh));
      rhs := n * (5::numeric ^ (-q));
    END IF;
  END IF;
  IF lhs < rhs THEN RETURN -1; ELSIF lhs > rhs THEN RETURN 1; ELSE RETURN 0; END IF;
END;
$f$;

-- Signed exact difference k * 10^q - m * 2^e2 (scaled by a positive factor; only sign and magnitude comparisons used).
CREATE FUNCTION baibixin_portable._baibixin_diff(k numeric, q integer, m numeric, e2 integer) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  lhs numeric;
  rhs numeric;
  sh integer;
BEGIN
  IF q >= 0 THEN
    sh := q - e2;
    IF sh >= 0 THEN
      lhs := k * (5::numeric ^ q) * (2::numeric ^ sh);
      rhs := m;
    ELSE
      lhs := k * (5::numeric ^ q);
      rhs := m * (2::numeric ^ (-sh));
    END IF;
  ELSE
    sh := e2 - q;
    IF sh >= 0 THEN
      lhs := k;
      rhs := m * (2::numeric ^ sh) * (5::numeric ^ (-q));
    ELSE
      lhs := k * (2::numeric ^ (-sh));
      rhs := m * (5::numeric ^ (-q));
    END IF;
  END IF;
  RETURN lhs - rhs;
END;
$f$;

-- Shortest round-trip decimal of a finite non-zero float8: returns 'k|q' meaning k * 10^q (k without trailing zeros).
-- tie = 'up'   : exact ties pick the larger candidate (Rust core Display; used by baibixin_generalize_num)
-- tie = 'even' : exact ties pick the even candidate (zmij; used by serde_json numbers inside baibixin_mask_jsonb)
CREATE FUNCTION baibixin_portable._baibixin_shortest(x double precision, tie text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  ax double precision := pg_catalog.abs(x);
  bb bytea := pg_catalog.float8send(ax);
  bits numeric := 0;
  i integer;
  eb integer;
  f numeric;
  m numeric;
  e2 integer;
  nl numeric;
  nh numeric;
  e2b integer;
  even boolean;
  e10 integer;
  qq integer;
  kest numeric;
  k numeric;
  kmin numeric;
  kmax numeric;
  c integer;
  bestk numeric;
  bestd numeric;
  dd numeric;
  kk numeric;
  guard integer;
BEGIN
  FOR i IN 0..7 LOOP
    bits := bits * 256 + pg_catalog.get_byte(bb, i);
  END LOOP;
  eb := pg_catalog.div(bits, 4503599627370496::numeric)::integer;
  f := mod(bits, 4503599627370496::numeric);
  IF eb = 0 THEN
    m := f; e2 := -1074;
  ELSE
    m := f + 4503599627370496::numeric; e2 := eb - 1075;
  END IF;
  even := mod(m, 2) = 0;
  IF f = 0 AND eb > 1 THEN
    nl := 4 * m - 1;
    nh := 4 * m + 2;
    e2b := e2 - 2;
  ELSE
    nl := 2 * m - 1;
    nh := 2 * m + 1;
    e2b := e2 - 1;
  END IF;
  e10 := pg_catalog.floor(pg_catalog.log(10, ax::numeric))::integer;
  FOR qq IN REVERSE e10 + 3 .. e10 - 30 LOOP
    kest := pg_catalog.floor(ax::numeric / (10::numeric ^ qq));
    IF kest < 0 THEN kest := 0; END IF;
    -- smallest k with candidate inside lower boundary
    k := kest + 2;
    guard := 0;
    LOOP
      c := baibixin_portable._baibixin_cmp_bound(k, qq, nl, e2b);
      IF c > 0 OR (c = 0 AND even) THEN
        -- k is inside (or above lower); check k-1
        IF k = 0 THEN EXIT; END IF;
        c := baibixin_portable._baibixin_cmp_bound(k - 1, qq, nl, e2b);
        IF c > 0 OR (c = 0 AND even) THEN
          k := k - 1;
        ELSE
          EXIT;
        END IF;
      ELSE
        k := k + 1;
      END IF;
      guard := guard + 1;
      IF guard > 100 THEN RAISE EXCEPTION 'baibixin_portable: internal shortest conversion failure'; END IF;
    END LOOP;
    kmin := k;
    -- largest k inside upper boundary
    k := kmin;
    guard := 0;
    LOOP
      c := baibixin_portable._baibixin_cmp_bound(k, qq, nh, e2b);
      IF c < 0 OR (c = 0 AND even) THEN
        k := k + 1;
      ELSE
        EXIT;
      END IF;
      guard := guard + 1;
      IF guard > 100000 THEN RAISE EXCEPTION 'baibixin_portable: internal shortest conversion failure'; END IF;
    END LOOP;
    kmax := k - 1;
    IF kmin <= kmax THEN
      bestk := NULL;
      k := kmin;
      WHILE k <= kmax LOOP
        dd := pg_catalog.abs(baibixin_portable._baibixin_diff(k, qq, m, e2));
        IF bestk IS NULL OR dd < bestd OR (dd = bestd AND (
             (tie = 'up' AND k > bestk) OR (tie = 'even' AND mod(k, 2) = 0 AND mod(bestk, 2) <> 0))) THEN
          bestk := k;
          bestd := dd;
        END IF;
        k := k + 1;
      END LOOP;
      kk := bestk;
      WHILE kk <> 0 AND mod(kk, 10) = 0 LOOP
        kk := kk / 10;
        qq := qq + 1;
      END LOOP;
      RETURN kk::text || '|' || qq::text;
    END IF;
  END LOOP;
  RAISE EXCEPTION 'baibixin_portable: internal shortest conversion failure';
END;
$f$;

-- Exact numeric value of a finite float8 (via its IEEE-754 bits).
CREATE FUNCTION baibixin_portable._baibixin_f64_numeric(x double precision) RETURNS numeric
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  bb bytea := pg_catalog.float8send(x);
  bits numeric := 0;
  i integer;
  v numeric;
BEGIN
  FOR i IN 0..7 LOOP
    bits := bits * 256 + pg_catalog.get_byte(bb, i);
  END LOOP;
  v := baibixin_portable._baibixin_bits_numeric(mod(bits, 9223372036854775808::numeric));
  IF bits >= 9223372036854775808::numeric THEN v := -v; END IF;
  RETURN v;
END;
$f$;

-- float8 division a / b that, unlike the PostgreSQL float8 operator, does not raise
-- "value out of range: underflow" but returns the correctly rounded subnormal (or signed zero), as Rust does.
CREATE FUNCTION baibixin_portable._baibixin_fdiv(a double precision, b double precision) RETURNS double precision
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  ba bytea := pg_catalog.float8send(a);
  bits numeric := 0;
  i integer;
  eb integer;
  f numeric;
  ma numeric;
  ea integer;
  bb2 bytea := pg_catalog.float8send(b);
  bits2 numeric := 0;
  mb numeric;
  ebb integer;
  sh integer;
  num numeric;
  den numeric;
  qd numeric;
  rem numeric;
  neg boolean;
BEGIN
  BEGIN
    RETURN a / b;
  EXCEPTION WHEN numeric_value_out_of_range THEN
    NULL; -- underflow: compute the subnormal result exactly below
  END;
  IF b = 0 THEN
    RETURN a / b; -- re-raise division by zero
  END IF;
  neg := (a < 0) <> (b < 0);
  FOR i IN 0..7 LOOP
    bits := bits * 256 + pg_catalog.get_byte(ba, i);
    bits2 := bits2 * 256 + pg_catalog.get_byte(bb2, i);
  END LOOP;
  bits := mod(bits, 9223372036854775808::numeric);
  bits2 := mod(bits2, 9223372036854775808::numeric);
  eb := pg_catalog.div(bits, 4503599627370496::numeric)::integer;
  f := mod(bits, 4503599627370496::numeric);
  IF eb = 0 THEN ma := f; ea := -1074; ELSE ma := f + 4503599627370496::numeric; ea := eb - 1075; END IF;
  ebb := pg_catalog.div(bits2, 4503599627370496::numeric)::integer;
  f := mod(bits2, 4503599627370496::numeric);
  IF ebb = 0 THEN mb := f; sh := ea - (-1074); ELSE mb := f + 4503599627370496::numeric; sh := ea - (ebb - 1075); END IF;
  -- |a/b| / 2^-1074 = ma / mb * 2^(sh + 1074)
  sh := sh + 1074;
  IF sh >= 0 THEN
    num := ma * 2::numeric ^ sh;
    den := mb;
  ELSE
    num := ma;
    den := mb * 2::numeric ^ (-sh);
  END IF;
  qd := pg_catalog.div(num, den);
  rem := num - qd * den;
  IF rem * 2 > den OR (rem * 2 = den AND mod(qd, 2) = 1) THEN
    qd := qd + 1;
  END IF;
  IF qd = 0 THEN
    IF neg THEN RETURN '-0'::double precision; ELSE RETURN 0; END IF;
  END IF;
  RETURN (CASE WHEN neg THEN -1 ELSE 1 END)::double precision * qd::double precision * '5e-324'::double precision;
END;
$f$;

-- Render k * 10^q in plain decimal notation (no exponent), like Rust Display.
CREATE FUNCTION baibixin_portable._baibixin_plain(k text, q integer) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := k;
BEGIN
  IF q >= 0 THEN
    RETURN s || pg_catalog.repeat('0', q);
  END IF;
  IF pg_catalog.length(s) <= -q THEN
    s := pg_catalog.repeat('0', -q - pg_catalog.length(s) + 1) || s;
  END IF;
  RETURN pg_catalog.substr(s, 1, pg_catalog.length(s) + q) || '.' || pg_catalog.substr(s, pg_catalog.length(s) + q + 1);
END;
$f$;

-- Rust mask::fmt_num: Display formatting of f64 (no exponent notation; integral values < 1e15 without .0).
CREATE FUNCTION baibixin_portable._baibixin_fmt_num(x double precision) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  p text[];
BEGIN
  IF x = 0 THEN RETURN '0'; END IF;
  IF x = pg_catalog.trunc(x) AND pg_catalog.abs(x) < 1e15 THEN
    RETURN pg_catalog.trunc(x)::bigint::text;
  END IF;
  p := pg_catalog.string_to_array(baibixin_portable._baibixin_shortest(x, 'up'), '|');
  RETURN CASE WHEN x < 0 THEN '-' ELSE '' END || baibixin_portable._baibixin_plain(p[1], p[2]::integer);
END;
$f$;

-- serde_json::Number textual form of a JSON number, given PostgreSQL's jsonb text of that number.
CREATE FUNCTION baibixin_portable._baibixin_json_number(t text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  neg boolean;
  digits text;
  v double precision;
  p text[];
  k text;
  q integer;
  e10 integer;
  sig text;
  mant text;
  out text;
BEGIN
  -- integer literal without '.' or exponent: serde_json stores i64/u64 when it fits
  IF t COLLATE "C" ~ '^-?[0-9]+$' THEN
    IF (t::numeric) >= -9223372036854775808::numeric AND (t::numeric) <= 18446744073709551615::numeric THEN
      RETURN t;
    END IF;
  END IF;
  v := t::double precision;
  neg := pg_catalog.substr(t, 1, 1) = '-';
  IF v = 0 THEN
    RETURN CASE WHEN neg THEN '-0.0' ELSE '0.0' END;
  END IF;
  p := pg_catalog.string_to_array(baibixin_portable._baibixin_shortest(v, 'even'), '|');
  k := p[1];
  q := p[2]::integer;
  sig := pg_catalog.rtrim(k, '0');
  e10 := pg_catalog.length(k) - 1 + q;
  IF e10 >= 16 OR e10 <= -6 THEN
    mant := pg_catalog.substr(sig, 1, 1) || CASE WHEN pg_catalog.length(sig) > 1 THEN '.' || pg_catalog.substr(sig, 2) ELSE '' END;
    out := mant || 'e' || CASE WHEN e10 >= 0 THEN '+' ELSE '-' END || pg_catalog.abs(e10)::text;
  ELSE
    out := baibixin_portable._baibixin_plain(k, q);
    IF pg_catalog.strpos(out, '.') = 0 THEN out := out || '.0'; END IF;
  END IF;
  RETURN CASE WHEN neg THEN '-' ELSE '' END || out;
END;
$f$;
-- =========================================================================
-- Layer 1: Taiwan-native and general masking
-- =========================================================================

-- 1. baibixin_mask_tw_id(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_tw_id(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  c text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_upper(baibixin_portable._baibixin_trim(val)));
  n integer := coalesce(array_length(c, 1), 0);
  ok boolean;
  i integer;
BEGIN
  ok := n = 10 AND (ascii(c[1]) BETWEEN 65 AND 90) AND ((ascii(c[2]) BETWEEN 48 AND 57) OR (ascii(c[2]) BETWEEN 65 AND 90));
  IF ok THEN
    FOR i IN 3..10 LOOP
      IF NOT (ascii(c[i]) BETWEEN 48 AND 57) THEN ok := false; EXIT; END IF;
    END LOOP;
  END IF;
  IF ok THEN
    FOR i IN 3..8 LOOP c[i] := '*'; END LOOP;
    RETURN array_to_string(c, '');
  END IF;
  IF n = 0 THEN RETURN ''; END IF;
  IF n > 4 THEN
    FOR i IN 1..n - 2 LOOP c[i] := '*'; END LOOP;
    RETURN array_to_string(c, '');
  END IF;
  RETURN repeat('*', n);
END;
$f$;

-- 2. baibixin_mask_tw_name(val text)
CREATE FUNCTION baibixin_portable._baibixin_is_cjk(ch text) RETURNS boolean
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT ascii(ch) BETWEEN 13312 AND 19903 OR ascii(ch) BETWEEN 19968 AND 40959
      OR ascii(ch) BETWEEN 63744 AND 64255 OR ascii(ch) BETWEEN 131072 AND 201551
$f$;

CREATE FUNCTION baibixin_portable._baibixin_mask_latin_word(w text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  r text := '';
  sop boolean := true;
  ch text;
  i integer;
BEGIN
  FOR i IN 1..length(w) LOOP
    ch := substr(w, i, 1);
    IF ch IN ('-', '''', '.') THEN
      r := r || ch;
      sop := true;
    ELSIF sop THEN
      r := r || ch;
      sop := false;
    ELSE
      r := r || '*';
    END IF;
  END LOOP;
  RETURN r;
END;
$f$;

CREATE FUNCTION baibixin_portable.baibixin_mask_tw_name(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  c text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_trim(val));
  n integer := coalesce(array_length(c, 1), 0);
  i integer;
  has_cjk boolean := false;
  r text := '';
  w text := '';
  surname_len integer;
BEGIN
  IF n = 0 THEN RETURN ''; END IF;
  FOR i IN 1..n LOOP
    IF baibixin_portable._baibixin_is_cjk(c[i]) THEN has_cjk := true; EXIT; END IF;
  END LOOP;
  IF NOT has_cjk THEN
    FOR i IN 1..n LOOP
      IF c[i] ~ '^\s$' AND c[i] <> '' AND baibixin_portable._baibixin_trim(c[i]) = '' THEN
        r := r || baibixin_portable._baibixin_mask_latin_word(w) || c[i];
        w := '';
      ELSE
        w := w || c[i];
      END IF;
    END LOOP;
    RETURN r || baibixin_portable._baibixin_mask_latin_word(w);
  END IF;
  IF n = 1 THEN RETURN '○'; END IF;
  surname_len := 1;
  IF n >= 3 AND (c[1] || c[2]) = ANY (ARRAY['歐陽','司馬','諸葛','上官','端木','皇甫','令狐','司徒','慕容','夏侯','長孫','宇文',
    '獨孤','尉遲','公孫','申屠','軒轅','東方','西門','南宮','北宮','范姜','張簡','郭周',
    '陳林','第五','澹臺','濮陽','淳于','單于','太叔','聞人','赫連','万俟','萬俟','百里',
    '東郭','呼延','左丘','梁丘','拓跋','鍾離']) THEN
    surname_len := 2;
  END IF;
  IF n = 2 OR n = surname_len + 1 THEN
    c[n] := '○';
    RETURN array_to_string(c, '');
  END IF;
  FOR i IN surname_len + 1 .. n - 1 LOOP
    c[i] := '○';
  END LOOP;
  RETURN array_to_string(c, '');
END;
$f$;

-- 3. baibixin_mask_tw_phone(val text)
CREATE FUNCTION baibixin_portable._baibixin_hw(ch text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT CASE WHEN ascii(ch) BETWEEN 65296 AND 65305 THEN chr(ascii(ch) - 65296 + 48) ELSE ch END
$f$;

CREATE FUNCTION baibixin_portable._baibixin_is_ws(ch text) RETURNS boolean
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT ch <> '' AND baibixin_portable._baibixin_trim(ch) = ''
$f$;

CREATE FUNCTION baibixin_portable.baibixin_mask_tw_phone(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  orig text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_trim(val));
  len integer := coalesce(array_length(orig, 1), 0);
  c text[];
  ext_at integer;
  i integer;
  low text;
  p integer;
  digit_pos integer[] := '{}';
  d text[] := '{}';
  n integer;
  md boolean[];
  intl boolean := false;
  first_nonws text := NULL;
  m integer;
  area integer;
  sub integer;
  keep_tail integer;
  k integer;
  p2 text; p3 text; p4 text;
BEGIN
  c := ARRAY(SELECT baibixin_portable._baibixin_hw(o) FROM unnest(orig) WITH ORDINALITY u(o, ord) ORDER BY ord);
  IF len = 0 THEN c := '{}'; END IF;
  ext_at := len + 1;
  FOR i IN 1..len LOOP
    IF c[i] IN ('#', '分', '轉') THEN ext_at := i; EXIT; END IF;
  END LOOP;
  -- earliest "ext" (case-insensitive) in the half-width-normalised chars; map back if U+0130 expanded
  low := baibixin_portable._baibixin_lower(array_to_string(c, ''));
  p := strpos(low, 'ext');
  IF p > 0 THEN
    DECLARE
      lc text[] := baibixin_portable._baibixin_chars(low);
      idx integer := NULL;
      j integer;
      cnt integer := 0;
      j2 integer;
      mapped integer;
    BEGIN
      FOR j IN 1..coalesce(array_length(lc, 1), 0) - 2 LOOP
        IF lc[j] = 'e' AND lc[j+1] = 'x' AND lc[j+2] = 't' THEN idx := j - 1; EXIT; END IF;
      END LOOP;
      mapped := idx;
      FOR j2 IN 1..len LOOP
        IF cnt = idx THEN mapped := j2 - 1; EXIT; END IF;
        cnt := cnt + length(baibixin_portable._baibixin_lower(c[j2]));
        IF cnt > idx THEN mapped := j2 - 1; EXIT; END IF;
      END LOOP;
      IF mapped < ext_at - 1 THEN ext_at := mapped + 1; END IF;
    END;
  END IF;
  -- consider only chars before extension: positions 1..ext_at-1
  FOR i IN 1..ext_at - 1 LOOP
    IF (ascii(c[i]) BETWEEN 48 AND 57) THEN
      digit_pos := digit_pos || i;
      d := d || c[i];
    END IF;
  END LOOP;
  n := coalesce(array_length(d, 1), 0);
  md := array_fill(false, ARRAY[greatest(n, 1)]);
  FOR i IN 1..ext_at - 1 LOOP
    IF NOT baibixin_portable._baibixin_is_ws(c[i]) THEN first_nonws := c[i]; EXIT; END IF;
  END LOOP;
  intl := coalesce(first_nonws = '+', false) AND n >= 3 AND d[1] = '8' AND d[2] = '8' AND d[3] = '6';
  IF intl THEN
    m := n - 3;
    IF m >= 1 AND d[4] = '9' THEN
      FOR k IN 3 .. greatest(m - 3, 3) - 1 LOOP
        md[3 + k + 1] := true;
      END LOOP;
    ELSIF m > 0 THEN
      area := CASE WHEN d[4] = '2' OR d[4] = '4' THEN 1 WHEN m >= 9 THEN 1 ELSE 2 END;
      sub := greatest(m - area, 0);
      keep_tail := least(4, greatest(sub - 1, 0));
      FOR k IN area .. m - keep_tail - 1 LOOP
        md[3 + k + 1] := true;
      END LOOP;
    END IF;
  ELSIF n = 10 AND d[1] = '0' AND d[2] = '9' THEN
    FOR k IN 4..6 LOOP md[k + 1] := true; END LOOP;
  ELSIF n >= 8 AND d[1] = '0' THEN
    p2 := d[1] || d[2];
    p3 := CASE WHEN n >= 3 THEN d[1] || d[2] || d[3] ELSE '' END;
    p4 := CASE WHEN n >= 4 THEN d[1] || d[2] || d[3] || d[4] ELSE '' END;
    IF p2 IN ('02', '04') THEN area := 2;
    ELSIF p3 IN ('037', '049', '082', '089') THEN area := 3;
    ELSIF p4 = '0836' THEN area := 4;
    ELSIF n >= 10 THEN area := 2;
    ELSE area := 3;
    END IF;
    sub := n - area;
    keep_tail := least(4, greatest(sub - 1, 0));
    FOR k IN area .. n - keep_tail - 1 LOOP
      md[k + 1] := true;
    END LOOP;
  ELSIF n > 0 THEN
    keep_tail := CASE WHEN n > 4 THEN 3 ELSE 0 END;
    FOR k IN 0 .. n - keep_tail - 1 LOOP
      md[k + 1] := true;
    END LOOP;
  END IF;
  FOR k IN 1..n LOOP
    IF md[k] THEN
      c[digit_pos[k]] := '*';
    ELSE
      c[digit_pos[k]] := orig[digit_pos[k]];
    END IF;
  END LOOP;
  FOR i IN 1..ext_at - 1 LOOP
    IF NOT (ascii(c[i]) BETWEEN 48 AND 57) AND c[i] <> '*' THEN
      c[i] := orig[i];
    END IF;
  END LOOP;
  RETURN array_to_string(c[1:len], '');
END;
$f$;

-- 4. baibixin_mask_tw_address(val text, keep_level text DEFAULT 'district')
CREATE FUNCTION baibixin_portable.baibixin_mask_tw_address(val text, keep_level text DEFAULT 'district') RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  lvl text := lower(baibixin_portable._baibixin_trim(keep_level));
  c text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_trim(val));
  n integer := coalesce(array_length(c, 1), 0);
  i integer := 1;
  j integer;
  kk integer;
  ce integer;
  de integer;
  re integer;
  cut integer := NULL;
  ch text;
BEGIN
  IF lvl NOT IN ('city', 'district', 'road') THEN
    RAISE EXCEPTION 'baibixin: invalid keep_level "%": must be ''city'', ''district'' or ''road''', keep_level USING ERRCODE = '22023';
  END IF;
  IF n = 0 THEN RETURN ''; END IF;
  WHILE i <= n AND (ascii(baibixin_portable._baibixin_hw(c[i])) BETWEEN 48 AND 57) LOOP i := i + 1; END LOOP;
  IF i > 1 AND i <= n AND (c[i] = ' ' OR c[i] = chr(12288)) THEN
    WHILE i <= n AND (c[i] = ' ' OR c[i] = chr(12288)) LOOP i := i + 1; END LOOP;
  END IF;
  ce := NULL;
  FOR j IN i .. least(n, i + 3) LOOP
    IF c[j] IN ('市', '縣') THEN ce := j; EXIT; END IF;
  END LOOP;
  IF ce IS NOT NULL THEN
    IF lvl = 'city' THEN
      cut := ce;
    ELSE
      de := ce;
      FOR j IN ce + 1 .. least(n, ce + 4) LOOP
        IF c[j] IN ('區', '鄉', '鎮', '市') THEN de := j; EXIT; END IF;
        IF (ascii(c[j]) BETWEEN 48 AND 57) OR c[j] IN ('路', '街', '段') THEN EXIT; END IF;
      END LOOP;
      IF lvl = 'district' THEN
        cut := de;
      ELSE
        re := de;
        j := de + 1;
        WHILE j <= n LOOP
          ch := c[j];
          IF ch IN ('路', '街') OR (ch = '道' AND j > de + 1) THEN
            re := j;
            kk := re + 1;
            WHILE kk <= n AND kk <= re + 3 AND c[kk] <> '段' AND NOT (ascii(c[kk]) BETWEEN 48 AND 57) AND c[kk] NOT IN ('巷', '弄', '號') LOOP
              kk := kk + 1;
            END LOOP;
            IF kk <= n AND c[kk] = '段' THEN re := kk; END IF;
            EXIT;
          END IF;
          IF ch = '段' THEN re := j; EXIT; END IF;
          IF (ascii(ch) BETWEEN 48 AND 57) OR ascii(ch) BETWEEN 65296 AND 65305 OR ch IN ('巷', '弄', '號', '樓') THEN EXIT; END IF;
          j := j + 1;
        END LOOP;
        cut := re;
      END IF;
    END IF;
  END IF;
  IF cut IS NULL THEN RETURN '***'; END IF;
  IF cut >= n THEN RETURN array_to_string(c, ''); END IF;
  RETURN array_to_string(c[1:cut], '') || '***';
END;
$f$;

-- 5. baibixin_mask_email(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_email(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := baibixin_portable._baibixin_trim(val);
  n integer := length(s);
  at integer;
  local text;
  ll integer;
  keep integer;
BEGIN
  IF n = 0 THEN RETURN ''; END IF;
  at := 0;
  FOR i IN REVERSE n..1 LOOP
    IF substr(s, i, 1) = '@' THEN at := i; EXIT; END IF;
  END LOOP;
  IF at > 1 THEN
    local := substr(s, 1, at - 1);
    ll := length(local);
    keep := CASE WHEN ll >= 3 THEN 2 ELSE 1 END;
    RETURN substr(local, 1, least(keep, ll)) || '***' || substr(s, at);
  END IF;
  keep := CASE WHEN n >= 3 THEN 2 ELSE least(1, n) END;
  RETURN substr(s, 1, keep) || '***';
END;
$f$;

-- helper: mask digit ordinals. positions are counted over ASCII or full-width digits when hw=true.
CREATE FUNCTION baibixin_portable._baibixin_digit_count(s text, hw boolean) RETURNS integer
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT count(*)::integer FROM generate_series(1, length(s)) g
  WHERE (ascii((CASE WHEN hw THEN baibixin_portable._baibixin_hw(substr(s, g, 1)) ELSE substr(s, g, 1) END)) BETWEEN 48 AND 57)
$f$;

-- 6. baibixin_mask_card(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_card(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := baibixin_portable._baibixin_trim(val);
  total integer := baibixin_portable._baibixin_digit_count(s, true);
  r text := '';
  k integer := 0;
  ch text;
  d text;
  i integer;
  mask boolean;
BEGIN
  FOR i IN 1..length(s) LOOP
    ch := substr(s, i, 1);
    d := baibixin_portable._baibixin_hw(ch);
    IF (ascii(d) BETWEEN 48 AND 57) THEN
      IF total >= 13 THEN mask := k >= 4 AND k < total - 4;
      ELSIF total > 4 THEN mask := k < total - 4;
      ELSE mask := true;
      END IF;
      r := r || CASE WHEN mask THEN '*' ELSE ch END;
      k := k + 1;
    ELSE
      r := r || ch;
    END IF;
  END LOOP;
  RETURN r;
END;
$f$;

-- 7. baibixin_mask_bank_account(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_bank_account(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := baibixin_portable._baibixin_trim(val);
  prefix_digits integer := 0;
  p integer := strpos(s, '-');
  first text;
  total integer := baibixin_portable._baibixin_digit_count(s, false);
  body integer;
  r text := '';
  k integer := 0;
  ch text;
  i integer;
  j integer;
  mask boolean;
BEGIN
  IF p > 0 THEN
    first := substr(s, 1, p - 1);
    IF length(first) = 3 AND first ~ '^[0-9]{3}$' COLLATE "C" AND length(s) - length(replace(s, '-', '')) >= 2 THEN
      prefix_digits := 3;
    END IF;
  END IF;
  body := total - prefix_digits;
  FOR i IN 1..length(s) LOOP
    ch := substr(s, i, 1);
    IF (ascii(baibixin_portable._baibixin_hw(ch)) BETWEEN 48 AND 57) THEN
      IF k < prefix_digits THEN
        mask := false;
      ELSE
        j := k - prefix_digits;
        mask := CASE WHEN body > 4 THEN j < body - 4 ELSE true END;
      END IF;
      -- full-width digits are masked as '*', ASCII digits keep their glyph
      r := r || CASE WHEN mask THEN '*' ELSE ch END;
      k := k + 1;
    ELSE
      r := r || ch;
    END IF;
  END LOOP;
  RETURN r;
END;
$f$;

-- 8. baibixin_mask_tw_plate(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_tw_plate(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  c text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_upper(baibixin_portable._baibixin_trim(val)));
  n integer := coalesce(array_length(c, 1), 0);
  letters integer := 0;
  digits integer := 0;
  i integer;
  t integer := 0;
  k integer;
  li integer := 0;
  di integer := 0;
  keep_tail integer;
  out text[];
BEGIN
  FOR i IN 1..n LOOP
    IF (ascii(c[i]) BETWEEN 65 AND 90 OR ascii(c[i]) BETWEEN 97 AND 122) THEN letters := letters + 1; END IF;
    IF (ascii(c[i]) BETWEEN 48 AND 57) THEN digits := digits + 1; END IF;
  END LOOP;
  out := c;
  IF letters = 0 OR digits = 0 THEN
    FOR i IN 1..n LOOP
      IF (ascii(c[i]) BETWEEN 65 AND 90 OR ascii(c[i]) BETWEEN 97 AND 122 OR ascii(c[i]) BETWEEN 48 AND 57) THEN t := t + 1; END IF;
    END LOOP;
    k := 0;
    FOR i IN 1..n LOOP
      IF (ascii(c[i]) BETWEEN 65 AND 90 OR ascii(c[i]) BETWEEN 97 AND 122 OR ascii(c[i]) BETWEEN 48 AND 57) THEN
        IF t <= 3 OR (k >= 1 AND k < t - 1) THEN out[i] := '*'; END IF;
        k := k + 1;
      END IF;
    END LOOP;
    RETURN array_to_string(out, '');
  END IF;
  FOR i IN 1..n LOOP
    IF (ascii(c[i]) BETWEEN 65 AND 90 OR ascii(c[i]) BETWEEN 97 AND 122) THEN
      IF letters = 1 OR (li = letters - 1 AND letters >= 2) THEN out[i] := '*'; END IF;
      li := li + 1;
    ELSIF (ascii(c[i]) BETWEEN 48 AND 57) THEN
      keep_tail := CASE WHEN digits > 2 THEN 2 ELSE 1 END;
      IF di < digits - keep_tail THEN out[i] := '*'; END IF;
      di := di + 1;
    END IF;
  END LOOP;
  RETURN array_to_string(out, '');
END;
$f$;

-- 9. baibixin_mask_tw_carrier(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_tw_carrier(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  c text[] := baibixin_portable._baibixin_chars(baibixin_portable._baibixin_upper(baibixin_portable._baibixin_trim(val)));
  n integer := coalesce(array_length(c, 1), 0);
  start integer;
  i integer;
BEGIN
  IF n = 8 AND c[1] = '/' THEN
    FOR i IN 4..6 LOOP c[i] := '*'; END LOOP;
    RETURN array_to_string(c, '');
  END IF;
  IF n = 0 THEN RETURN ''; END IF;
  start := CASE WHEN c[1] = '/' THEN 1 ELSE 0 END;
  IF n - start > 4 THEN
    FOR i IN 1..n LOOP
      IF i - 1 >= start + 2 AND i - 1 < n - 2 THEN c[i] := '*'; END IF;
    END LOOP;
  ELSE
    FOR i IN 1..n LOOP
      IF i - 1 >= start THEN c[i] := '*'; END IF;
    END LOOP;
  END IF;
  RETURN array_to_string(c, '');
END;
$f$;

-- 10. baibixin_mask_tw_tax_id(val text)
CREATE FUNCTION baibixin_portable.baibixin_mask_tw_tax_id(val text) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := baibixin_portable._baibixin_trim(val);
  c text[] := baibixin_portable._baibixin_chars(s);
  n integer := coalesce(array_length(c, 1), 0);
  total integer;
  r text := '';
  k integer := 0;
  ch text;
  i integer;
BEGIN
  IF n = 8 THEN
    IF s ~ '^[0-9]{8}$' COLLATE "C" THEN
      FOR i IN 3..6 LOOP c[i] := '*'; END LOOP;
      RETURN array_to_string(c, '');
    END IF;
  END IF;
  IF n = 0 THEN RETURN ''; END IF;
  total := baibixin_portable._baibixin_digit_count(s, true);
  FOR i IN 1..n LOOP
    ch := c[i];
    IF (ascii(baibixin_portable._baibixin_hw(ch)) BETWEEN 48 AND 57) THEN
      IF total <= 4 OR k < total - 2 THEN r := r || '*'; ELSE r := r || ch; END IF;
      k := k + 1;
    ELSE
      r := r || ch;
    END IF;
  END LOOP;
  RETURN r;
END;
$f$;

-- =========================================================================
-- Layer 2: deterministic pseudonyms and generalisation
-- =========================================================================

-- 11. baibixin_pseudonym(val text, secret_key text, prefix text DEFAULT 'PSEUDO_')
CREATE FUNCTION baibixin_portable.baibixin_pseudonym(val text, secret_key text, prefix text DEFAULT 'PSEUDO_') RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
BEGIN
  IF secret_key = '' THEN
    RAISE EXCEPTION 'baibixin: secret_key must not be empty' USING ERRCODE = '22023';
  END IF;
  RETURN prefix || substr(encode(baibixin_portable._baibixin_hmac_sha256(secret_key, val), 'hex'), 1, 16);
END;
$f$;

-- 12. baibixin_generalize_date(val date, granularity text DEFAULT 'month')
CREATE FUNCTION baibixin_portable.baibixin_generalize_date(val date, granularity text DEFAULT 'month') RETURNS date
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  g text := lower(baibixin_portable._baibixin_trim(granularity));
  y integer;
  m integer;
  ny integer;
  nm integer;
BEGIN
  IF g NOT IN ('year', 'quarter', 'month', 'decade') THEN
    RAISE EXCEPTION 'baibixin: invalid granularity "%": must be ''year'', ''quarter'', ''month'' or ''decade''', granularity USING ERRCODE = '22023';
  END IF;
  IF NOT isfinite(val) THEN
    RETURN val;
  END IF;
  y := extract(year FROM val)::integer;
  m := extract(month FROM val)::integer;
  CASE g
    WHEN 'year' THEN ny := y; nm := 1;
    WHEN 'quarter' THEN ny := y; nm := ((m - 1) / 3) * 3 + 1;
    WHEN 'month' THEN ny := y; nm := m;
    WHEN 'decade' THEN ny := y - mod(mod(y, 10) + 10, 10); nm := 1;
  END CASE;
  -- PostgreSQL has no year 0 (Rust chrono year 0 == 1 BC is not representable in PG either)
  IF ny = 0 THEN
    RAISE EXCEPTION 'baibixin: generalized date 0-%-01 is out of range', pg_catalog.lpad(nm::text, 2, '0') USING ERRCODE = '22023';
  END IF;
  BEGIN
    IF ny > 0 THEN
      RETURN make_date(ny, nm, 1);
    END IF;
    RETURN (date '2000-01-01' + make_interval(years => ny - 1999, months => nm - 1))::date;
  EXCEPTION WHEN OTHERS THEN
    RAISE EXCEPTION 'baibixin: generalized date %-02-01 is out of range', ny USING ERRCODE = '22023';
  END;
END;
$f$;

-- 13. baibixin_generalize_num(val double precision, bucket_size double precision)
CREATE FUNCTION baibixin_portable.baibixin_generalize_num(val double precision, bucket_size double precision) RETURNS text
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  kf double precision;
  lo double precision;
  hi double precision;
BEGIN
  IF bucket_size = 'NaN'::double precision OR bucket_size = 'Infinity'::double precision OR bucket_size = '-Infinity'::double precision OR bucket_size <= 0 THEN
    RAISE EXCEPTION 'baibixin: bucket_size must be a finite number greater than 0' USING ERRCODE = '22023';
  END IF;
  IF val = 'NaN'::double precision OR val = 'Infinity'::double precision OR val = '-Infinity'::double precision THEN
    RAISE EXCEPTION 'baibixin: val must be a finite number' USING ERRCODE = '22023';
  END IF;
  BEGIN
    kf := floor(baibixin_portable._baibixin_fdiv(val, bucket_size));
    lo := kf * bucket_size;
    hi := (kf + 1) * bucket_size;
  EXCEPTION WHEN numeric_value_out_of_range THEN
    RAISE EXCEPTION 'baibixin: bucket bounds overflow' USING ERRCODE = '22023';
  END;
  IF lo = 'Infinity'::double precision OR lo = '-Infinity'::double precision OR lo = 'NaN'::double precision
     OR hi = 'Infinity'::double precision OR hi = '-Infinity'::double precision OR hi = 'NaN'::double precision THEN
    RAISE EXCEPTION 'baibixin: bucket bounds overflow' USING ERRCODE = '22023';
  END IF;
  RETURN '[' || baibixin_portable._baibixin_fmt_num(lo) || ',' || baibixin_portable._baibixin_fmt_num(hi) || ')';
END;
$f$;

-- 14. baibixin_noise_num(val double precision, scale double precision, secret_key text, record_id text)
CREATE FUNCTION baibixin_portable.baibixin_noise_num(val double precision, scale double precision, secret_key text, record_id text) RETURNS double precision
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  mac bytea;
  denom double precision := 9007199254740992::double precision;
  u1 double precision;
  u2 double precision;
  t double precision;
BEGIN
  IF scale = 'NaN'::double precision OR scale = 'Infinity'::double precision OR scale = '-Infinity'::double precision OR scale < 0 THEN
    RAISE EXCEPTION 'baibixin: scale must be a finite number greater than or equal to 0' USING ERRCODE = '22023';
  END IF;
  IF secret_key = '' THEN
    RAISE EXCEPTION 'baibixin: secret_key must not be empty' USING ERRCODE = '22023';
  END IF;
  IF val = 'NaN'::double precision OR val = 'Infinity'::double precision OR val = '-Infinity'::double precision THEN
    RAISE EXCEPTION 'baibixin: val must be a finite number' USING ERRCODE = '22023';
  END IF;
  mac := baibixin_portable._baibixin_hmac_sha256(secret_key, record_id);
  u1 := floor(baibixin_portable._baibixin_be64(mac, 0) / 2048)::double precision / denom;
  u2 := floor(baibixin_portable._baibixin_be64(mac, 8) / 2048)::double precision / denom;
  t := u1 + u2 - 1.0;
  RETURN val + t * scale;
END;
$f$;

-- =========================================================================
-- Layer 3: rule-as-data recursive JSONB redaction
-- =========================================================================

-- Emulates serde_json's default (non float_roundtrip) number parser on the PostgreSQL jsonb text of a number.
-- Returns false when Rust baibixin 0.1.0 fails with SQLSTATE XX000 ("number out of range") while reading the document.
CREATE FUNCTION baibixin_portable._baibixin_pow10_mul(sig numeric, e integer) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  f double precision := sig::double precision;
  ex integer := e;
BEGIN
  LOOP
    IF abs(ex) < 309 THEN
      IF ex >= 0 THEN
        BEGIN
          f := f * (10::double precision ^ ex);
        EXCEPTION WHEN numeric_value_out_of_range THEN
          RETURN false;
        END;
        IF f = 'Infinity'::double precision THEN RETURN false; END IF;
      END IF;
      RETURN true;
    ELSE
      IF f = 0.0 THEN RETURN true; END IF;
      IF ex >= 0 THEN RETURN false; END IF;
      f := f / 1e308;
      ex := ex + 308;
    END IF;
  END LOOP;
END;
$f$;

CREATE FUNCTION baibixin_portable._baibixin_serde_number_ok(t text) RETURNS boolean
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  s text := t;
  i integer := 1;
  n integer := length(s);
  sig numeric := 0;
  expo integer;
  after integer;
  exponent integer;
  estart integer;
  pe boolean;
  ev numeric;
  ch text;
BEGIN
  IF substr(s, 1, 1) = '-' THEN i := 2; END IF;
  IF substr(s, i, 1) = '0' THEN
    sig := 0; i := i + 1;
  ELSE
    sig := substr(s, i, 1)::numeric; i := i + 1;
    WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
      IF sig * 10 + substr(s, i, 1)::numeric > 18446744073709551615::numeric THEN
        expo := 0;
        WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
          i := i + 1; expo := expo + 1;
        END LOOP;
        IF i <= n AND substr(s, i, 1) = '.' THEN
          EXIT;
        END IF;
        IF i <= n AND substr(s, i, 1) IN ('e', 'E') THEN
          -- parse_exponent from long integer
          i := i + 1; pe := true;
          IF substr(s, i, 1) = '+' THEN i := i + 1;
          ELSIF substr(s, i, 1) = '-' THEN pe := false; i := i + 1; END IF;
          ev := 0;
          WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
            ev := ev * 10 + substr(s, i, 1)::numeric; i := i + 1;
          END LOOP;
          exponent := CASE WHEN pe THEN expo + ev ELSE expo - ev END;
          RETURN baibixin_portable._baibixin_pow10_mul(sig, exponent::integer);
        END IF;
        RETURN baibixin_portable._baibixin_pow10_mul(sig, expo);
      END IF;
      sig := sig * 10 + substr(s, i, 1)::numeric;
      i := i + 1;
    END LOOP;
  END IF;
  IF i <= n AND substr(s, i, 1) = '.' THEN
    i := i + 1; after := coalesce(expo, 0);
    WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
      IF sig * 10 + substr(s, i, 1)::numeric > 18446744073709551615::numeric THEN
        exponent := after;
        WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP i := i + 1; END LOOP;
        IF i <= n AND substr(s, i, 1) IN ('e', 'E') THEN
          i := i + 1; pe := true;
          IF substr(s, i, 1) = '+' THEN i := i + 1;
          ELSIF substr(s, i, 1) = '-' THEN pe := false; i := i + 1; END IF;
          ev := 0;
          WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
            ev := ev * 10 + substr(s, i, 1)::numeric; i := i + 1;
          END LOOP;
          exponent := CASE WHEN pe THEN exponent + ev ELSE exponent - ev END;
        END IF;
        RETURN baibixin_portable._baibixin_pow10_mul(sig, exponent::integer);
      END IF;
      sig := sig * 10 + substr(s, i, 1)::numeric; i := i + 1; after := after - 1;
    END LOOP;
    exponent := after;
    IF i <= n AND substr(s, i, 1) IN ('e', 'E') THEN
      i := i + 1; pe := true;
      IF substr(s, i, 1) = '+' THEN i := i + 1;
      ELSIF substr(s, i, 1) = '-' THEN pe := false; i := i + 1; END IF;
      ev := 0;
      WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
        ev := ev * 10 + substr(s, i, 1)::numeric; i := i + 1;
      END LOOP;
      exponent := CASE WHEN pe THEN exponent + ev ELSE exponent - ev END;
    END IF;
    RETURN baibixin_portable._baibixin_pow10_mul(sig, exponent::integer);
  END IF;
  IF i <= n AND substr(s, i, 1) IN ('e', 'E') THEN
    i := i + 1; pe := true;
    IF substr(s, i, 1) = '+' THEN i := i + 1;
    ELSIF substr(s, i, 1) = '-' THEN pe := false; i := i + 1; END IF;
    ev := 0;
    WHILE i <= n AND substr(s, i, 1) BETWEEN '0' AND '9' LOOP
      ev := ev * 10 + substr(s, i, 1)::numeric; i := i + 1;
    END LOOP;
    exponent := CASE WHEN pe THEN ev ELSE -ev END;
    RETURN baibixin_portable._baibixin_pow10_mul(sig, exponent::integer);
  END IF;
  RETURN true;
END;
$f$;

-- Check every number in the document (as Rust does when deserialising jsonb text).
CREATE FUNCTION baibixin_portable._baibixin_check_doc_numbers(v jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  el jsonb;
BEGIN
  CASE jsonb_typeof(v)
    WHEN 'number' THEN
      IF NOT baibixin_portable._baibixin_serde_number_ok(v::text) THEN
        RAISE EXCEPTION 'a text version of jsonb must be a valid json: number out of range' USING ERRCODE = 'XX000';
      END IF;
    WHEN 'array' THEN
      FOR el IN SELECT a.value FROM jsonb_array_elements(v) a LOOP
        PERFORM baibixin_portable._baibixin_check_doc_numbers(el);
      END LOOP;
    WHEN 'object' THEN
      FOR el IN SELECT o.value FROM jsonb_each(v) o LOOP
        PERFORM baibixin_portable._baibixin_check_doc_numbers(el);
      END LOOP;
    ELSE
      NULL;
  END CASE;
END;
$f$;

-- Text of a scalar JSON value as Rust scalar_text() sees it (serde_json number formatting).
CREATE FUNCTION baibixin_portable._baibixin_scalar_text(v jsonb) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT CASE jsonb_typeof(v)
    WHEN 'string' THEN v #>> '{}'
    WHEN 'number' THEN baibixin_portable._baibixin_json_number(v::text)
    WHEN 'boolean' THEN v::text
    ELSE NULL
  END
$f$;

CREATE FUNCTION baibixin_portable._baibixin_rule_name(rule text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT baibixin_portable._baibixin_trim(CASE WHEN strpos(rule, ':') > 0 THEN substr(rule, 1, strpos(rule, ':') - 1) ELSE rule END)
$f$;

CREATE FUNCTION baibixin_portable._baibixin_rule_arg(rule text) RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
  SELECT CASE WHEN strpos(rule, ':') > 0 THEN baibixin_portable._baibixin_trim(substr(rule, strpos(rule, ':') + 1)) ELSE NULL END
$f$;

-- Rust f64::from_str equivalent acceptance: returns NULL when Rust would fail to parse.
CREATE FUNCTION baibixin_portable._baibixin_parse_f64(t text) RETURNS double precision
LANGUAGE plpgsql IMMUTABLE STRICT PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
BEGIN
  IF t COLLATE "C" !~ '^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$' AND lower(t) !~ '^[+-]?(inf|infinity|nan)$' THEN
    RETURN NULL;
  END IF;
  BEGIN
    RETURN t::double precision;
  EXCEPTION WHEN OTHERS THEN
    RETURN 'Infinity'::double precision; -- overflow literal such as 1e400 parses in Rust to inf
  END;
END;
$f$;

CREATE FUNCTION baibixin_portable._baibixin_apply_scalar(rule text, v jsonb, secret_key text) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  name text := baibixin_portable._baibixin_rule_name(rule);
  arg text := baibixin_portable._baibixin_rule_arg(rule);
  t text := baibixin_portable._baibixin_scalar_text(v);
  b double precision;
  x double precision;
  out text;
BEGIN
  IF t IS NULL THEN RETURN v; END IF;
  CASE name
    WHEN 'tw_id' THEN out := baibixin_portable.baibixin_mask_tw_id(t);
    WHEN 'tw_name' THEN out := baibixin_portable.baibixin_mask_tw_name(t);
    WHEN 'tw_phone' THEN out := baibixin_portable.baibixin_mask_tw_phone(t);
    WHEN 'tw_address' THEN out := baibixin_portable.baibixin_mask_tw_address(t, coalesce(arg, 'district'));
    WHEN 'email' THEN out := baibixin_portable.baibixin_mask_email(t);
    WHEN 'card' THEN out := baibixin_portable.baibixin_mask_card(t);
    WHEN 'bank_account' THEN out := baibixin_portable.baibixin_mask_bank_account(t);
    WHEN 'tw_plate' THEN out := baibixin_portable.baibixin_mask_tw_plate(t);
    WHEN 'tw_carrier' THEN out := baibixin_portable.baibixin_mask_tw_carrier(t);
    WHEN 'tw_tax_id' THEN out := baibixin_portable.baibixin_mask_tw_tax_id(t);
    WHEN 'pseudonym' THEN
      IF secret_key IS NULL OR secret_key = '' THEN
        RAISE EXCEPTION 'baibixin: rule ''pseudonym'' requires a non-empty secret_key' USING ERRCODE = '22023';
      END IF;
      out := baibixin_portable.baibixin_pseudonym(t, secret_key, coalesce(arg, 'PSEUDO_'));
    WHEN 'generalize_num' THEN
      b := CASE WHEN arg IS NULL THEN NULL ELSE baibixin_portable._baibixin_parse_f64(arg) END;
      IF b IS NULL THEN
        RAISE EXCEPTION 'baibixin: rule ''generalize_num'' requires a bucket size, e.g. ''generalize_num:10000''' USING ERRCODE = '22023';
      END IF;
      x := baibixin_portable._baibixin_parse_f64(t);
      IF x IS NULL THEN RETURN v; END IF;
      out := baibixin_portable.baibixin_generalize_num(x, b);
    ELSE
      RAISE EXCEPTION 'baibixin: unknown mask rule "%"', rule USING ERRCODE = '22023';
  END CASE;
  RETURN to_jsonb(out);
END;
$f$;

CREATE FUNCTION baibixin_portable._baibixin_walk(v jsonb, rules jsonb, secret_key text, depth integer) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  res jsonb;
  kk text;
  vv jsonb;
  rv jsonb;
  el jsonb;
BEGIN
  IF depth > 100 THEN
    RAISE EXCEPTION 'baibixin: JSONB nesting deeper than 100 levels is not supported' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(v) = 'object' THEN
    res := '{}'::jsonb;
    FOR kk, vv IN SELECT e.key, e.value FROM jsonb_each(v) e LOOP
      rv := rules -> kk;
      IF rv IS NULL OR jsonb_typeof(rv) = 'null' THEN
        res := res || jsonb_build_object(kk, baibixin_portable._baibixin_walk(vv, rules, secret_key, depth + 1));
      ELSIF jsonb_typeof(rv) = 'string' THEN
        res := res || jsonb_build_object(kk, baibixin_portable._baibixin_apply_rule(rv #>> '{}', vv, secret_key, rules, depth + 1));
      ELSE
        RAISE EXCEPTION 'baibixin: rule for key "%" must be a string', kk USING ERRCODE = '22023';
      END IF;
    END LOOP;
    RETURN res;
  ELSIF jsonb_typeof(v) = 'array' THEN
    res := '[]'::jsonb;
    FOR el IN SELECT a.value FROM jsonb_array_elements(v) a LOOP
      res := res || jsonb_build_array(baibixin_portable._baibixin_walk(el, rules, secret_key, depth + 1));
    END LOOP;
    RETURN res;
  ELSIF jsonb_typeof(v) = 'number' THEN
    RETURN baibixin_portable._baibixin_json_number(v::text)::jsonb;
  ELSE
    RETURN v;
  END IF;
END;
$f$;

CREATE FUNCTION baibixin_portable._baibixin_apply_rule(rule text, v jsonb, secret_key text, rules jsonb, depth integer) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  name text := baibixin_portable._baibixin_rule_name(rule);
  res jsonb;
  el jsonb;
BEGIN
  IF depth > 100 THEN
    RAISE EXCEPTION 'baibixin: JSONB nesting deeper than 100 levels is not supported' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(v) = 'null' THEN RETURN 'null'::jsonb; END IF;
  IF name = 'redact' THEN RETURN to_jsonb('***'::text); END IF;
  IF jsonb_typeof(v) = 'array' THEN
    res := '[]'::jsonb;
    FOR el IN SELECT a.value FROM jsonb_array_elements(v) a LOOP
      res := res || jsonb_build_array(baibixin_portable._baibixin_apply_rule(rule, el, secret_key, rules, depth + 1));
    END LOOP;
    RETURN res;
  END IF;
  IF jsonb_typeof(v) = 'object' THEN
    RETURN baibixin_portable._baibixin_walk(v, rules, secret_key, depth + 1);
  END IF;
  RETURN baibixin_portable._baibixin_apply_scalar(rule, v, secret_key);
END;
$f$;

-- 15. baibixin_mask_jsonb(doc jsonb, rules jsonb, secret_key text DEFAULT NULL)  [non-STRICT]
CREATE FUNCTION baibixin_portable.baibixin_mask_jsonb(doc jsonb, rules jsonb, secret_key text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE PARALLEL SAFE
SET search_path = pg_catalog, pg_temp
AS $f$
DECLARE
  kk text;
  rv jsonb;
BEGIN
  IF doc IS NULL THEN RETURN NULL; END IF;
  -- Rust deserialises doc before looking at rules: unreadable numbers fail with XX000 even if rules IS NULL
  PERFORM baibixin_portable._baibixin_check_doc_numbers(doc);
  IF rules IS NULL THEN RETURN NULL; END IF;
  IF jsonb_typeof(rules) <> 'object' THEN
    RAISE EXCEPTION 'baibixin: rules must be a JSON object mapping key names to rule names' USING ERRCODE = '22023';
  END IF;
  FOR kk, rv IN SELECT e.key, e.value FROM jsonb_each(rules) e LOOP
    IF jsonb_typeof(rv) NOT IN ('string', 'null') THEN
      RAISE EXCEPTION 'baibixin: rule for key "%" must be a string', kk USING ERRCODE = '22023';
    END IF;
  END LOOP;
  RETURN baibixin_portable._baibixin_walk(doc, rules, secret_key, 0);
END;
$f$;

COMMIT;
