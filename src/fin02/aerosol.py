"""Aerosol surface area / mass in NAUA and AIDA, interpolated in time.

The KIT size-distribution fits (SMPS + APS, volume-equivalent diameters) give
total number N (cm-3), surface S (um2 cm-3) and mass M (ug m-3) at discrete
times relative to each experiment's reference time.  NAUA concentrations
decay roughly exponentially (sedimentation, wall loss, sampling), so values
are interpolated linearly in log space.
"""
from __future__ import annotations

import numpy as np
import pandas as pd

from .config import samples
from .readers import load_aerosol

# NAUA reference times (local) for the aerosol experiments (Experimentliste)
NAUA_TREF = {22: "07:30:00", 23: "11:40:00", 24: "07:48:00", 25: "11:30:00"}


def hms(s: str) -> float:
    h, m, sec = (int(v) for v in s.split(":"))
    return h * 3600 + m * 60 + sec


def _open_naua_experiments(exps=(9, 20)) -> pd.DataFrame:
    """NAUA size-distribution summary for the open SDAr01 experiments (9, 20)."""
    from .config import RAW
    x = pd.read_excel(RAW / "KIT_AIDA_Aerosol" / "FIN02_1-21_NAUA_sd-fit.xlsx")
    x = x[x.expnum.isin(exps)].copy()
    tref = pd.to_datetime(x.tref)
    t0 = tref.dt.hour * 3600 + tref.dt.minute * 60 + tref.dt.second
    return pd.DataFrame({
        "file": "FIN02_1-21_NAUA_sd-fit.xlsx", "chamber": "NAUA", "exp": x.expnum.astype(int),
        "t_rel": x.sd_trel.astype(float), "density": x.density, "shape": x.shapefactor,
        "N_cpc": x.cn_cpc, "N": x.nae, "S": x.sae, "M": x.mae, "N_05": x.nae_05,
        "smode_cmd": x.ae_sm1_d, "smode_sigma": x.ae_sm1_s,
        "t_abs": x.sd_trel.astype(float) + t0.to_numpy(),
    })


def aerosol_table() -> pd.DataFrame:
    """Size-distribution summary with absolute time (s of day, local).

    Units in output:  N [m-3], S [m2 m-3], M [kg m-3] at chamber conditions.
    """
    df, _ = load_aerosol()
    smp = samples()["samples"]
    aida_tref = {int(k[4:]): hms(v["tref"]) for k, v in smp.items() if k.startswith("AIDA")}
    tref = [hms(NAUA_TREF[e]) if c == "NAUA" else aida_tref[e] for c, e in zip(df.chamber, df.exp)]
    df["t_abs"] = df["t_rel"] + np.array(tref)
    df = pd.concat([df, _open_naua_experiments()], ignore_index=True)
    df["N_m3"] = df["N"] * 1e6
    df["S_m2m3"] = df["S"] * 1e-12 * 1e6
    df["M_kgm3"] = df["M"] * 1e-9
    df["day"] = df.exp.map({17: "2015-03-24", 18: "2015-03-24", 22: "2015-03-24", 23: "2015-03-24",
                            19: "2015-03-25", 20: "2015-03-25", 24: "2015-03-25", 25: "2015-03-25",
                            9: "2015-03-17"})
    df.loc[(df.chamber == "NAUA") & (df.exp == 20), "day"] = "2015-03-23"
    # flag clearly unrepresentative fits (e.g. AIDA19 at -9852 s, before the
    # chamber was well mixed: S is half of all other fits of that experiment)
    med = df.groupby(["chamber", "exp"])["S"].transform("median")
    df["valid"] = ~((df.chamber == "AIDA") & (df.S < 0.6 * med))
    return df


def _interp_log(t, tt, yy):
    tt = np.asarray(tt, float)
    yy = np.asarray(yy, float)
    o = np.argsort(tt)
    return np.exp(np.interp(t, tt[o], np.log(yy[o])))


def naua_at(times_s, exps, day=None, table=None) -> pd.DataFrame:
    """N, S, M in NAUA at absolute times for a fill spanning ``exps``."""
    tab = aerosol_table() if table is None else table
    sub = tab[(tab.chamber == "NAUA") & tab.exp.isin(exps) & tab.valid]
    t = np.asarray(times_s, float)
    out = {"t": t}
    for c in ("N_m3", "S_m2m3", "M_kgm3"):
        out[c] = _interp_log(t, sub.t_abs, sub[c])
    # extrapolation flag
    out["extrap"] = (t < sub.t_abs.min() - 600) | (t > sub.t_abs.max() + 1800)
    return pd.DataFrame(out)


def aida_at(times_s, exp, table=None) -> pd.DataFrame:
    tab = aerosol_table() if table is None else table
    sub = tab[(tab.chamber == "AIDA") & (tab.exp == exp) & tab.valid]
    t = np.asarray(times_s, float)
    out = {"t": t}
    for c in ("N_m3", "S_m2m3", "M_kgm3"):
        out[c] = _interp_log(t, sub.t_abs, sub[c])
    out["extrap"] = (t < sub.t_abs.min() - 1800) | (t > sub.t_abs.max() + 600)
    return pd.DataFrame(out)


def aida_pre_expansion(exp, table=None) -> pd.Series:
    """Last valid size distribution before the expansion of AIDA ``exp``."""
    tab = aerosol_table() if table is None else table
    sub = tab[(tab.chamber == "AIDA") & (tab.exp == exp) & tab.valid].sort_values("t_rel")
    return sub.iloc[-1]


def impinger_aerosol(sample: str, table=None, dt=30.0) -> dict:
    """Time-averaged NAUA aerosol over the impinger sampling windows.

    Returns mean and standard deviation of S and M (weighted by sampled air,
    i.e. a plain time average because both impingers ran at 12.5 L/min).
    """
    spec = samples()["samples"][sample]
    exp = int(sample[4:])
    t = np.concatenate([np.arange(hms(a), hms(b), dt) for a, b in spec["windows"]])
    a = naua_at(t, [exp], table=table)
    return {
        "S_mean": a.S_m2m3.mean(), "S_std": a.S_m2m3.std(),
        "M_mean": a.M_kgm3.mean(), "M_std": a.M_kgm3.std(),
        "N_mean": a.N_m3.mean(),
        "S_min": a.S_m2m3.min(), "S_max": a.S_m2m3.max(),
        "M_min": a.M_kgm3.min(), "M_max": a.M_kgm3.max(),
        "t0": t.min(), "t1": t.max(),
    }
