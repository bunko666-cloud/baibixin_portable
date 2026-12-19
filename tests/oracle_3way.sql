-- baibixin_portable 0.1.0 — differential oracle: Rust baibixin 0.1.0 (public) vs portable installs
-- Schemas to compare are listed in TEMP table ora_targets (name, schema).
-- Every call is wrapped; results are compared as text, float8 results as IEEE-754 bits (float8send hex),
-- errors as SQLSTATE. \gset variables: none.
\set ON_ERROR_STOP on
\pset pager off
BEGIN;
SET LOCAL statement_timeout = '30s';
SET LOCAL temp_file_limit = '64MB';

CREATE TEMP TABLE ora_cases(id serial, fn text, args text, kind text);
CREATE TEMP TABLE ora_targets(name text, schema text);
INSERT INTO ora_targets VALUES ('rust', 'public');
INSERT INTO ora_targets SELECT 'portable_' || s, s FROM unnest(string_to_array(:'targets', ',')) s;

-- helper to add calls
CREATE FUNCTION pg_temp.add(fn text, args text, kind text DEFAULT 'text') RETURNS void LANGUAGE sql AS
$$ INSERT INTO ora_cases(fn, args, kind) VALUES (fn, args, kind) $$;

-- ---------- 1 tw_id
SELECT pg_temp.add('baibixin_mask_tw_id', quote_nullable(v)) FROM unnest(ARRAY['A100000000',' a100000000 ','AB00000000','A800000000','','12345','1234','A12345678','A1234567890','a123456789','X1','Ａ１２３４５','  ','\tA100000000\n',NULL,'B234567890','AABCDEFGHIJ']) v;
-- ---------- 2 tw_name
SELECT pg_temp.add('baibixin_mask_tw_name', quote_nullable(v)) FROM unnest(ARRAY['王明','張小明','歐陽修','歐陽小明','司徒小明','范姜志明','張簡美惠','諸葛孔明','陳美玲玲','歐陽','王','John Smith','Mary-Jane Watson','','  ','John  Smith','O''Neil Jr.','J.R. Smith','jean-luc picard',NULL,'司馬','司馬懿','万俟明','萬俟明','ßeta test','陳','Anne-Marie O''Connor','李小龍 Bruce','A B','\u3000王明\u3000']) v;
-- ---------- 3 tw_phone
SELECT pg_temp.add('baibixin_mask_tw_phone', quote_nullable(v)) FROM unnest(ARRAY['0912-345-678','0912345678','0912 345 678','+886-912-345-678','+886912345678','02-2345-6789','0223456789','04-2234-5678','037-123456','03-9123-4567','０９１２３４５６７８','02-2345-6789#123','','049-1234567','082-123456','0836-12345','+886-2-2345-6789','+886 2 23456789','12345','1234567','02-2345-6789 ext 12','02-2345-6789轉99','+886-912345678','0800-123-456','037123456','(02)2345-6789','+886-4-2234-5678','+886-37-123456','089-123456','分機','EXT 123','0912-345-678 EXT.5','+886','886-912-345-678',' 0912345678 ',NULL,'03-1234567','0491234567','037-12345','+886-2-23456789#1','İext','02-23456789分12']) v;
-- ---------- 4 tw_address
SELECT pg_temp.add('baibixin_mask_tw_address', CASE WHEN g IS NULL THEN quote_nullable(v) ELSE quote_nullable(v) || ', ' || quote_nullable(g) END)
FROM unnest(ARRAY['台北市大安區忠孝東路四段100號5樓','臺中市西屯區臺灣大道三段99號','彰化縣員林市中山路一段1號','新竹縣竹北市光明六路10號','106台北市大安區復興南路一段1號','花蓮縣吉安鄉中山路三段1號','台北市','某地不知名','','106 台北市大安區','１０６台北市','高雄市前鎮區','台南市東區大學路1號','台北市信義區市府路1號','屏東縣琉球鄉','新北市板橋區縣民大道','台北市大安區和平東路二段１２３號','臺北市中山區南京東路二段','台北市大安區信義路','新竹市東區',NULL]) v,
     unnest(ARRAY['city','district','road',' ROAD ','street','',NULL]) g;
-- ---------- 5 email
SELECT pg_temp.add('baibixin_mask_email', quote_nullable(v)) FROM unnest(ARRAY['someone@example.com','ab@example.com','noatsign','a@b','@x','','a@b@c',' x@y.z ','王小明@example.tw','ab',NULL,' @a']) v;
-- ---------- 6 card
SELECT pg_temp.add('baibixin_mask_card', quote_nullable(v)) FROM unnest(ARRAY['4111-1111-1111-1234','4111 1111 1111 1234','4111111111111234','1234567890','1234','','４１１１１１１１１１１１１２３４','378282246310005','12345','12',NULL,' 4111111111111234 ']) v;
-- ---------- 7 bank account
SELECT pg_temp.add('baibixin_mask_bank_account', quote_nullable(v)) FROM unnest(ARRAY['004-1234-5678-9012','12345678901234','123-456789','004-12345678','','12','００４-1234-5678','004-12','12-34-56','abc-12-34',NULL,' 1234-5678 ']) v;
-- ---------- 8 plate
SELECT pg_temp.add('baibixin_mask_tw_plate', quote_nullable(v)) FROM unnest(ARRAY['ABC-1234','AB-1234','1234-AB','abc-1234','ABC-123','','AB','1234','ABC-1234 ','AB-12','A-1','ABC1234','ß-1234','ＭＹ-1234',NULL,'ABC']) v;
-- ---------- 9 carrier
SELECT pg_temp.add('baibixin_mask_tw_carrier', quote_nullable(v)) FROM unnest(ARRAY['/AB12+CD','/ab12+cd','','/','AB12','/AB12','ABCDE','/ABCDE','abc','/abcdefg','/AB12+CD+',NULL,' /ab12+cd ']) v;
-- ---------- 10 tax id
SELECT pg_temp.add('baibixin_mask_tw_tax_id', quote_nullable(v)) FROM unnest(ARRAY['12345678','1234567','','1234','12345','12-345678','１２３４５６７８','123456789',NULL,' 12345678 ']) v;
-- ---------- 11 pseudonym
SELECT pg_temp.add('baibixin_pseudonym', quote_nullable(v) || ', ' || quote_nullable(k) || CASE WHEN p IS NULL THEN '' ELSE ', ' || quote_nullable(p) END)
FROM unnest(ARRAY['SYNTH-0001','what do ya want for nothing?','合成客戶甲','','ß',NULL]) v,
     unnest(ARRAY['demo-key','Jefe','金鑰', repeat('k', 100), repeat('長', 30), '']) k,
     unnest(ARRAY['PSEUDO_','X_',NULL]) p;
-- ---------- 12 generalize_date
SELECT pg_temp.add('baibixin_generalize_date', quote_nullable(v) || '::date' || CASE WHEN g IS NULL THEN '' ELSE ', ' || quote_nullable(g) END)
FROM unnest(ARRAY['2026-12-19','2026-03-31','infinity','-infinity','0001-02-03 BC','0005-02-03 BC','0011-02-03 BC','4713-01-01 BC','5874897-12-31','0001-01-01',NULL,'2000-02-29']) v,
     unnest(ARRAY['month','quarter','year','decade',' week ','YEAR',NULL]) g;
-- ---------- 13 generalize_num
SELECT pg_temp.add('baibixin_generalize_num', quote_nullable(v) || '::float8, ' || quote_nullable(b) || '::float8')
FROM unnest(ARRAY['65432','70000','0','-1500','1.3','-0','1e20','2.5e-5','123.456','NaN','Infinity','-Infinity','1e308','-1e308','0.3333333333333333','662936471232937.2','31722300588172752','-1e-300','5e-324',NULL]) v,
     unnest(ARRAY['10000','0.5','0','-5','NaN','1e-6','Infinity','3','1e300','0.1']) b;
-- ---------- 14 noise_num
SELECT pg_temp.add('baibixin_noise_num', quote_nullable(v) || '::float8, ' || quote_nullable(s) || '::float8, ' || quote_nullable(k) || ', ' || quote_nullable(r), 'bits')
FROM unnest(ARRAY['50000','0','-1.5','NaN','Infinity','-0']) v,
     unnest(ARRAY['1000','0','-1','NaN']) s,
     unnest(ARRAY['demo-key','k','', repeat('z', 80)]) k,
     unnest(ARRAY['R1','R2','紀錄']) r;
SELECT pg_temp.add('baibixin_noise_num', format('%s::float8, 1000::float8, %L, %L', 50000, 'demo-key', 'R' || g), 'bits') FROM generate_series(1, 40) g;
-- ---------- 15 mask_jsonb
SELECT pg_temp.add('baibixin_mask_jsonb', CASE WHEN d IS NULL THEN 'NULL::jsonb' ELSE quote_nullable(d) || '::jsonb' END || ', ' ||
   CASE WHEN r IS NULL THEN 'NULL::jsonb' ELSE quote_nullable(r) || '::jsonb' END || CASE WHEN k = '<default>' THEN '' ELSE ', ' || quote_nullable(k) END, 'jsonb')
FROM unnest(ARRAY['{"name":"歐陽小明","phone":"0912-345-678","id":"SYNTH-0001","address":"台北市大安區忠孝東路四段100號","drop_me":"secret","other":42,"contacts":[{"name":"張小明","email":"ming@example.com","note":{"phone":"02-2345-6789"}},{"name":"John Smith"}],"tags":["a","b"],"salary":65432}',
 '[{"name": "王明"}, {"name": "范姜志明"}]','{"contacts": {"name": "張小明", "x": 1}}',
 '{"x": 1.50, "y": 1e20, "z": 100.000, "w": [1e-7, 0.000001, 123456789012345678901234567890, -0.0, 2.5e-5, 1e16, 1e15, 5e-324, 1.7976931348623157e308, 9007199254740993, 0.30000000000000004]}',
 '5','null','"x"','[1.50, true, null]','{"a":{"b":{"c":1.0}}}','{"phone":["0912-345-678", null, 5, true]}','{"n": true, "m": false}',
 '{"s": 65432.0, "t": "abc", "u": "1e3"}','{"p": 912345678}','{"id": "x"}','{"d":"2026-01-01","e":"so@example.com","c":"4111-1111-1111-1234","b":"004-1234-5678-9012","pl":"ABC-1234","ca":"/AB12+CD","tx":"12345678","tw":"A100000000"}',
 '{}','[]', NULL]) d,
 unnest(ARRAY['{}','{"name":"tw_name","phone":"tw_phone","id":"pseudonym","address":"tw_address:road","drop_me":"redact","email":"email","salary":"generalize_num:10000"}',
 '{"name": "no_such_rule"}','[]','{"name":null}','{"contacts":"redact"}','{"x":"tw_name"}','{"s":"generalize_num:1000"}','{"s":"generalize_num"}','{"s":"generalize_num:abc"}','{"id":"pseudonym:ID_"}',
 '{"name": 5}','null','{"p":"tw_phone"}','{"phone":"tw_phone"}','{"address":"tw_address:street"}','{"d":"tw_id","e":"email","c":"card","b":"bank_account","pl":"tw_plate","ca":"tw_carrier","tx":"tw_tax_id","tw":"tw_id"}',
 '{"s":"generalize_num: 0 "}','{"w":"redact"}','{"x":" pseudonym "}', NULL]) r,
 unnest(ARRAY['demo-key', NULL, '', '<default>']) k;
-- deep nesting (depth limit)
SELECT pg_temp.add('baibixin_mask_jsonb', quote_nullable(repeat('{"a":', n) || '1' || repeat('}', n)) || '::jsonb, ''{}''::jsonb', 'jsonb') FROM unnest(ARRAY[50, 99, 100, 101, 102]) n;
SELECT pg_temp.add('baibixin_mask_jsonb', quote_nullable(repeat('[', n) || '1' || repeat(']', n)) || '::jsonb, ''{"a":"redact"}''::jsonb', 'jsonb') FROM unnest(ARRAY[99, 100, 101]) n;

-- ---------- execute every case on every target
CREATE TEMP TABLE ora_results(case_id integer, target text, result text);
DO $do$
DECLARE
  c record;
  t record;
  stmt text;
  res text;
BEGIN
  FOR c IN SELECT * FROM ora_cases ORDER BY id LOOP
    FOR t IN SELECT * FROM ora_targets LOOP
      stmt := format('SELECT %s FROM %I.%I(%s)',
                     CASE c.kind WHEN 'bits' THEN 'encode(float8send(r), ''hex'')' ELSE 'r::text' END,
                     t.schema, c.fn, c.args);
      stmt := replace(stmt, 'SELECT ' || CASE c.kind WHEN 'bits' THEN 'encode(float8send(r), ''hex'')' ELSE 'r::text' END || ' FROM ', 'SELECT ' || CASE c.kind WHEN 'bits' THEN 'encode(float8send(r), ''hex'')' ELSE 'r::text' END || ' FROM ') ;
      stmt := format('SELECT %s FROM %I.%I(%s) AS r',
                     CASE c.kind WHEN 'bits' THEN 'encode(float8send(r), ''hex'')' ELSE 'r::text' END,
                     t.schema, c.fn, c.args);
      BEGIN
        EXECUTE stmt INTO res;
        res := coalesce(res, '<NULL>');
      EXCEPTION WHEN OTHERS THEN
        res := 'ERROR ' || SQLSTATE;
      END;
      INSERT INTO ora_results VALUES (c.id, t.name, res);
    END LOOP;
  END LOOP;
END
$do$;

\echo === cases per function
SELECT fn, count(*) AS cases FROM ora_cases GROUP BY fn ORDER BY fn;
SELECT count(*) AS total_cases, (SELECT string_agg(name, ', ' ORDER BY name) FROM ora_targets) AS targets FROM ora_cases;

\echo === mismatches vs Rust baibixin 0.1.0
SELECT c.id, c.fn, c.fn || '(' || c.args || ')' AS call, r.result AS rust, p.target, p.result AS portable
FROM ora_cases c
JOIN ora_results r ON r.case_id = c.id AND r.target = 'rust'
JOIN ora_results p ON p.case_id = c.id AND p.target <> 'rust'
WHERE p.result IS DISTINCT FROM r.result
ORDER BY c.id, p.target;

\echo === summary per function and target
SELECT c.fn, p.target, count(*) AS cases,
       count(*) FILTER (WHERE p.result IS NOT DISTINCT FROM r.result) AS pass,
       count(*) FILTER (WHERE p.result IS DISTINCT FROM r.result) AS fail,
       count(*) FILTER (WHERE r.result LIKE 'ERROR %') AS rust_errors,
       count(*) FILTER (WHERE r.result = '<NULL>') AS rust_nulls
FROM ora_cases c
JOIN ora_results r ON r.case_id = c.id AND r.target = 'rust'
JOIN ora_results p ON p.case_id = c.id AND p.target <> 'rust'
GROUP BY c.fn, p.target ORDER BY p.target, c.fn;
SELECT p.target, count(*) AS cases,
       count(*) FILTER (WHERE p.result IS NOT DISTINCT FROM r.result) AS pass,
       count(*) FILTER (WHERE p.result IS DISTINCT FROM r.result) AS fail
FROM ora_results r JOIN ora_results p ON p.case_id = r.case_id AND p.target <> 'rust'
WHERE r.target = 'rust' GROUP BY p.target ORDER BY p.target;
ROLLBACK;
