"""Readers that turn each group's FIN-02 blind-test submission into tidy tables.

Every reader returns a :class:`pandas.DataFrame` with a common set of columns,
so that the analysis code never needs to know about an individual file format.

Drop-freezing (immersion) tables  -> columns in ``DROP_COLUMNS``
Online / CFDC / filter tables     -> columns in ``ONLINE_COLUMNS``

Confidence intervals are converted to absolute lower/upper bounds
(``*_lo`` / ``*_hi``) wherever the submitting group supplied them.  The
version choices (which of several resubmissions is used) follow the
``received.txt`` log and are documented in ``data/metadata/instruments.yaml``.
"""
from __future__ import annotations

import re
from pathlib import Path

import numpy as np
import pandas as pd

from .config import RAW, load_yaml
from .nasa_ames import read_nasa_ames, read_text_lines

DROP_COLUMNS = [
    "instrument", "sample", "run", "T_K", "T_err",
    "inp_w", "inp_w_lo", "inp_w_hi",          # INP per litre of suspension
    "inp_a_rep", "inp_a_rep_lo", "inp_a_rep_hi",  # INP per m3 air as reported
    "file",
]
ONLINE_COLUMNS = [
    "instrument", "sample", "run", "time_s", "scan", "T_K", "T_err",
    "SSw", "SSw_err", "inp", "inp_lo", "inp_hi",
    "breakthrough", "flag", "file",
]


def _df(rows: dict, cols) -> pd.DataFrame:
    df = pd.DataFrame(rows)
    for c in cols:
        if c not in df:
            df[c] = np.nan
    return df[cols]


def _bounds(x, ci, mode="sym"):
    """Return absolute (lo, hi) bounds from a margin of error."""
    x = np.asarray(x, float)
    ci = np.asarray(ci, float)
    lo = x - ci
    hi = x + ci
    return lo, hi


# --------------------------------------------------------------------------
# Drop-freezing instruments
# --------------------------------------------------------------------------

def read_binary(path, sample):
    na = read_nasa_ames(path)
    d = na.data
    lo, hi = _bounds(d[:, 3], d[:, 4])
    alo, ahi = _bounds(d[:, 5], d[:, 6])
    return _df(dict(T_K=d[:, 1], inp_w=d[:, 3], inp_w_lo=lo, inp_w_hi=hi,
                    inp_a_rep=d[:, 5], inp_a_rep_lo=alo, inp_a_rep_hi=ahi,
                    run=d[:, 8].astype(int).astype(str)), DROP_COLUMNS)


def read_csu_is(path, sample):
    """CSU ice spectrometer: upper/lower 95% CI given as offsets."""
    d = read_nasa_ames(path).data
    rows = dict(T_K=d[:, 0], inp_w=d[:, 2],
                inp_w_hi=d[:, 2] + d[:, 3], inp_w_lo=d[:, 2] - d[:, 4], run="1")
    if d.shape[1] >= 8:
        rows.update(inp_a_rep=d[:, 5], inp_a_rep_hi=d[:, 5] + d[:, 6],
                    inp_a_rep_lo=d[:, 5] - d[:, 7])
    return _df(rows, DROP_COLUMNS)


def read_kit_cs(path, sample):
    d = read_nasa_ames(path).data
    lo, hi = _bounds(d[:, 2], d[:, 3])
    rows = dict(T_K=d[:, 0], inp_w=d[:, 2], inp_w_lo=lo, inp_w_hi=hi, run="1")
    if d.shape[1] >= 8:
        alo, ahi = _bounds(d[:, 5], d[:, 6])
        rows.update(inp_a_rep=d[:, 5], inp_a_rep_lo=alo, inp_a_rep_hi=ahi)
    return _df(rows, DROP_COLUMNS)


def read_leeds(path, sample):
    """Leeds uL-NIPI: temperature in degC, one file per droplet array.

    For the impinger samples, diluted arrays report INP per litre of the
    *diluted* water ("after dilution"); these are rescaled to the stock
    impinger water here.  (The mystery-suspension files already refer to the
    original suspension.)
    """
    na = read_nasa_ames(path)
    d = na.data.copy()
    m = re.search(r"diluted by a factor of ([0-9.eE-]+) \(INP per litre of water are reported for the water used",
                  na.header_text)
    if m:
        d[:, 2:4] /= float(m.group(1))
    lo, hi = _bounds(d[:, 2], d[:, 3])
    rows = dict(T_K=d[:, 0] + 273.15, inp_w=d[:, 2], inp_w_lo=lo, inp_w_hi=hi,
                run=Path(path).stem.split("-")[-1])
    if d.shape[1] >= 6:
        alo, ahi = _bounds(d[:, 4], d[:, 5])
        rows.update(inp_a_rep=d[:, 4], inp_a_rep_lo=alo, inp_a_rep_hi=ahi)
    return _df(rows, DROP_COLUMNS)


def read_mainz(path, sample, T_offset=2.5):
    """Mainz acoustic levitator.

    The group asked (e-mail of 2016-07-20, see received.txt) for 2.5 K to be
    added to all temperatures; this is applied here.
    """
    d = read_nasa_ames(path).data
    rows = dict(T_K=d[:, 0] + T_offset, inp_w=d[:, 2], T_err=0.5, run="1")
    if d.shape[1] == 6:
        rows.update(inp_a_rep=d[:, 4])
    else:  # M2 file carries a concentration factor in column 5
        rows.update(run=np.where(d[:, 4] == 1, "undiluted", "x" + pd.Series(d[:, 4]).astype(str)))
    return _df(rows, DROP_COLUMNS)


def read_ncsu(path, sample):
    """NC State cold stage: CI given in temperature space (K)."""
    d = read_nasa_ames(path).data
    rows = dict(T_K=d[:, 1], inp_w=d[:, 3], T_err=d[:, 4], run="1")
    if d.shape[1] >= 7:
        rows.update(inp_a_rep=d[:, 5])
    return _df(rows, DROP_COLUMNS)


def read_wisdom(path, sample):
    """Weizmann WISDOM.

    NB: the per-m3-air column is low by a factor of 1000 (litre/m3 confusion);
    INP per m3 air is therefore always recomputed from the water values.
    """
    d = read_nasa_ames(path).data
    rows = dict(T_K=d[:, 0], inp_w=d[:, 2], T_err=0.2, run="1")
    if d.shape[1] >= 6:
        rows.update(inp_a_rep=d[:, 4] * 1000.0)
    return _df(rows, DROP_COLUMNS)


def read_vodca(path, sample, sheet):
    """TU Wien VODCA: latest (2017-11-20) spreadsheet with confidence intervals."""
    x = pd.read_excel(path, sheet_name=sheet, header=None).iloc[4:]
    x = x.apply(pd.to_numeric, errors="coerce").replace(-9999, np.nan)
    T, w, ci, a, aci = (x[i].to_numpy(float) for i in (1, 4, 5, 7, 8))
    lo, hi = _bounds(w, ci)
    alo, ahi = _bounds(a, aci)
    return _df(dict(T_K=T, inp_w=w, inp_w_lo=lo, inp_w_hi=hi, inp_a_rep=a,
                    inp_a_rep_lo=alo, inp_a_rep_hi=ahi, run="1"), DROP_COLUMNS)


def read_fridge_wet(path, sample, kind):
    """FRIDGE operated as a cold stage.

    kind = 'impinger' : INP per m3 air of the impinger water (water conc. is
                        back-calculated later with the offline-table volumes)
    kind = 'bulk'     : INP per m3 of water  -> converted to per litre
    kind = 'filter'   : FRIDGE's own NAUA filter samples, INP per m3 air
    """
    na = read_nasa_ames(path)
    d = na.data
    lo, hi = _bounds(d[:, 1], d[:, 2])
    run = Path(path).name.split(".")[0].split("_")[-1]
    if kind == "filter":
        m = re.search(r"collected from (\d\d:\d\d:\d\d) to (\d\d:\d\d:\d\d)", na.header_text)
        df = _df(dict(T_K=d[:, 0], inp_a_rep=d[:, 1], inp_a_rep_lo=lo, inp_a_rep_hi=hi,
                      run=run, T_err=0.1), DROP_COLUMNS)
        df["t_start"], df["t_end"] = (m.group(1), m.group(2)) if m else (None, None)
        return df
    if kind == "bulk":
        return _df(dict(T_K=d[:, 0], inp_w=d[:, 1] / 1000.0, inp_w_lo=lo / 1000.0,
                        inp_w_hi=hi / 1000.0, run=run, T_err=0.1), DROP_COLUMNS)
    return _df(dict(T_K=d[:, 0], inp_a_rep=d[:, 1], inp_a_rep_lo=lo, inp_a_rep_hi=hi,
                    run=run, T_err=0.1), DROP_COLUMNS)


# --------------------------------------------------------------------------
# Online instruments (CFDCs etc.)
# --------------------------------------------------------------------------

def read_csu_cfdc(path, sample, cut="165"):
    """CSU CFDC (revision r01).

    Two INP estimates are given: a 3-um optical cut (``INP``) which is
    baseline-subtracted and can be affected by large aerosol, and a larger
    cut size (``INP_165``).  ``cut`` selects which is the primary estimate;
    the other is returned in ``inp_alt``.
    """
    d = read_nasa_ames(path).data
    i_main, i_alt = (10, 8) if cut == "165" else (8, 10)
    if cut != "165":   # 3-um data flagged for aerosol influence are not used
        aero = d[:, 14] == 1
        d = d.copy()
        d[aero, 8] = np.nan
    df = _df(dict(time_s=d[:, 0], scan=d[:, 1], SSw=d[:, 4], SSw_err=d[:, 5],
                  T_K=d[:, 6] + 273.15, T_err=d[:, 7], inp=d[:, i_main],
                  inp_lo=d[:, i_main] - d[:, i_main + 1], inp_hi=d[:, i_main] + d[:, i_main + 1],
                  breakthrough=d[:, 13] == 1, flag=d[:, 14] == 1, run="1"), ONLINE_COLUMNS)
    df["inp_alt"] = d[:, i_alt]
    df["impactor"] = d[:, 12] == 1
    return df


def _ref_time_seconds(header_text):
    m = re.search(r"reference time:\s*(\d{8})\s+(\d{1,2}):(\d{2}):(\d{2})", header_text)
    if not m:
        return 0.0
    h, mi, s = (int(v) for v in m.groups()[1:])
    return h * 3600 + mi * 60 + s


def read_pinc(path, sample):
    """ETH PINC; time is relative to the AIDA/NAUA reference time (in header).

    A negative scan number flags data above the droplet-survival line.
    """
    na = read_nasa_ames(path)
    d = na.data
    t0 = _ref_time_seconds(na.header_text)
    lo, hi = _bounds(d[:, 8], d[:, 9])
    return _df(dict(time_s=d[:, 0] + t0, SSw=d[:, 1], scan=np.abs(d[:, 2]), T_K=d[:, 3],
                    T_err=d[:, 4], SSw_err=d[:, 7], inp=d[:, 8], inp_lo=lo, inp_hi=hi,
                    breakthrough=d[:, 2] < 0, flag=False, run="1"), ONLINE_COLUMNS)


def read_inka(path, sample):
    """KIT INKA version 2 (2016-06-24); all points below droplet breakthrough."""
    d = read_nasa_ames(path).data
    lo, hi = _bounds(d[:, 6], d[:, 7])
    return _df(dict(time_s=d[:, 0], scan=d[:, 1], T_K=d[:, 2], T_err=d[:, 3], SSw=d[:, 4],
                    SSw_err=d[:, 5], inp=d[:, 6], inp_lo=lo, inp_hi=hi,
                    breakthrough=False, flag=False, run="1"), ONLINE_COLUMNS)


def read_spin(path, sample):
    """SPIN (TROPOS SPIN4 and MIT SPIN1) – negative scan = breakthrough run."""
    d = read_nasa_ames(path).data
    ci = d[:, 9]
    lo, hi = _bounds(d[:, 8], ci)
    return _df(dict(time_s=d[:, 0], SSw=d[:, 1], scan=np.abs(d[:, 2]), T_K=d[:, 3],
                    T_err=d[:, 4], SSw_err=d[:, 7], inp=d[:, 8], inp_lo=lo, inp_hi=hi,
                    breakthrough=d[:, 2] < 0, flag=False, run=Path(path).stem), ONLINE_COLUMNS)


def read_pnnl(path, sample, line):
    """PNNL CIC: one constant-SSw measurement per sample (row ``line``)."""
    d = read_nasa_ames(path).data
    r = d[line - 1:line]
    lo, hi = _bounds(r[:, 8], r[:, 9])
    return _df(dict(SSw=r[:, 0], time_s=r[:, 1], scan=1, T_K=r[:, 3], T_err=r[:, 4],
                    SSw_err=r[:, 7], inp=r[:, 8], inp_lo=lo, inp_hi=hi,
                    breakthrough=False, flag=False, run="1"), ONLINE_COLUMNS)


def read_tamu(path, sample, cut="5um"):
    """TAMU CFDC (version 2, 2016-11-01, revised cut sizes).

    Two optical cut sizes are reported (2 and 5 um); the 2-um value can be
    contaminated by large aerosol, the 5-um value may underestimate INP.
    The stated concentration uncertainty is +/-39 %, SSw +/-1.75 %.
    """
    d = read_nasa_ames(path).data
    i_main, i_alt = (5, 4) if cut == "5um" else (4, 5)
    # temperature is constant within a scan; a new scan starts when T changes
    scan = np.cumsum(np.r_[1, np.abs(np.diff(d[:, 2])) > 0.5])
    return _df(dict(time_s=d[:, 0], SSw=d[:, 1], T_K=d[:, 2], T_err=1.5, SSw_err=1.75,
                    inp=d[:, i_main], inp_lo=d[:, i_main] * 0.61, inp_hi=d[:, i_main] * 1.39,
                    scan=scan, breakthrough=d[:, 6] == 1, flag=False, run="1"),
               ONLINE_COLUMNS).assign(inp_alt=d[:, i_alt])


def read_cnr(path, sample):
    """CNR-ISAC dynamic filter processing chamber (AIDA filter samples)."""
    d = read_nasa_ames(path).data
    lo, hi = _bounds(d[:, 6], d[:, 7])
    return _df(dict(time_s=d[:, 0], SSw=d[:, 1], scan=d[:, 2], T_K=d[:, 3], SSw_err=d[:, 5],
                    inp=d[:, 6], inp_lo=lo, inp_hi=hi, T_err=0.1,
                    breakthrough=False, flag=False, run="1"), ONLINE_COLUMNS)


def read_fridge_dep(path, sample):
    """FRIDGE deposition/condensation mode on AIDA filter (wafer) samples."""
    na = read_nasa_ames(path)
    d = na.data
    lo, hi = _bounds(d[:, 2], d[:, 3])
    m = re.search(r"collected from (\d\d:\d\d:\d\d) to (\d\d:\d\d:\d\d)", na.header_text)
    t_mid = np.nan
    if m:
        a, b = (sum(int(x) * f for x, f in zip(s.split(":"), (3600, 60, 1))) for s in m.groups())
        t_mid = 0.5 * (a + b)
    return _df(dict(T_K=d[:, 0], SSw=d[:, 1], inp=d[:, 2], inp_lo=lo, inp_hi=hi,
                    T_err=0.1, SSw_err=1.0, breakthrough=False, flag=False, time_s=t_mid,
                    run=Path(path).name.split("_sample_")[1].split(".")[0]),
               ONLINE_COLUMNS)


def read_aida(path, sample):
    """AIDA expansion: INP from WELAS (15-um ice threshold), +/-20 %."""
    d = read_nasa_ames(path).data
    df = _df(dict(time_s=d[:, 0], T_K=d[:, 1], SSw=d[:, 3], inp=d[:, 4], inp_lo=d[:, 5],
                  inp_hi=d[:, 6], T_err=0.3, SSw_err=d[:, 14], scan=1,
                  breakthrough=False, flag=False, run="1"), ONLINE_COLUMNS)
    df["p_hPa"] = d[:, 2]
    df["n_drop"] = d[:, 15]
    df["n_cpc"] = d[:, 16]
    df["n_aer"] = d[:, 17]          # dilution corrected total aerosol, std m-3
    return df


READERS = {
    "binary": read_binary, "csu_is": read_csu_is, "kit_cs": read_kit_cs,
    "leeds": read_leeds, "mainz": read_mainz, "ncsu": read_ncsu,
    "wisdom": read_wisdom, "vodca": read_vodca, "fridge_wet": read_fridge_wet,
    "csu_cfdc": read_csu_cfdc, "pinc": read_pinc, "inka": read_inka,
    "spin": read_spin, "pnnl": read_pnnl, "tamu": read_tamu, "cnr": read_cnr,
    "fridge_dep": read_fridge_dep, "aida": read_aida,
}


def load_instrument(inst_id: str, spec: dict) -> pd.DataFrame:
    """Load every file listed for one instrument in instruments.yaml."""
    reader = READERS[spec["reader"]]
    frames = []
    for sample, entries in spec["files"].items():
        if isinstance(entries, (str, dict)):
            entries = [entries]
        for e in entries:
            if isinstance(e, str):
                e = {"path": e}
            opts = {k: v for k, v in e.items() if k != "path"}
            paths = sorted(RAW.glob(e["path"]))
            if not paths:
                raise FileNotFoundError(f"{inst_id}/{sample}: no file matches {e['path']}")
            for p in paths:
                df = reader(p, sample, **opts)
                df["instrument"] = inst_id
                df["sample"] = sample
                df["file"] = str(p.relative_to(RAW))
                frames.append(df)
    return pd.concat(frames, ignore_index=True)


def load_all(kind: str | None = None) -> pd.DataFrame:
    meta = load_yaml("instruments.yaml")
    frames = []
    for inst_id, spec in meta["instruments"].items():
        if kind is not None and spec["kind"] != kind:
            continue
        frames.append(load_instrument(inst_id, spec))
    return pd.concat(frames, ignore_index=True)


# --------------------------------------------------------------------------
# NAUA / AIDA aerosol size distributions
# --------------------------------------------------------------------------

def read_sdfit(path) -> dict:
    """Read one KIT ``*_nsm-fit_*.csv`` file (combined SMPS+APS distribution)."""
    lines = [l.strip() for l in read_text_lines(path)]
    out = {"file": Path(path).name}
    head = lines[0]
    out["chamber"] = "AIDA" if "AIDA" in head else "NAUA"
    out["exp"] = int(head.split("_")[-1])

    def after(label):
        for i, l in enumerate(lines):
            if l.startswith(label):
                return lines[i + 1]
        raise KeyError(label)

    num = lambda s: [float(v) for v in s.replace(",", " ").split()]
    out["t_rel"] = num(after("Measured at time"))[0]
    out["density"] = num(after("Particle density"))[0]
    out["shape"] = num(after("Dynamic shape factor"))[0]
    out["N_cpc"] = num(after("CPC aerosol number"))[0]
    out["N"] = num(after("SMPS/APS aerosol number concentration (cm^-3) between"))[0]
    out["S"] = num(after("SMPS/APS aerosol surface area concentration"))[0]   # um2 cm-3
    out["M"] = num(after("SMPS/APS aerosol mass concentration"))[0]           # ug m-3
    out["N_05"] = num(after("SMPS/APS aerosol number concentration of particles larger"))[0]
    for key, lab in (("nmode", "Number mode 1"), ("smode", "Surface mode 1"), ("mmode", "Mass mode 1")):
        a, cmd, sig = num(after(lab))
        out[f"{key}_amp"], out[f"{key}_cmd"], out[f"{key}_sigma"] = a, cmd, sig
    # size distributions
    sd = []
    section = None
    for l in lines:
        if l.startswith("SMPS size distribution"):
            section = "SMPS"; continue
        if l.startswith("APS size distribution"):
            section = "APS"; continue
        if section and l:
            try:
                v = num(l)
            except ValueError:
                section = None
                continue
            if len(v) == 4:
                sd.append((section, *v))
    out["sd"] = pd.DataFrame(sd, columns=["inst", "d_um", "dNdlogd", "dSdlogd", "dMdlogd"])
    return out


def merged_sd(sd: pd.DataFrame, d_switch=0.65) -> pd.DataFrame:
    """Single SMPS (d < d_switch) + APS (d >= d_switch) distribution.

    The lowest APS channel (counting artefact) and empty SMPS channels at the
    top of its range are dropped.
    """
    smps = sd[(sd.inst == "SMPS") & (sd.d_um > 0.01) & (sd.d_um < d_switch) & (sd.dSdlogd > 0)]
    aps = sd[(sd.inst == "APS") & (sd.d_um >= d_switch)]
    return pd.concat([smps, aps]).sort_values("d_um").reset_index(drop=True)


def load_aerosol() -> tuple[pd.DataFrame, dict]:
    """All blind-test size-distribution fits for NAUA 22-25 and AIDA 17-20."""
    rows, sds = [], {}
    for p in sorted((RAW / "KIT_AIDA_Aerosol" / "updated").glob("FIN02_*_nsm-fit_*.csv")):
        r = read_sdfit(p)
        sds[(r["chamber"], r["exp"], r["t_rel"])] = r.pop("sd")
        rows.append(r)
    df = pd.DataFrame(rows).sort_values(["chamber", "exp", "t_rel"]).reset_index(drop=True)
    return df, sds
