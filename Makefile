PY ?= python

.PHONY: all data figures quick test paper clean

all: figures paper

figures:
	$(PY) scripts/run_all.py

quick:
	$(PY) scripts/run_all.py --quick

test:
	$(PY) -m pytest -q

paper:
	cd paper && latexmk -pdf -interaction=nonstopmode fin02_blind.tex

clean:
	rm -rf data/processed/*.csv figures/*.png figures/*.pdf tables/*
	cd paper && latexmk -C fin02_blind.tex
