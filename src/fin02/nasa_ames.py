"""Tolerant reader for the NASA Ames FFI 1001 files submitted to FIN-02.

The FIN-02 data protocol asked every group to submit NASA Ames 1001 files, but
in practice the files differ in delimiter, line endings, header-line counts and
missing-value flags.  This reader therefore

* takes NLHEAD from the first line when it is present,
* starts looking for data at NLHEAD (or at line 0 when NLHEAD is absent),
* keeps only lines in which *every* token parses as a number, and
* keeps only rows whose column count equals the most common column count, so a
  wrong NLHEAD cannot leak numeric header lines (scale factors, dates) into
  the data block.

Missing-value flags (-9999, -99999, -9999.0, NaN, N/A) become NaN.
"""
from __future__ import annotations

import re
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np

MISSING = (-9999.0, -99999.0, -999.0, -99991.0)
_SPLIT = re.compile(r"[\s,;]+")


@dataclass
class NasaAmes:
    path: Path
    header: list[str]
    data: np.ndarray            # (nrow, ncol), missing values as NaN
    nlhead: int | None = None
    meta: dict = field(default_factory=dict)

    def col(self, i: int) -> np.ndarray:
        return self.data[:, i]

    @property
    def header_text(self) -> str:
        return "\n".join(self.header)


def _tokens(line: str) -> list[str]:
    line = line.strip().replace("﻿", "")
    if not line:
        return []
    return [t for t in _SPLIT.split(line) if t != ""]


def _to_float(tok: str) -> float:
    t = tok.strip().strip('"')
    if t.upper() in ("NAN", "N/A", "NA"):
        return np.nan
    return float(t)


def _numeric_row(line: str):
    toks = _tokens(line)
    if not toks:
        return None
    try:
        return [_to_float(t) for t in toks]
    except ValueError:
        return None


def read_text_lines(path: Path) -> list[str]:
    raw = Path(path).read_bytes()
    for enc in ("utf-8", "latin-1"):
        try:
            txt = raw.decode(enc)
            break
        except UnicodeDecodeError:
            continue
    # normalise CR-only (classic Mac) and CRLF line endings
    txt = txt.replace("\r\n", "\n").replace("\r", "\n")
    return txt.split("\n")


def read_nasa_ames(path, ncol: int | None = None, start: int | None = None) -> NasaAmes:
    path = Path(path)
    lines = read_text_lines(path)
    nlhead = None
    first = _tokens(lines[0]) if lines else []
    if len(first) >= 2:
        try:
            a, b = int(float(first[0])), int(float(first[1]))
            if b in (1001, 1010, 2010) and 5 < a < 200:
                nlhead = a
        except ValueError:
            pass
    i0 = start if start is not None else (nlhead - 1 if nlhead else 0)
    rows, idx = [], []
    for k in range(max(i0, 0), len(lines)):
        r = _numeric_row(lines[k])
        if r is not None:
            rows.append(r)
            idx.append(k)
    if not rows:
        raise ValueError(f"no numeric data found in {path}")
    if ncol is None:
        ncol = Counter(len(r) for r in rows).most_common(1)[0][0]
    keep = [(k, r) for k, r in zip(idx, rows) if len(r) == ncol]
    first_data_line = keep[0][0]
    data = np.array([r for _, r in keep], dtype=float)
    for m in MISSING:
        data[np.isclose(data, m)] = np.nan
    header = [l.rstrip() for l in lines[:first_data_line]]
    return NasaAmes(path=path, header=header, data=data, nlhead=nlhead)
