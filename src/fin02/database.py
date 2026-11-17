"""Build (and cache) the harmonised FIN-02 blind-test database.

``build()`` reads every submission, applies the common conversions and writes
tidy CSV files to ``data/processed``:

drop_freezing.csv  immersion-freezing spectra (impinger, bulk, filter, blank)
online.csv         CFDC and filter (deposition/condensation) measurements
aida.csv           AIDA expansion results
aerosol.csv        NAUA / AIDA size-distribution summary
"""
from __future__ import annotations

import pandas as pd

from . import aerosol as aer
from . import ns
from .config import PROCESSED, instruments
from .readers import load_all

FILES = {k: PROCESSED / f"{k}.csv" for k in ("drop_freezing", "online", "aida", "aerosol")}


def build(verbose=True) -> dict[str, pd.DataFrame]:
    tab = aer.aerosol_table()
    drop = pd.concat([load_all("drop"), load_all("drop_filter")], ignore_index=True)
    drop = ns.drop_freezing_ns(drop, tab)
    online = pd.concat([load_all("cfdc"), load_all("filter")], ignore_index=True)
    kinds = {i: s["kind"] for i, s in instruments().items()}
    online = ns.online_ns(online, tab)
    online["kind"] = online.instrument.map(kinds)
    # operator-supplied water-breakthrough limits for files without breakthrough flags
    from .config import samples as _samples
    from .analysis import nominal_temperature as _tnom
    lim = _samples().get("breakthrough_limits") or {}
    if lim:
        tn = _tnom(online.T_K)
        for inst, by_t in lim.items():
            for Tn, smax in by_t.items():
                m = (online.instrument == inst) & (tn == float(Tn)) & (online.SSw > float(smax))
                online.loc[m, "breakthrough"] = True
    aida = ns.aida_ns(load_all("aida"), tab)
    out = {"drop_freezing": drop, "online": online, "aida": aida, "aerosol": tab}
    for k, df in out.items():
        df.to_csv(FILES[k], index=False)
        if verbose:
            print(f"wrote {FILES[k].relative_to(PROCESSED.parent.parent)}  ({len(df)} rows)")
    return out


def load(rebuild=False) -> dict[str, pd.DataFrame]:
    if rebuild or not all(p.exists() for p in FILES.values()):
        return build(verbose=False)
    return {k: pd.read_csv(p, low_memory=False) for k, p in FILES.items()}
