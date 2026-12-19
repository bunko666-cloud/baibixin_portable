#!/usr/bin/env python3
"""Generate the three deployment artifacts from src/core.sql (single source of truth)."""
import pathlib
root = pathlib.Path(__file__).resolve().parent.parent
core = (root / 'src' / 'core.sql').read_text()
assert '@extschema@' in core
comment = ("baibixin_portable (白鼻心可攜版): pure SQL/PL/pgSQL portable edition of baibixin "
           "(Taiwan-native data masking, deterministic pseudonymization & JSONB redaction)")
ext = '\\echo Use "CREATE EXTENSION baibixin_portable" to load this file. \\quit\n\n' + core
(root / 'sql' / 'baibixin_portable--0.1.0.sql').write_text(ext)
(root / 'baibixin_portable.control').write_text(
    f"comment = '{comment}'\ndefault_version = '0.1.0'\nrelocatable = false\n")
plain = (
    '-- baibixin_portable 0.1.0 plain psql installer (no extension directory access needed; no superuser needed if you may CREATE in the database)\n'
    '-- Usage: psql -X -d YOURDB -f sql/baibixin_portable_plain.sql\n'
    '-- Creates schema "baibixin_portable" and creates the functions there directly (not registered as an extension).\n'
    '-- To use another schema name, replace the identifier baibixin_portable below (schema name only) before running.\n'
    '\\set ON_ERROR_STOP on\nBEGIN;\nCREATE SCHEMA IF NOT EXISTS baibixin_portable;\n'
    'SET LOCAL search_path = baibixin_portable, pg_catalog;\n\n'
    + core.replace('@extschema@', 'baibixin_portable') + '\nCOMMIT;\n')
(root / 'sql' / 'baibixin_portable_plain.sql').write_text(plain)
tle = (
    '-- baibixin_portable 0.1.0 pg_tle installer\n'
    '-- Registers baibixin_portable as a Trusted Language Extension (requires pg_tle and pgtle_admin role).\n'
    '-- Usage: psql -X -d YOURDB -f sql/baibixin_portable_pgtle.sql   then: CREATE EXTENSION baibixin_portable;\n'
    '\\set ON_ERROR_STOP on\nSELECT pgtle.install_extension(\n\'baibixin_portable\',\n\'0.1.0\',\n'
    f"'{comment}',\n$_baibixin_portable_$\n" + ext + '$_baibixin_portable_$\n);\n')
(root / 'sql' / 'baibixin_portable_pgtle.sql').write_text(tle)
print('generated')
