"""Paths and metadata loading."""
from __future__ import annotations

from functools import lru_cache
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data"
RAW = DATA / "raw"
META = DATA / "metadata"
PROCESSED = DATA / "processed"
FIGURES = ROOT / "figures"
TABLES = ROOT / "tables"

for _p in (PROCESSED, FIGURES, TABLES):
    _p.mkdir(parents=True, exist_ok=True)


@lru_cache(maxsize=None)
def load_yaml(name: str) -> dict:
    with open(META / name, encoding="utf-8") as fh:
        return yaml.safe_load(fh)


def samples() -> dict:
    return load_yaml("samples.yaml")


def instruments() -> dict:
    return load_yaml("instruments.yaml")["instruments"]
