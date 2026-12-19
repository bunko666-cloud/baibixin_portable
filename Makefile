# baibixin_portable 0.1.0 — pure SQL/PL/pgSQL portable edition of baibixin 0.1.0
EXTENSION = baibixin_portable
DATA = sql/baibixin_portable--0.1.0.sql
EXTRA_INSTALL = baibixin_portable.control

PG_CONFIG ?= pg_config
EXTDIR := $(shell $(PG_CONFIG) --sharedir)/extension

all:
	@echo "Nothing to build: pure SQL/PL/pgSQL. Use: make install | psql -f sql/baibixin_portable_plain.sql | psql -f sql/baibixin_portable_pgtle.sql"

install:
	install -m 644 baibixin_portable.control $(DESTDIR)$(EXTDIR)/
	install -m 644 sql/baibixin_portable--0.1.0.sql $(DESTDIR)$(EXTDIR)/

uninstall:
	rm -f $(DESTDIR)$(EXTDIR)/baibixin_portable.control $(DESTDIR)$(EXTDIR)/baibixin_portable--0.1.0.sql

# Regenerate the three deployment files from the single source src/core.sql
generate:
	python3 tools/generate.py

.PHONY: all install uninstall generate
