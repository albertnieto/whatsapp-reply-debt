.PHONY: setup setup-pi pending check

setup:
	bash scripts/setup.sh

setup-pi:
	bash scripts/setup-pi.sh

pending:
	bash scripts/pending.sh

check:
	bash scripts/check.sh
