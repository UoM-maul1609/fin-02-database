"""Statistical analyses of the FIN-02 blind intercomparison.

All spread / agreement statistics are computed in log10 space on spectra that
have first been reduced to one value per instrument per 1-K temperature bin,
so instruments that report many points (e.g. BINARY, ~900 points per sample)
carry the same weight as instruments that report a handful.
"""
from __future__ import annotations

import numpy as np
import pandas as pd
from scipy import optimize, stats

BLIND_DROP = ["NAUA22", "NAUA24", "M1", "M2"]


# --------------------------------------------------------------------------
# binning and ensemble statistics
# --------------------------------------------------------------------------

def bin_spectra(df, value="ns_bet", width=1.0, by=("instrument", "sample")):
    """One geometric-mean value per instrument, sample and temperature bin."""
    d = df[np.isfinite(df[value]) & (df[value] > 0)].copy()
    d["Tbin"] = np.round(d["T_K"] / width) * width
    d["lv"] = np.log10(d[value])
    keys = list(by) + ["Tbin"]
    out = d.groupby(keys).agg(lv=("lv", "mean"), lv_sd=("lv", "std"), n=("lv", "size")).reset_index()
    out[value] = 10 ** out["lv"]
    for c in ("dust", "prep"):
        if c in d:
            out = out.merge(d[list(by) + [c]].drop_duplicates(), on=list(by), how="left")
    return out


def ensemble(binned, min_inst=3, group="sample"):
    """Median and spread across instruments in each temperature bin.

    Also returns, for every instrument, its leave-one-out deviation
    (instrument minus median of the *other* instruments) in log10 units.
    """
    rows, devs = [], []
    for (g, T), b in binned.groupby([group, "Tbin"]):
        if b.instrument.nunique() < min_inst:
            continue
        lv = b.lv.to_numpy()
        rows.append({group: g, "Tbin": T, "n_inst": len(lv), "median": np.median(lv),
                     "q25": np.percentile(lv, 25), "q75": np.percentile(lv, 75),
                     "sd": np.std(lv, ddof=1), "range": lv.max() - lv.min(),
                     "mad": stats.median_abs_deviation(lv, scale="normal")})
        for i, (inst, v) in enumerate(zip(b.instrument, lv)):
            others = np.delete(lv, i)
            devs.append({group: g, "Tbin": T, "instrument": inst, "dev": v - np.median(others)})
    return pd.DataFrame(rows), pd.DataFrame(devs)


def local_slope(ens, group="sample"):
    """d(log10 y)/dT of the ensemble median (central differences, smoothed)."""
    out = []
    for g, e in ens.groupby(group):
        e = e.sort_values("Tbin").copy()
        s = np.gradient(e["median"].to_numpy(), e["Tbin"].to_numpy())
        e["slope"] = pd.Series(s).rolling(3, center=True, min_periods=1).mean().to_numpy()
        out.append(e)
    return pd.concat(out)


def temperature_equivalent(devs, ens, group="sample"):
    """Express each log10 deviation as an equivalent temperature shift (K)."""
    sl = local_slope(ens, group)[[group, "Tbin", "slope"]]
    d = devs.merge(sl, on=[group, "Tbin"])
    d["dT"] = d["dev"] / np.abs(d["slope"]).clip(lower=0.05)
    return d


def instrument_summary(devs_T, group="sample"):
    """Median bias and scatter of each instrument relative to the others."""
    rows = []
    for (g, inst), d in devs_T.groupby([group, "instrument"]):
        rows.append({group: g, "instrument": inst, "n_bins": len(d),
                     "T_min": d.Tbin.min(), "T_max": d.Tbin.max(),
                     "bias_log10": d.dev.median(), "abs_dev_log10": d.dev.abs().median(),
                     "bias_dT": d.dT.median(), "within_factor10": (d.dev.abs() < 1).mean()})
    return pd.DataFrame(rows)


def interp_ensemble(ens, sample, T):
    e = ens[ens["sample"] == sample].sort_values("Tbin")
    return np.interp(T, e.Tbin, e["median"], left=np.nan, right=np.nan)


# --------------------------------------------------------------------------
# fits
# --------------------------------------------------------------------------

def fit_loglinear(T, ns):
    """ln(ns) = a + b T, ordinary least squares on binned data."""
    T = np.asarray(T, float)
    y = np.log(np.asarray(ns, float))
    res = stats.linregress(T, y)
    return {"a": res.intercept, "b": res.slope, "a_se": res.intercept_stderr,
            "b_se": res.stderr, "r2": res.rvalue ** 2, "n": len(T),
            "rmse_log10": np.sqrt(np.mean((y - (res.intercept + res.slope * T)) ** 2)) / np.log(10)}


T0 = 273.15   # reference temperature of the Niemand-type form


def fit_ns_exp(T, lv, Tref=T0):
    """n_s = exp[a + b (T - Tref)] fitted to log10 n_s by least squares.

    Also returns log10 n_s at 250 K, which is much less correlated with b than a.
    """
    T = np.asarray(T, float)
    y = np.asarray(lv, float) * np.log(10)
    X = np.c_[np.ones_like(T), T - Tref]
    beta, res, *_ = np.linalg.lstsq(X, y, rcond=None)
    r = y - X @ beta
    dof = max(len(T) - 2, 1)
    cov = np.linalg.inv(X.T @ X) * (r @ r) / dof
    a, b = beta
    g = np.array([1.0, 250.0 - Tref])
    return {"a": a, "b": b, "a_se": np.sqrt(cov[0, 0]), "b_se": np.sqrt(cov[1, 1]),
            "log10ns250": (a + b * (250 - Tref)) / np.log(10),
            "log10ns250_se": np.sqrt(g @ cov @ g) / np.log(10),
            "rmse_log10": np.sqrt(np.mean(r ** 2)) / np.log(10), "n": len(T),
            "T_min": T.min(), "T_max": T.max()}


def fit_ns_hinge(T, lv, grid=np.arange(241.0, 264.01, 0.25)):
    """Continuous two-segment fit of ln n_s with a fitted break temperature.

    ln n_s = c + b_cold min(T - T_b, 0) + b_warm max(T - T_b, 0)
    """
    T = np.asarray(T, float)
    y = np.asarray(lv, float) * np.log(10)
    best = None
    for Tb in grid:
        if (T < Tb).sum() < 3 or (T > Tb).sum() < 3:
            continue
        X = np.c_[np.ones_like(T), np.minimum(T - Tb, 0), np.maximum(T - Tb, 0)]
        beta, *_ = np.linalg.lstsq(X, y, rcond=None)
        rss = float(np.sum((y - X @ beta) ** 2))
        if best is None or rss < best[0]:
            best = (rss, Tb, beta)
    rss, Tb, (c, bc, bw) = best
    n = len(T)
    return {"T_break": Tb, "log10ns_break": c / np.log(10), "b_cold": bc, "b_warm": bw,
            "rss": rss, "n": n, "aic": n * np.log(rss / n) + 2 * 4,
            "rmse_log10": np.sqrt(rss / n) / np.log(10)}


def hinge_eval(T, p):
    T = np.asarray(T, float)
    return (p["log10ns_break"] * np.log(10) + p["b_cold"] * np.minimum(T - p["T_break"], 0)
            + p["b_warm"] * np.maximum(T - p["T_break"], 0))


def bootstrap_fits(binned, n_boot=1000, seed=3, hinge=True):
    """Bootstrap (instruments resampled) of the exponential and hinge fits."""
    rng = np.random.default_rng(seed)
    insts = binned.instrument.unique()
    out = []
    for k in range(n_boot):
        pick = rng.choice(insts, len(insts))
        b = pd.concat([binned[binned.instrument == s] for s in pick])
        if b.Tbin.nunique() < 4:
            continue
        r = {f"exp_{k2}": v for k2, v in fit_ns_exp(b.Tbin, b.lv).items()}
        if hinge:
            try:
                r.update({f"hinge_{k2}": v for k2, v in fit_ns_hinge(b.Tbin, b.lv).items()})
            except TypeError:
                pass
        out.append(r)
    return pd.DataFrame(out)


def two_pop(T, p, f1=1.0, f2=1.0):
    a, b, c, d = p
    return np.logaddexp(np.log(f1) + a + b * T, np.log(f2) + c + d * T)


def _two_pop_resid(theta, Tb, yb, Ti, yi):
    a, b, c, d, lf1, lf2 = theta
    rb = two_pop(Tb, (a, b, c, d)) - yb
    ri = two_pop(Ti, (a, b, c, d), np.exp(lf1), np.exp(lf2)) - yi
    return np.r_[rb, ri]


def fit_two_population(bulk, imp, n_start=40, seed=0):
    """Joint fit of the two-population model (Connolly et al., 2020 draft).

    bulk:      ns = exp(a + bT) + exp(c + dT)
    impinger:  ns = f1 exp(a + bT) + f2 exp(c + dT)

    ``bulk`` and ``imp`` are DataFrames with columns Tbin and lv (log10 ns).
    Population 1 is defined as the shallower spectrum (|b| < |d|).  Returns
    the best fit from a multi-start Levenberg-Marquardt search.
    """
    Tb, yb = bulk.Tbin.to_numpy(), bulk.lv.to_numpy() * np.log(10)
    Ti, yi = imp.Tbin.to_numpy(), imp.lv.to_numpy() * np.log(10)
    rng = np.random.default_rng(seed)
    best = None
    T0 = 250.0
    for k in range(n_start):
        b = -rng.uniform(0.15, 0.45)
        d = -rng.uniform(0.6, 1.4)
        a = rng.uniform(10, 18) - b * T0
        c = rng.uniform(10, 18) - d * T0
        x0 = [a, b, c, d, rng.normal(0, 1), rng.normal(0, 1)]
        try:
            r = optimize.least_squares(_two_pop_resid, x0, args=(Tb, yb, Ti, yi), method="trf",
                                       bounds=([-np.inf, -3, -np.inf, -3, -12, -12],
                                               [np.inf, 0, np.inf, 0, 12, 12]),
                                       max_nfev=20000)
        except Exception:
            continue
        if best is None or r.cost < best.cost:
            best = r
    a, b, c, d, lf1, lf2 = best.x
    if abs(b) > abs(d):     # enforce population labelling
        a, b, c, d, lf1, lf2 = c, d, a, b, lf2, lf1
    n = len(Tb) + len(Ti)
    rss = 2 * best.cost
    return {"a": a, "b": b, "c": c, "d": d, "f1": np.exp(lf1), "f2": np.exp(lf2),
            "rss": rss, "n": n, "k": 6, "aic": n * np.log(rss / n) + 2 * 6,
            "rmse_log10": np.sqrt(rss / n) / np.log(10)}


def fit_scaled_null(bulk, imp):
    """Null model: impinger spectrum = k x bulk spectrum, bulk log-cubic in T."""
    Tb, yb = bulk.Tbin.to_numpy(), bulk.lv.to_numpy() * np.log(10)
    Ti, yi = imp.Tbin.to_numpy(), imp.lv.to_numpy() * np.log(10)

    def resid(th):
        p = th[:4]
        return np.r_[np.polyval(p, Tb - 250) - yb, np.polyval(p, Ti - 250) + th[4] - yi]

    r = optimize.least_squares(resid, [0, 0, -0.5, 15, 0])
    n = len(Tb) + len(Ti)
    rss = 2 * r.cost
    return {"k": float(np.exp(r.x[4])), "rss": rss, "n": n, "npar": 5,
            "aic": n * np.log(rss / n) + 2 * 5, "rmse_log10": np.sqrt(rss / n) / np.log(10)}


def bootstrap_two_population(bulk, imp, n_boot=300, seed=1):
    """Resample *instruments* (with replacement) and refit."""
    rng = np.random.default_rng(seed)
    insts_b = bulk.instrument.unique()
    insts_i = imp.instrument.unique()
    out = []
    for k in range(n_boot):
        sb = rng.choice(insts_b, len(insts_b))
        si = rng.choice(insts_i, len(insts_i))
        B = pd.concat([bulk[bulk.instrument == s] for s in sb])
        I = pd.concat([imp[imp.instrument == s] for s in si])
        try:
            out.append(fit_two_population(B, I, n_start=12, seed=k))
        except Exception:
            pass
    return pd.DataFrame(out)


# --------------------------------------------------------------------------
# CFDC analysis
# --------------------------------------------------------------------------

def nominal_temperature(T, nominal=(245.0, 248.0, 253.0), tol=1.6):
    T = np.asarray(T, float)
    nom = np.asarray(nominal)
    idx = np.argmin(np.abs(T[:, None] - nom[None, :]), axis=1)
    out = nom[idx]
    out[np.abs(T - out) > tol] = np.nan
    return out


def cfdc_scan_bins(on, value="ns_bet", width=2.0, lo=-30, hi=20):
    """Median n_s per SSw bin for each instrument / sample / nominal T."""
    d = on[np.isfinite(on.Tnom) & np.isfinite(on[value])].copy()
    edges = np.arange(lo, hi + width, width)
    d["SSwbin"] = pd.cut(d.SSw, edges, labels=0.5 * (edges[1:] + edges[:-1])).astype(float)
    d = d[d[value] > 0]
    d["lv"] = np.log10(d[value])
    g = d.groupby(["instrument", "sample", "dust", "chamber", "Tnom", "SSwbin", "breakthrough"])
    out = g.agg(lv=("lv", "median"), q25=("lv", lambda x: np.percentile(x, 25)),
                q75=("lv", lambda x: np.percentile(x, 75)), n=("lv", "size"),
                SSw=("SSw", "mean"), T_K=("T_K", "mean")).reset_index()
    return out


def cfdc_immersion_values(on, window=(4.0, 7.0), value="ns_bet"):
    """INP / n_s at RHw ~ 105-106 % (below breakthrough) per instrument run.

    If an instrument has no data inside the window, the highest-SSw data
    (>= 0 % SSw, below breakthrough) are used instead and flagged.
    """
    from .config import samples as _samples
    over = _samples().get("cfdc_window_overrides", []) or []
    rows = []
    d = on[np.isfinite(on.Tnom) & ~on.breakthrough.astype(bool)]
    for (inst, s, Tn), g in d.groupby(["instrument", "sample", "Tnom"]):
        g = g[np.isfinite(g[value])]
        win = window
        for o in over:
            if o["instrument"] == inst and o["dust"] == g.dust.iloc[0] and float(o["Tnom"]) == Tn:
                win = tuple(o["window"])
        w = g[(g.SSw >= win[0]) & (g.SSw <= win[1])]
        flag = "window"
        if len(w) == 0:
            w = g[g.SSw >= 0]
            if len(w) == 0:
                continue
            w = w[w.SSw >= w.SSw.max() - 1.0]
            flag = "max_below_breakthrough"
        v = w[value]
        pos = v[v > 0]
        if len(pos) == 0:
            continue
        rows.append({"instrument": inst, "sample": s, "dust": g.dust.iloc[0],
                     "chamber": g.chamber.iloc[0], "Tnom": Tn, "T_K": w.T_K.mean(),
                     "SSw": w.SSw.mean(), "n": len(w), "flag": flag,
                     "ns": 10 ** np.median(np.log10(pos)),
                     "ns_q25": 10 ** np.percentile(np.log10(pos), 25),
                     "ns_q75": 10 ** np.percentile(np.log10(pos), 75),
                     "inp": 10 ** np.median(np.log10(w.inp[w.inp > 0])) if (w.inp > 0).any() else np.nan,
                     "frac_zero": float((v <= 0).mean())})
    return pd.DataFrame(rows)
