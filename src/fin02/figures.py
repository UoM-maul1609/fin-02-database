"""Figures and tables for the FIN-02 blind-intercomparison paper."""
from __future__ import annotations

import json

import matplotlib.pyplot as plt
import matplotlib.patheffects as pe
import matplotlib.colors as mcolors
import numpy as np
import pandas as pd

from . import aerosol as aer
from . import analysis as A
from . import linelosses as LL
from . import plotting as P
from .config import TABLES, samples, instruments
from .readers import load_aerosol, merged_sd

DUSTS = ("ATD", "ASD")
IMP = {"ATD": "NAUA22", "ASD": "NAUA24"}
BULK = {"ATD": "M2", "ASD": "M1"}
NAUA_ONLINE = {"ATD": "NAUA23", "ASD": "NAUA25"}
AIDA_EXP = {"ATD": ("AIDA17", "AIDA20"), "ASD": ("AIDA18", "AIDA19")}
TWO_POP_TMIN = 245.0
RESULTS: dict = {}


def niemand2012(T):
    """Niemand et al. (2012) desert-dust immersion n_s (geometric, m-2), 237-261 K."""
    return np.exp(-0.517 * (T - 273.15) + 8.934)


def ullrich2017(T):
    """Ullrich et al. (2017) desert-dust immersion n_s (geometric, m-2), 237-261 K."""
    return np.exp(150.577 - 0.517 * T)


def _fmt(x, nd=2):
    if not np.isfinite(x):
        return "--"
    e = int(np.floor(np.log10(abs(x))))
    m = x / 10 ** e
    return f"${m:.{nd - 1}f}\\times10^{{{e}}}$"


def _legend_handles(insts, ms=5):
    return [plt.Line2D([], [], ls="none", marker=P.marker(i), color=P.color(i), ms=ms,
                       label=P.label(i)) for i in insts]


# =============================================================================
# Figure 1: experiment timeline with NAUA / AIDA aerosol surface
# =============================================================================

def fig_timeline(D):
    tab = D["aerosol"]
    on = D["online"]
    smp = samples()["samples"]
    insts = [i for i, sp in instruments().items() if sp["kind"] in ("cfdc", "filter")]
    fig = plt.figure(figsize=(7.2, 7.3))
    gs = fig.add_gridspec(5, 1, height_ratios=[1.5, 1, 0.22, 1.5, 1], hspace=0.12)
    days = {"2015-03-24": ("Arizona Test Dust", ["NAUA22", "NAUA23", "AIDA17", "AIDA18"], "AIDA18 expansion\n(other dust: ASD)"),
            "2015-03-25": ("Argentinian soil dust", ["NAUA24", "NAUA25", "AIDA19", "AIDA20"], "AIDA20 expansion\n(other dust: ATD)")}
    for k, (day, (title, ss, other)) in enumerate(days.items()):
        ax = fig.add_subplot(gs[3 * k])
        axl = fig.add_subplot(gs[3 * k + 1], sharex=ax)
        t = tab[(tab.day == day) & tab.valid]
        for ch, col, mk in (("NAUA", P.CAT[1], "o"), ("AIDA", P.CAT[0], "s")):
            first = True
            for exp, g in t[t.chamber == ch].groupby("exp"):
                ax.plot(g.t_abs / 3600, g.S_m2m3 * 1e3, mk + "-", color=col, ms=3.5, lw=1.2,
                        label=f"{ch} aerosol surface" if first else None)
                first = False
        for a, b in smp[ss[0]]["windows"][:4]:
            for axx in (ax, axl):
                axx.axvspan(aer.hms(a) / 3600, aer.hms(b) / 3600, color=P.CAT[7], alpha=0.08, lw=0)
        for s in ss[2:]:
            tr = aer.hms(smp[s]["tref"]) / 3600
            for axx in (ax, axl):
                axx.axvline(tr, color=P.INK, lw=0.8, ls=":")
            lab = f"{s}\nexpansion" if s == ss[2] else other
            ax.text(tr - 0.08, 0.95, lab, fontsize=6.3, ha="right", va="top",
                    color=P.INK2, transform=ax.get_xaxis_transform())
        ax.set_yscale("log")
        ax.set_ylabel("Surface\n(10$^{-3}$ m$^2$ m$^{-3}$)")
        ax.set_title(f"{day}: {title}", loc="left")
        hh, _ = ax.get_legend_handles_labels()
        hh.append(plt.Line2D([], [], color=P.INK, lw=0.8, ls=":", label="start of AIDA expansion"))
        hh.append(plt.Rectangle((0, 0), 1, 1, color=P.CAT[7], alpha=0.15, lw=0, label="impinger sampling"))
        ax.legend(handles=hh, loc="upper right", fontsize=6.3, bbox_to_anchor=(1.0, 0.78))
        plt.setp(ax.get_xticklabels(), visible=False)
        P.panel_letter(ax, "ab"[k])
        for j, inst in enumerate(insts):
            g = on[(on.instrument == inst) & on["sample"].isin(ss)]
            axl.plot(g.time_s / 3600, np.full(len(g), j), "|", color=P.color(inst), ms=5, mew=0.9)
        axl.set_yticks(range(len(insts)))
        axl.set_yticklabels([P.label(i) for i in insts], fontsize=6)
        axl.set_ylim(len(insts) - 0.4, -0.6)
        axl.grid(axis="y", visible=False)
        axl.set_xlim(6.0, 20.0)
        if k == 0:
            plt.setp(axl.get_xticklabels(), visible=False)
    axl.set_xlabel("Local time (h)")
    return P.save(fig, "fig01_timeline")


# =============================================================================
# Figure 2: size distributions
# =============================================================================

def fig_size_distributions(D):
    _, sds = load_aerosol()
    tab = D["aerosol"]
    fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.0), sharey=True)
    rows = []
    for ax, dust in zip(axs, DUSTS):
        sets = [("NAUA", int(IMP[dust][4:]), "NAUA (impinger period)", P.CAT[1], "-"),
                ("NAUA", int(NAUA_ONLINE[dust][4:]), "NAUA (CFDC period)", P.CAT[3], "--")]
        for s in AIDA_EXP[dust]:
            sets.append(("AIDA", int(s[4:]), f"AIDA{s[4:]} (pre-expansion)", P.CAT[0] if s in ("AIDA17", "AIDA19") else P.CAT[6], "-"))
        for ch, exp, lab, col, ls in sets:
            keys = [k for k in sds if k[0] == ch and k[1] == exp]
            vt = tab[(tab.chamber == ch) & (tab.exp == exp) & tab.valid]
            keys = [k for k in keys if k[2] in set(vt.t_rel)]
            if ch == "AIDA":
                keys = [max(keys, key=lambda k: k[2])]
            grid = np.logspace(np.log10(0.05), np.log10(10), 90)
            arr = []
            for k in keys:
                sd = merged_sd(sds[k]).groupby("d_um").dSdlogd.mean()
                arr.append(np.interp(np.log10(grid), np.log10(sd.index.values), sd.values,
                                     left=0, right=0))
            M = pd.Series(np.mean(arr, axis=0), index=grid)
            M = M.rolling(5, center=True, min_periods=1).mean()
            norm = np.trapezoid(M.values, np.log10(M.index.values))
            ax.plot(M.index, M.values / norm, ls, color=col, lw=1.5, label=lab)
            v = vt if ch == "NAUA" else vt.sort_values("t_rel").iloc[[-1]]
            rows.append({"dust": dust, "chamber": ch, "exp": exp, "N_cm3": v.N.mean(),
                         "S_um2cm3": v.S.mean(), "M_ugm3": v.M.mean(),
                         "S_mode_um": v.smode_cmd.where(v.smode_cmd > 0.05).median(),
                         "sigma_g": v.smode_sigma.where(v.smode_cmd > 0.05).median(),
                         "ssa_geo_m2g": (v.S_m2m3 / v.M_kgm3).mean() / 1000})
        ax.set_xscale("log")
        ax.set_xlim(0.03, 15)
        ax.set_xlabel("Volume-equivalent diameter (µm)")
        ax.set_title(P.DUST_LABEL[dust], loc="left")
    axs[0].set_ylabel("Normalised dS/dlog$_{10}$D")
    for i, ax in enumerate(axs):
        ax.legend(loc="upper left", fontsize=6.3)
        P.panel_letter(ax, "ab"[i])
    tab_out = pd.DataFrame(rows)
    tab_out.to_csv(TABLES / "aerosol_summary.csv", index=False)
    return P.save(fig, "fig02_size_distributions")


# =============================================================================
# Figure 3: drop-freezing spectra in their native units
# =============================================================================

def drop_blind(D):
    d = D["drop_freezing"]
    return d[d["sample"].isin(A.BLIND_DROP) & (d.instrument != "FRIDGE-filter")]


def fig_drop_spectra(D):
    d = drop_blind(D)
    fig, axs = plt.subplots(2, 2, figsize=(7.2, 6.2))
    panels = [("NAUA22", "inp_a", "INP per m$^3$ air"), ("NAUA24", "inp_a", "INP per m$^3$ air"),
              ("M2", "inp_w", "INP per L suspension"), ("M1", "inp_w", "INP per L suspension")]
    titles = {"NAUA22": "ATD: airborne dust, impinger sample (NAUA22)",
              "NAUA24": "ASD: airborne dust, impinger sample (NAUA24)",
              "M2": "ATD: suspension of weighed powder (M2)",
              "M1": "ASD: suspension of weighed powder (M1)"}
    insts = sorted(d.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    for k, (ax, (s, col, ylab)) in enumerate(zip(axs.flat, panels)):
        g = d[d["sample"] == s]
        b = A.bin_spectra(g, col)
        ens, _ = A.ensemble(b)
        ens = ens.sort_values("Tbin")
        ax.fill_between(ens.Tbin, 10 ** ens.q25, 10 ** ens.q75, color=P.GRID, lw=0, zorder=0,
                        label="inter-quartile range")
        ax.plot(ens.Tbin, 10 ** ens["median"], color=P.INK, lw=1.4, zorder=4, label="ensemble median",
                path_effects=[pe.Stroke(linewidth=3.0, foreground="white"), pe.Normal()])
        for inst in insts:
            gi = g[g.instrument == inst]
            if gi.empty:
                continue
            dense = len(gi) > 100
            ms = 2.2 if dense else 3.8
            if not dense and col + "_lo" in gi and gi[col + "_lo"].notna().any():
                # sparse data sets: show each point's reported confidence interval
                lo = np.clip(gi[col] - gi[col + "_lo"], 0, None).fillna(0)
                hi = np.clip(gi[col + "_hi"] - gi[col], 0, None).fillna(0)
                ax.errorbar(gi.T_K, gi[col], yerr=[lo, hi], fmt="none", ecolor=P.color(inst),
                            elinewidth=0.6, capsize=0, alpha=0.7, zorder=2)
            ax.plot(gi.T_K, gi[col], P.marker(inst), color=P.color(inst), ms=ms, ls="none",
                    alpha=0.85 if dense else 1, mew=0, zorder=3)
        ax.set_yscale("log")
        ax.set_title(titles[s], loc="left", fontsize=8)
        ax.set_ylabel(ylab)
        ax.set_xlim(234, 274)
        P.panel_letter(ax, "abcd"[k])
    for ax in axs[1]:
        ax.set_xlabel("Temperature (K)")
    h = _legend_handles(insts) + [plt.Line2D([], [], color=P.INK, label="ensemble median"),
                                  plt.Rectangle((0, 0), 1, 1, color=P.GRID, label="inter-quartile range")]
    fig.legend(handles=h, loc="lower center", ncol=6, bbox_to_anchor=(0.5, -0.04))
    fig.tight_layout(rect=(0, 0.05, 1, 1))
    return P.save(fig, "fig03_drop_freezing_spectra")


# =============================================================================
# Figure 4: inter-instrument agreement statistics
# =============================================================================

def drop_agreement(D):
    d = drop_blind(D)
    frames = []
    for s in A.BLIND_DROP:
        col = "inp_a" if s.startswith("NAUA") else "inp_w"
        frames.append(A.bin_spectra(d[d["sample"] == s], col).rename(columns={col: "val"}))
    b = pd.concat(frames)
    ens, dev = A.ensemble(b)
    devT = A.temperature_equivalent(dev, ens)
    summ = A.instrument_summary(devT)
    return b, ens, devT, summ


def fig_agreement(D):
    """How far each instrument is from the others, sample by sample.

    Each line is one instrument: its INP concentration divided by the median
    of all *other* instruments in the same 1-K bin.  The grey bands mark
    agreement within a factor of 2 and of 10.  The top panel summarises the
    overall spread (standard deviation across instruments) for each sample.
    """
    b, ens, devT, summ = drop_agreement(D)
    fig = plt.figure(figsize=(7.2, 7.4))
    gs = fig.add_gridspec(3, 2, height_ratios=[0.8, 1, 1], hspace=0.42, wspace=0.08)
    ax0 = fig.add_subplot(gs[0, :])
    # colour = preparation (as in Figs 5 and 7), line style and marker = dust
    cols = {"NAUA22": P.PREP_COLOR["impinger"], "NAUA24": P.PREP_COLOR["impinger"],
            "M2": P.PREP_COLOR["bulk"], "M1": P.PREP_COLOR["bulk"]}
    lss = {"NAUA22": ("-", "o"), "M2": ("-", "o"), "NAUA24": ("--", "s"), "M1": ("--", "s")}
    labs = {"NAUA22": "ATD, impinger sample", "M2": "ATD, bulk suspension",
            "NAUA24": "ASD, impinger sample", "M1": "ASD, bulk suspension"}
    for s in ["NAUA22", "M2", "NAUA24", "M1"]:
        e = ens[ens["sample"] == s].sort_values("Tbin")
        ax0.plot(e.Tbin, 10 ** e.sd, lss[s][0], marker=lss[s][1], ms=3, color=cols[s],
                 mfc=cols[s] if lss[s][1] == "o" else "white", mew=0.9, label=labs[s])
    ax0.set_yscale("log")
    ax0.set_yticks([1, 2, 3, 5, 10])
    ax0.set_yticklabels(["1", "2", "3", "5", "10"])
    ax0.set_ylim(1, 16)
    ax0.set_ylabel("Typical spread between\ninstruments (factor)")
    ax0.set_xlabel("Temperature (K)")
    ax0.set_xlim(236, 270)
    ax0.legend(ncol=2, fontsize=6.5, loc="upper left")
    P.panel_letter(ax0, "a")
    insts = sorted(devT.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    ticks = np.log10([0.03, 0.1, 0.3, 1, 3, 10, 30])
    for k, s in enumerate(["NAUA22", "M2", "NAUA24", "M1"]):
        ax = fig.add_subplot(gs[1 + k // 2, k % 2])
        ax.axhspan(-1, 1, color=P.GRID, alpha=0.45, lw=0, zorder=0)
        ax.axhspan(-np.log10(2), np.log10(2), color=P.GRID, alpha=0.9, lw=0, zorder=0)
        ax.axhline(0, color=P.MUTED, lw=0.8)
        dd = devT[devT["sample"] == s]
        for inst in insts:
            g = dd[dd.instrument == inst].sort_values("Tbin")
            if g.empty:
                continue
            ax.plot(g.Tbin, g.dev.clip(-1.6, 1.6), "-", marker=P.marker(inst), color=P.color(inst),
                    ms=3, lw=1.0, mew=0)
        ax.set_ylim(-1.6, 1.6)
        ax.set_yticks(ticks)
        ax.set_yticklabels(["×0.03", "×0.1", "×0.3", "×1", "×3", "×10", "×30"] if k % 2 == 0 else [])
        ax.set_xlim(236, 270)
        ax.set_title(f"{labs[s]} ({s})", loc="left", fontsize=8)
        if k % 2 == 0:
            ax.set_ylabel("instrument ÷ median\nof the others")
        if k >= 2:
            ax.set_xlabel("Temperature (K)")
        else:
            ax.set_xticklabels([])
        P.panel_letter(ax, "bcde"[k])
    h = _legend_handles(insts, ms=4) + [plt.Rectangle((0, 0), 1, 1, color=P.GRID, label="within ×2 (dark), ×10 (light)")]
    fig.legend(handles=h, loc="lower center", ncol=5, bbox_to_anchor=(0.5, -0.03), fontsize=6.5)
    fig.tight_layout(rect=(0, 0.05, 1, 1))
    summ.to_csv(TABLES / "instrument_bias_drop_freezing.csv", index=False)
    ens.to_csv(TABLES / "ensemble_drop_freezing.csv", index=False)
    RESULTS["drop_spread"] = {
        s: {"median_sd_log10": float(ens[ens["sample"] == s].sd.median()),
            "max_sd_log10": float(ens[ens["sample"] == s].sd.max()),
            "median_range_log10": float(ens[ens["sample"] == s]["range"].median()),
            "frac_bins_within_factor10": float((devT[devT["sample"] == s].dev.abs() < 1).mean()),
            "frac_bins_within_factor2": float((devT[devT["sample"] == s].dev.abs() < np.log10(2)).mean()),
            "median_abs_dT_K": float(devT[devT["sample"] == s].dT.abs().median()),
            "T_range": [float(ens[ens["sample"] == s].Tbin.min()), float(ens[ens["sample"] == s].Tbin.max())]}
        for s in A.BLIND_DROP}
    return P.save(fig, "fig04_agreement")


# =============================================================================
# Figure 5: impinger versus bulk n_s and two-population model
# =============================================================================

def two_population_fits(D, n_boot=300):
    d = drop_blind(D)
    bb = A.bin_spectra(d, "ns_bet")
    out = {}
    for dust in DUSTS:
        B = bb[(bb["sample"] == BULK[dust]) & (bb.Tbin >= TWO_POP_TMIN)]
        I = bb[(bb["sample"] == IMP[dust]) & (bb.Tbin >= TWO_POP_TMIN)]
        f = A.fit_two_population(B, I)
        nul = A.fit_scaled_null(B, I)
        boot = A.bootstrap_two_population(B, I, n_boot=n_boot)
        lin_b = A.fit_loglinear(B.Tbin, 10 ** B.lv)
        lin_i = A.fit_loglinear(I.Tbin, 10 ** I.lv)
        out[dust] = {"fit": f, "null": nul, "boot": boot, "lin_bulk": lin_b, "lin_imp": lin_i,
                     "B": B, "I": I}
    return bb, out


def fig_impinger_vs_bulk(D, fits=None):
    bb, fits = fits if fits is not None else two_population_fits(D)
    fig = plt.figure(figsize=(7.2, 5.4))
    gs = fig.add_gridspec(2, 2, height_ratios=[1.35, 0.8], hspace=0.42, wspace=0.08)
    axs = [fig.add_subplot(gs[0, 0])]
    axs.append(fig.add_subplot(gs[0, 1], sharey=axs[0]))
    axr = fig.add_subplot(gs[1, :])
    T = np.linspace(TWO_POP_TMIN, 268, 200)
    rows = []
    for k, (ax, dust) in enumerate(zip(axs, DUSTS)):
        F = fits[dust]
        for s, prep in ((IMP[dust], "impinger"), (BULK[dust], "bulk")):
            g = bb[bb["sample"] == s]
            for inst, gi in g.groupby("instrument"):
                ax.plot(gi.Tbin, 10 ** gi.lv, P.marker(inst), color=P.PREP_COLOR[prep], ms=3.2,
                        ls="none", alpha=0.75, mew=0)
        f = F["fit"]
        p = (f["a"], f["b"], f["c"], f["d"])
        boot = F["boot"]
        for prep, (f1, f2) in (("bulk", (1, 1)), ("impinger", (f["f1"], f["f2"]))):
            y = np.exp(A.two_pop(T, p, f1, f2))
            curves = []
            for r in boot.itertuples():
                bf1, bf2 = (1, 1) if prep == "bulk" else (r.f1, r.f2)
                curves.append(A.two_pop(T, (r.a, r.b, r.c, r.d), bf1, bf2))
            curves = np.exp(np.array(curves))
            ax.fill_between(T, np.percentile(curves, 5, 0), np.percentile(curves, 95, 0),
                            color=P.PREP_COLOR[prep], alpha=0.15, lw=0)
            ax.plot(T, y, color=P.PREP_COLOR[prep], lw=1.8, label=f"{prep} (two-population fit)")
        # the individual populations
        ax.plot(T, np.exp(f["a"] + f["b"] * T), ":", color=P.INK2, lw=1, label="population 1 (shallow)")
        ax.plot(T, np.exp(f["c"] + f["d"] * T), "-.", color=P.INK2, lw=1, label="population 2 (steep)")
        ax.set_yscale("log")
        ax.set_ylim(1e1, 3e11)
        ax.set_xlim(236, 270)
        ax.set_xlabel("Temperature (K)")
        ax.set_title(P.DUST_LABEL[dust], loc="left")
        P.panel_letter(ax, "ab"[k])
        q = lambda c: np.percentile(boot[c], [5, 95])
        rows.append({"dust": dust, **{c: f[c] for c in ("a", "b", "c", "d", "f1", "f2")},
                     **{f"{c}_p05": q(c)[0] for c in ("b", "d", "f1", "f2")},
                     **{f"{c}_p95": q(c)[1] for c in ("b", "d", "f1", "f2")},
                     "rmse_log10": f["rmse_log10"], "aic": f["aic"],
                     "null_k": F["null"]["k"], "null_aic": F["null"]["aic"],
                     "null_rmse_log10": F["null"]["rmse_log10"], "n_bins": f["n"],
                     "frac_boot_f1_gt_f2": float((boot.f1 > boot.f2).mean())})
    axs[0].set_ylabel("$n_{s,\\mathrm{BET}}$ (m$^{-2}$)")
    axs[1].tick_params(labelleft=False)
    # (c) ratio impinger / bulk: data (1-K ensemble medians) and two-population model
    axr.axhline(0, color=P.MUTED, lw=0.8)
    for dust, ls, mk in (("ATD", "-", "o"), ("ASD", "--", "s")):
        ei, _ = A.ensemble(bb[bb["sample"] == IMP[dust]])
        eb, _ = A.ensemble(bb[bb["sample"] == BULK[dust]])
        m = ei.merge(eb, on="Tbin", suffixes=("_i", "_b")).sort_values("Tbin")
        axr.plot(m.Tbin, m.median_i - m.median_b, mk, color=P.INK2, ms=3.5, ls="none",
                 mfc=P.INK2 if dust == "ATD" else "white", mew=0.9)
        f = fits[dust]["fit"]
        p = (f["a"], f["b"], f["c"], f["d"])
        TT = np.linspace(TWO_POP_TMIN, 268, 100)
        rr = (A.two_pop(TT, p, f["f1"], f["f2"]) - A.two_pop(TT, p, 1, 1)) / np.log(10)
        axr.plot(TT, rr, ls, color=P.INK, lw=1.5, label=f"{dust}: two-population model")
        axr.plot([], [], mk, color=P.INK2, ms=3.5, mfc=P.INK2 if dust == "ATD" else "white",
                 label=f"{dust}: ensemble medians")
        k = fits[dust]["null"]["k"]
        axr.axhline(np.log10(k), color=P.INK2, lw=0.8, ls=ls, alpha=0.5)
    axr.set_yticks(np.log10([0.3, 1, 3, 10, 30, 100]))
    axr.set_yticklabels(["×0.3", "×1", "×3", "×10", "×30", "×100"])
    axr.set_ylim(np.log10(0.25), np.log10(120))
    axr.set_xlim(236, 270)
    axr.set_xlabel("Temperature (K)")
    axr.set_ylabel("impinger ÷ bulk\n$n_{s,\\mathrm{BET}}$")
    axr.legend(ncol=2, fontsize=6.3, loc="upper left")
    axr.text(0.995, 0.04, "thin lines: best single constant factor", transform=axr.transAxes,
             ha="right", fontsize=6.3, color=P.INK2)
    P.panel_letter(axr, "c")
    h = [plt.Line2D([], [], color=P.PREP_COLOR["impinger"], marker="o", lw=1.8, ms=3, label="impinger samples"),
         plt.Line2D([], [], color=P.PREP_COLOR["bulk"], marker="o", lw=1.8, ms=3, label="bulk suspensions"),
         plt.Line2D([], [], color=P.INK2, ls=":", label="population 1 (shallow)"),
         plt.Line2D([], [], color=P.INK2, ls="-.", label="population 2 (steep)")]
    axs[1].legend(handles=h, loc="upper right", fontsize=6.5)
    pd.DataFrame(rows).to_csv(TABLES / "two_population_fit.csv", index=False)
    RESULTS["two_population"] = rows
    return P.save(fig, "fig05_impinger_vs_bulk")


# =============================================================================
# CFDC figures
# =============================================================================

def online_prepared(D):
    on = D["online"].copy()
    on["Tnom"] = A.nominal_temperature(on.T_K)
    return on


def fig_cfdc_scans(D, value="ns_bet", name="fig06_cfdc_scans", chambers=("NAUA", "AIDA")):
    on = online_prepared(D)
    c = on[on.kind == "cfdc"]
    sb = A.cfdc_scan_bins(c, value=value)
    sb = sb[sb.chamber.isin(chambers)]
    Ts = [253.0, 248.0, 245.0]
    fig, axs = plt.subplots(3, 2, figsize=(7.2, 7.6), sharex=True)
    insts = sorted(sb.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    for j, dust in enumerate(DUSTS):
        for i, Tn in enumerate(Ts):
            ax = axs[i, j]
            g = sb[(sb.dust == dust) & (sb.Tnom == Tn)]
            for inst in insts:
                bt = g[(g.instrument == inst) & g.breakthrough.astype(bool)]
                if len(bt):
                    ax.plot(bt.SSwbin, 10 ** bt.lv, P.marker(inst), color=P.NEUTRAL_B, ms=2.2,
                            ls="none", alpha=0.6, mew=0, zorder=1)
                for ch, fill in (("NAUA", True), ("AIDA", False)):
                    gi = g[(g.instrument == inst) & (g.chamber == ch) & ~g.breakthrough.astype(bool)].groupby("SSwbin").agg(
                        lv=("lv", "median"), q25=("q25", "min"), q75=("q75", "max"),
                        bt=("breakthrough", "max")).reset_index()
                    if gi.empty:
                        continue
                    off = (insts.index(inst) - len(insts) / 2) * 0.12
                    x = gi.SSwbin + off
                    ax.vlines(x, 10 ** gi.q25, 10 ** gi.q75, color=P.color(inst), lw=0.6, alpha=0.7)
                    ax.plot(x, 10 ** gi.lv, P.marker(inst), color=P.color(inst),
                            mfc=P.color(inst) if fill else "white", ms=3.6, ls="none", mew=0.8)
            ax.axvline(0, color=P.MUTED, lw=0.8)
            lo, hi = samples()["cfdc_ssw_window"]
            ax.axvspan(lo, hi, color=P.GRID, alpha=0.6, lw=0, zorder=0)
            ax.set_yscale("log")
            ax.set_title(f"{dust}, {Tn:.0f} K", loc="left")
            if j == 0:
                ax.set_ylabel("$n_{s,\\mathrm{BET}}$ (m$^{-2}$)" if value == "ns_bet" else value)
            P.panel_letter(ax, "abcdef"[i * 2 + j])
    for ax in axs[-1]:
        ax.set_xlabel("Supersaturation over water, SS$_w$ (%)")
        ax.set_xlim(-31, 21)
    leg1 = fig.legend(handles=_legend_handles(insts), loc="lower left", ncol=4,
                      bbox_to_anchor=(0.02, -0.045), title="Instrument (colour and shape)",
                      title_fontsize=7, alignment="left")
    h2 = P.chamber_handles() + [
        plt.Line2D([], [], ls="none", marker="o", color=P.NEUTRAL_B, ms=2.5, mew=0,
                   label="grey: possible droplet breakthrough\n(flagged by the group; excluded)")]
    fig.legend(handles=h2, loc="lower right", ncol=1, bbox_to_anchor=(0.99, -0.045),
               title=P.CHAMBER_TITLE, title_fontsize=7, alignment="left")
    fig.add_artist(leg1)
    fig.tight_layout(rect=(0, 0.075, 1, 1))
    sb.to_csv(TABLES / f"{name}_bins.csv", index=False)
    return P.save(fig, name)


def _ew_mk(T):
    """Saturation vapour pressure over water (Pa), Murphy and Koop (2005)."""
    return np.exp(54.842763 - 6763.22 / T - 4.210 * np.log(T) + 0.000367 * T
                  + np.tanh(0.0415 * (T - 218.8)) * (53.878 - 1331.22 / T - 9.44523 * np.log(T) + 0.014025 * T))


def _ei_mk(T):
    """Saturation vapour pressure over ice (Pa), Murphy and Koop (2005)."""
    return np.exp(9.550426 - 5723.265 / T + 3.53068 * np.log(T) - 0.00728332 * T)


def table_cfdc_scan_rates(D):
    """Humidity scan rate of each CFDC scan, from the submitted time series.

    Rate = least-squares slope of RH against time, (a) over -15 <= SSw <= 10 % and
    (b) above water saturation only (0 <= SSw <= 10 %), in % per minute (RHw and RHi).
    """
    on = online_prepared(D)
    c = on[(on.kind == "cfdc") & np.isfinite(on.time_s)].copy()
    c["RHw"] = 100.0 + c.SSw
    c["RHi"] = c.RHw * _ew_mk(c.T_K) / _ei_mk(c.T_K)
    rows = []
    for (inst, s, scan), g in c.groupby(["instrument", "sample", "scan"]):
        g = g.sort_values("time_s")
        for rng, lo, hi, nmin, tmin in (("scan", -15, 10, 4, 60), ("above_sat", 0, 10, 3, 30)):
            w = g[g.SSw.between(lo, hi)]
            if len(w) < nmin or np.ptp(w.time_s.to_numpy()) < tmin:
                continue
            tm = w.time_s.to_numpy() / 60.0
            rows.append({"instrument": inst, "sample": s, "scan": scan, "range": rng,
                         "T_nom": float(w.Tnom.median()), "n": len(w), "duration_min": np.ptp(tm),
                         "dRHw_dt_pct_per_min": np.polyfit(tm, w.RHw, 1)[0],
                         "dRHi_dt_pct_per_min": np.polyfit(tm, w.RHi, 1)[0]})
    out = pd.DataFrame(rows)
    out.to_csv(TABLES / "cfdc_scan_rates.csv", index=False, float_format="%.3g")
    return out


def table_cfdc_activated_fraction(D):
    """Activated fraction (INP / total SMPS+APS number) of each CFDC in the comparison window.

    Answers whether a CFDC plateau could be caused by activating nearly all particles.
    """
    from . import aerosol as aer
    on = online_prepared(D)
    c = on[(on.kind == "cfdc") & np.isfinite(on.time_s)]
    tab = aer.aerosol_table()
    smp = samples()["samples"]
    lo, hi = samples()["cfdc_ssw_window"]
    rows = []
    for (inst, s), g in c.groupby(["instrument", "sample"]):
        spec = smp[s]
        t = g.time_s.to_numpy(float)
        if spec["chamber"] == "NAUA":
            N = aer.naua_at(t, spec["aerosol_exp"], table=tab).N_m3.to_numpy() / samples()["naua_std_factor"]
        else:
            f = (spec["T0_K"] / 273.15) * (1013.25 / spec["p0_hPa"])
            N = aer.aida_at(t, int(s[4:]), table=tab).N_m3.to_numpy() / f
        g = g.assign(AF=g.inp.to_numpy() / N)
        w = g[g.SSw.between(lo, hi) & ~g.breakthrough.astype(bool)]
        for Tn, gw in w.groupby("Tnom"):
            rows.append({"instrument": inst, "sample": s, "dust": spec["dust"], "chamber": spec["chamber"],
                         "T_nom": Tn, "n": len(gw), "AF_median": gw.AF.median(), "AF_max": gw.AF.max()})
    out = pd.DataFrame(rows)
    out.to_csv(TABLES / "cfdc_activated_fraction.csv", index=False, float_format="%.3g")
    return out


def cfdc_values(D, value="ns_bet"):
    on = online_prepared(D)
    c = on[on.kind == "cfdc"]
    iv = A.cfdc_immersion_values(c, window=tuple(samples()["cfdc_ssw_window"]), value=value)
    return iv


def fig_summary(D, fits, value="ns_bet", name="fig07_summary"):
    """All methods on one n_s-T diagram per dust."""
    bb, F = fits
    iv = cfdc_values(D, value)
    aida = D["aida"]
    dfilt = D["drop_freezing"]
    dfilt = dfilt[dfilt.instrument == "FRIDGE-filter"]
    d = drop_blind(D)
    fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.8), sharey=True)
    insts = sorted(iv.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    rows = []
    for k, (ax, dust) in enumerate(zip(axs, DUSTS)):
        for s, prep in ((IMP[dust], "impinger"), (BULK[dust], "bulk")):
            b = A.bin_spectra(d[d["sample"] == s], value)
            if b.empty:
                continue
            ens, _ = A.ensemble(b)
            ens = ens.sort_values("Tbin")
            ax.fill_between(ens.Tbin, 10 ** ens.q25, 10 ** ens.q75, color=P.PREP_COLOR[prep], alpha=0.18, lw=0)
            ax.plot(ens.Tbin, 10 ** ens["median"], color=P.PREP_COLOR[prep], lw=1.6, zorder=6,
                    path_effects=[pe.Stroke(linewidth=3.2, foreground="white"), pe.Normal()],
                    label=f"drop freezing, {prep} (median, IQR)")
        # FRIDGE own NAUA filters (immersion)
        g = dfilt[dfilt["dust"] == dust]
        if not g.empty:
            bf = A.bin_spectra(g, value)
            ax.plot(bf.Tbin, 10 ** bf.lv, "h", color=P.NEUTRAL_B, ms=3, ls="none",
                    label="FRIDGE NAUA filters (imm.)")
        # CFDC values at RHw ~ 105 %
        g = iv[iv.dust == dust]
        for r in g.itertuples():
            off = {"NAUA": -0.25, "AIDA": 0.25}[r.chamber]
            ax.errorbar(r.T_K + off, r.ns, yerr=[[r.ns - r.ns_q25], [r.ns_q75 - r.ns]],
                        fmt=P.marker(r.instrument), color=P.color(r.instrument),
                        mfc=P.color(r.instrument) if r.chamber == "NAUA" else "white",
                        ms=4.5, lw=0.7, capsize=0, mew=0.9,
                        alpha=1.0 if r.flag == "window" else 0.55)
        # AIDA expansions
        ga = aida[aida.dust == dust]
        for s, gi in ga.groupby("sample"):
            ax.errorbar(gi.T_K, gi[value], yerr=[gi[value] - gi[value + "_lo"], gi[value + "_hi"] - gi[value]],
                        fmt="*-", color=P.INK, ms=7, lw=1.2, capsize=0, mew=0, zorder=5)
        if value == "ns_geo":
            T = np.linspace(237, 261, 50)
            ax.plot(T, niemand2012(T), "--", color=P.CAT[5], lw=1.2, label="Niemand et al. (2012)")
            ax.plot(T, ullrich2017(T), ":", color=P.CAT[5], lw=1.4, label="Ullrich et al. (2017)")
        ax.set_yscale("log")
        ax.set_xlim(236, 268)
        ax.set_ylim(1e2 if value == "ns_bet" else 1e3, 1e12)
        ax.set_xlabel("Temperature (K)")
        ax.set_title(P.DUST_LABEL[dust], loc="left")
        P.panel_letter(ax, "ab"[k])
    ylab = "$n_{s,\\mathrm{BET}}$ (m$^{-2}$)" if value == "ns_bet" else "$n_{s,\\mathrm{geo}}$ (m$^{-2}$)"
    axs[0].set_ylabel(ylab)
    h1, l1 = axs[0].get_legend_handles_labels()
    h = h1 + [plt.Line2D([], [], color=P.INK, marker="*", ms=7, label="AIDA expansions")]
    leg0 = fig.legend(handles=h, loc="upper left", ncol=1, bbox_to_anchor=(0.01, 0.0), fontsize=6.3,
                      title="Drop freezing, filters, AIDA", title_fontsize=6.8, alignment="left")
    leg1 = fig.legend(handles=_legend_handles(insts), loc="upper center", ncol=2, bbox_to_anchor=(0.56, 0.0),
                      fontsize=6.3, title="CFDCs at SS$_w$ = 4-7.5 %", title_fontsize=6.8, alignment="left")
    h2 = P.chamber_handles() + [plt.Line2D([], [], ls="none", marker="o", color=P.INK2, alpha=0.4, ms=5,
                                           label="faded: no data at 4-7.5 %;\nhighest SS$_w$ below breakthrough")]
    fig.legend(handles=h2, loc="upper right", ncol=1, bbox_to_anchor=(0.995, 0.0), fontsize=6.3,
               title=P.CHAMBER_TITLE, title_fontsize=6.8, alignment="left")
    fig.add_artist(leg0)
    fig.add_artist(leg1)
    fig.tight_layout()
    return P.save(fig, name)


def cfdc_vs_drop(D, value="ns_bet"):
    """Ratio of each CFDC / AIDA value to the impinger drop-freezing ensemble."""
    d = drop_blind(D)
    iv = cfdc_values(D, value)
    ens = {}
    for dust in DUSTS:
        b = A.bin_spectra(d[d["sample"] == IMP[dust]], value)
        e, _ = A.ensemble(b, min_inst=2)
        ens[dust] = e.sort_values("Tbin")
    def ref(dust, T):
        e = ens[dust]
        return 10 ** np.interp(T, e.Tbin, e["median"], left=np.nan, right=np.nan)
    iv["ref"] = [ref(r.dust, r.T_K) for r in iv.itertuples()]
    iv["log10_ratio"] = np.log10(iv.ns / iv.ref)
    aida = D["aida"].copy()
    aida["ref"] = [ref(r.dust, r.T_K) for r in aida.itertuples()]
    aida["log10_ratio"] = np.log10(aida[value] / aida.ref)
    return iv, aida


def fig_ratios(D):
    """(a, b) each CFDC and AIDA value divided by the impinger drop-freezing
    median at the same temperature, one panel per dust; (c) the same CFDC
    sampling AIDA versus NAUA."""
    iv, aida = cfdc_vs_drop(D)
    fig = plt.figure(figsize=(7.2, 6.3))
    gs = fig.add_gridspec(2, 2, height_ratios=[1, 0.9], hspace=0.38, wspace=0.08)
    insts = sorted(iv.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    fac_ticks = [-1, 0, 1, 2, 3]
    fac_labels = ["×0.1", "×1", "×10", "×100", "×1000"]
    for k, dust in enumerate(DUSTS):
        ax = fig.add_subplot(gs[0, k])
        ax.axhspan(-1, 1, color=P.GRID, alpha=0.6, lw=0, zorder=0)
        ax.axhline(0, color=P.MUTED, lw=0.8)
        g = iv[iv.dust == dust]
        for r in g.itertuples():
            x = r.Tnom + (insts.index(r.instrument) - (len(insts) - 1) / 2) * 0.22 \
                + {"NAUA": -0.06, "AIDA": 0.06}[r.chamber]
            ax.plot(x, r.log10_ratio, P.marker(r.instrument), color=P.color(r.instrument),
                    mfc=P.color(r.instrument) if r.chamber == "NAUA" else "white", ms=4.8, mew=0.9,
                    alpha=1 if r.flag == "window" else 0.4, ls="none")
        ga = aida[aida.dust == dust]
        ax.plot(ga.T_K, ga.log10_ratio, "*", color=P.INK, ms=7, mew=0, ls="none")
        ax.set_xticks([245, 248, 253])
        ax.set_xlim(243, 255)
        ax.set_ylim(-1.6, 3.9)
        ax.set_yticks(fac_ticks)
        ax.set_yticklabels(fac_labels if k == 0 else [])
        ax.set_xlabel("Temperature (K)")
        if k == 0:
            ax.set_ylabel("online ÷ impinger drop-freezing median")
        ax.set_title(P.DUST_LABEL[dust], loc="left")
        P.panel_letter(ax, "ab"[k])
    # NAUA vs AIDA sampling consistency for each CFDC
    ax = fig.add_subplot(gs[1, :])
    rows = []
    for (inst, dust, Tn), g in iv.groupby(["instrument", "dust", "Tnom"]):
        if set(g.chamber) >= {"NAUA", "AIDA"}:
            r = np.log10(g[g.chamber == "AIDA"].ns.median() / g[g.chamber == "NAUA"].ns.median())
            rows.append({"instrument": inst, "dust": dust, "Tnom": Tn, "log10_AIDA_over_NAUA": r})
    nv = pd.DataFrame(rows)
    insts_b = [i for i in insts if i in set(nv.instrument)]
    tcol = {245.0: "#0d366b", 248.0: "#2a78d6", 253.0: "#86b6ef"}
    for r in nv.itertuples():
        ax.plot(r.log10_AIDA_over_NAUA, insts_b.index(r.instrument) + {"ATD": -0.2, "ASD": 0.2}[r.dust]
                + {245.0: -0.08, 248.0: 0.0, 253.0: 0.08}[r.Tnom],
                {"ATD": "o", "ASD": "s"}[r.dust], color=tcol[r.Tnom], ms=5, mew=0, ls="none")
    ax.axvline(0, color=P.MUTED, lw=0.8)
    ax.axvspan(-np.log10(3), np.log10(3), color=P.GRID, alpha=0.6, lw=0, zorder=0)
    ax.set_yticks(range(len(insts_b)))
    ax.set_yticklabels([P.label(i) for i in insts_b], fontsize=6.8)
    ax.set_ylim(len(insts_b) - 0.5, -0.5)
    ax.grid(axis="y", visible=False)
    xt = np.log10([0.3, 0.5, 1, 2, 3, 5, 10, 20])
    ax.set_xticks(xt)
    ax.set_xticklabels(["×0.3", "×0.5", "×1", "×2", "×3", "×5", "×10", "×20"])
    ax.set_xlim(np.log10(0.25), np.log10(25))
    ax.set_xlabel("same CFDC: value when sampling AIDA ÷ value when sampling NAUA")
    P.panel_letter(ax, "c")
    h_inst = _legend_handles(insts) + [plt.Line2D([], [], ls="none", marker="*", color=P.INK, ms=7, label="AIDA expansion")]
    leg1 = fig.legend(handles=h_inst, loc="upper left", ncol=4, bbox_to_anchor=(0.01, 0.0), fontsize=6.3,
                      title="(a, b) instrument", title_fontsize=6.8, alignment="left")
    h_fill = P.chamber_handles() + [plt.Line2D([], [], ls="none", marker="o", color=P.INK2, alpha=0.4, ms=5,
                                               label="faded: highest SS$_w$ below breakthrough")]
    leg2 = fig.legend(handles=h_fill, loc="upper center", ncol=1, bbox_to_anchor=(0.66, 0.0), fontsize=6.3,
                      title="(a, b) symbol fill (CFDCs)", title_fontsize=6.8, alignment="left")
    h_c = [plt.Line2D([], [], ls="none", marker="o", color=P.INK2, ms=5, label="ATD"),
           plt.Line2D([], [], ls="none", marker="s", color=P.INK2, ms=5, label="ASD")] + \
          [plt.Line2D([], [], ls="none", marker="o", color=c, ms=5, label=f"{T:.0f} K") for T, c in tcol.items()]
    fig.legend(handles=h_c, loc="upper right", ncol=1, bbox_to_anchor=(0.995, 0.0), fontsize=6.3,
               title="(c) shape: dust; colour: T", title_fontsize=6.8, alignment="left")
    fig.add_artist(leg1)
    fig.add_artist(leg2)
    iv.to_csv(TABLES / "cfdc_immersion_values.csv", index=False)
    aida.to_csv(TABLES / "aida_vs_drop.csv", index=False)
    nv.to_csv(TABLES / "cfdc_aida_vs_naua.csv", index=False)
    w = iv[iv.flag == "window"]
    RESULTS["cfdc_vs_drop"] = {
        "n_values": int(len(iv)), "n_window": int(len(w)),
        "frac_within_factor10_all": float((iv.log10_ratio.abs() < 1).mean()),
        "frac_within_factor10_le248": float((iv[iv.Tnom <= 248].log10_ratio.abs() < 1).mean()),
        "frac_within_factor10_253": float((iv[iv.Tnom == 253].log10_ratio.abs() < 1).mean()),
        "median_log10_ratio_by_T": {str(k): float(v) for k, v in iv.groupby("Tnom").log10_ratio.median().items()},
        "iqr_log10_ratio_by_T": {str(k): [float(np.percentile(v, 25)), float(np.percentile(v, 75))]
                                 for k, v in iv.groupby("Tnom").log10_ratio},
        "median_log10_ratio_by_inst": {k: float(v) for k, v in iv.groupby("instrument").log10_ratio.median().items()},
        "spread_sd_log10_by_T": {str(k): float(v) for k, v in iv.groupby(["Tnom", "dust"]).log10_ratio.std().groupby(level=0).mean().items()},
        "aida_log10_ratio": {s: [float(x) for x in g.log10_ratio] for s, g in aida.groupby("sample")},
        "aida_T": {s: [float(x) for x in g.T_K] for s, g in aida.groupby("sample")},
        "aida_vs_naua_median_abs": float(nv.log10_AIDA_over_NAUA.abs().median()) if len(nv) else None,
    }
    return P.save(fig, "fig08_online_vs_drop")


# =============================================================================
# Deposition / condensation below water saturation (filters vs CFDC)
# =============================================================================

def fig_below_saturation(D):
    on = online_prepared(D)
    on = on[(on.chamber == "AIDA") & ~on.breakthrough.astype(bool)]
    fig, axs = plt.subplots(2, 2, figsize=(7.2, 5.4), sharex=True, sharey=True)
    Ts = [253.0, 248.0]
    insts = []
    for j, dust in enumerate(DUSTS):
        for i, Tn in enumerate(Ts):
            ax = axs[i, j]
            g = on[(on.dust == dust) & (np.abs(on.T_K - Tn) < 1.6) & (on.SSw < 2) & (on.SSw > -16)]
            for inst, gi in g.groupby("instrument"):
                gi = gi[gi.ns_bet > 0]
                if gi.empty:
                    continue
                insts.append(inst)
                if instruments()[inst]["kind"] == "filter":
                    # each AIDA expansion separately: solid = morning, dashed = afternoon (other dust)
                    for smp, gs in gi.groupby("sample"):
                        gg = gs.groupby("SSw").ns_bet.apply(lambda x: 10 ** np.log10(x).median()).reset_index()
                        ls = "-" if smp in ("AIDA17", "AIDA19") else "--"
                        ax.plot(gg.SSw, gg.ns_bet, P.marker(inst), ls=ls, color=P.color(inst), ms=5, lw=1.2)
                else:
                    edges = np.arange(-16, 3, 2.0)
                    gi = gi.assign(b=pd.cut(gi.SSw, edges, labels=0.5 * (edges[1:] + edges[:-1])).astype(float))
                    gg = gi.groupby("b").ns_bet.apply(lambda x: 10 ** np.log10(x).median()).reset_index()
                    ax.plot(gg.b, gg.ns_bet, P.marker(inst), color=P.color(inst), ms=3.8, ls="none",
                            mew=0)
            ax.set_yscale("log")
            ax.set_title(f"{dust}, {Tn:.0f} K", loc="left")
            P.panel_letter(ax, "abcd"[i * 2 + j])
            if j == 0:
                ax.set_ylabel("$n_{s,\\mathrm{BET}}$ (m$^{-2}$)")
    for ax in axs[-1]:
        ax.set_xlabel("SS$_w$ (%)")
    insts = sorted(set(insts), key=lambda i: list(P.STYLE).index(i))
    h = _legend_handles(insts) + [
        plt.Line2D([], [], color=P.INK2, lw=1.2, ls="-", label="filters: morning expansion\n(AIDA17 ATD, AIDA19 ASD)"),
        plt.Line2D([], [], color=P.INK2, lw=1.2, ls="--", label="filters: afternoon expansion\n(AIDA20 ATD, AIDA18 ASD)")]
    fig.legend(handles=h, loc="lower center", ncol=4, bbox_to_anchor=(0.5, -0.06),
               title="All instruments sampling from AIDA (filter methods: one line per expansion; CFDCs: both expansions, medians in 2-% bins)",
               title_fontsize=7)
    fig.tight_layout(rect=(0, 0.1, 1, 1))
    return P.save(fig, "fig09_below_water_saturation")


# =============================================================================
# Supplementary analyses
# =============================================================================

def fig_line_losses(D):
    _, sds = load_aerosol()
    d = np.logspace(-8, -5, 300)
    fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.0))
    rows = []
    for k, (name, cfg) in enumerate(LL.CONFIGS.items()):
        Pn, Re = LL.penetration(d, cfg["L"], cfg["D"], cfg["Q_lpm"], cfg["n_bends"])
        col = P.STYLE.get(name, (P.INK, "-"))[0] if name in P.STYLE else (P.INK if "pessimistic" in name else P.CAT[7])
        ls = "--" if "pessimistic" in name else "-"
        axs[0].plot(d * 1e6, Pn, ls, color=col, lw=1.3, label=name)
        for key in [k2 for k2 in sds if k2[0] == "NAUA"]:
            f, Re = LL.surface_penetration(sds[key], cfg)
            rows.append({"config": name, "exp": key[1], "t_rel": key[2], "surface_penetration": f,
                         "Re": Re, **{c: cfg[c] for c in ("L", "D", "Q_lpm", "n_bends")}, "source": cfg["source"]})
    axs[0].set_xscale("log")
    axs[0].set_xlabel("Particle diameter (µm)")
    axs[0].set_ylabel("Penetration")
    axs[0].set_ylim(0, 1.03)
    axs[0].legend(fontsize=5.8, loc="lower left")
    P.panel_letter(axs[0], "a")
    t = pd.DataFrame(rows)
    s = t.groupby(["config", "exp"]).surface_penetration.mean().unstack()
    for j, (name, r) in enumerate(s.iterrows()):
        axs[1].barh(j, 100 * (1 - r.min()), color=P.GRID, height=0.6)
        axs[1].barh(j, 100 * (1 - r.mean()), color=P.CAT[0], height=0.3)
    axs[1].set_yticks(range(len(s)))
    axs[1].set_yticklabels(s.index, fontsize=6.5)
    axs[1].set_xlabel("Aerosol surface lost (%)")
    axs[1].text(0.98, 0.02, "dark: mean over NAUA 22-25\nlight: worst NAUA experiment", ha="right",
                transform=axs[1].transAxes, fontsize=6, color=P.INK2)
    P.panel_letter(axs[1], "b")
    fig.tight_layout()
    summ = t.groupby("config").agg(surface_loss_mean=("surface_penetration", lambda x: 1 - x.mean()),
                                   surface_loss_max=("surface_penetration", lambda x: 1 - x.min()),
                                   Re=("Re", "max"), L=("L", "first"), D=("D", "first"),
                                   Q_lpm=("Q_lpm", "first"), n_bends=("n_bends", "first"),
                                   source=("source", "first")).reset_index()
    summ.to_csv(TABLES / "line_losses.csv", index=False)
    RESULTS["line_losses"] = {r.config: {"mean": float(r.surface_loss_mean), "max": float(r.surface_loss_max)}
                              for r in summ.itertuples()}
    return P.save(fig, "figS1_line_losses")


def conversion_check(D):
    """Implied water-to-air factor used by each group vs the offline tables."""
    d = D["drop_freezing"]
    d = d[d["sample"].isin(["NAUA22", "NAUA24"]) & (d.instrument != "FRIDGE-filter")]
    rows = []
    for (inst, s, run), g in d.groupby(["instrument", "sample", "run"]):
        r = (g.inp_a_rep / g.inp_w).replace([np.inf, -np.inf], np.nan).dropna()
        k = samples()["samples"][s]["water_volume_mL"] / 1000 / samples()["samples"][s]["air_volume_m3"]
        rows.append({"instrument": inst, "sample": s, "run": run,
                     "reported_L_per_m3": r.median() if len(r) else np.nan,
                     "offline_L_per_m3": k,
                     "ratio": (r.median() / k) if len(r) else np.nan,
                     "air_reported": bool(len(r))})
    t = pd.DataFrame(rows)
    t.to_csv(TABLES / "water_to_air_conversion.csv", index=False)
    return t


def fig_conversion_and_blanks(D):
    t = conversion_check(D)
    d = D["drop_freezing"]
    fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.0), gridspec_kw={"width_ratios": [1, 1.25]})
    ax = axs[0]
    tt = t.groupby(["instrument", "sample"]).ratio.median().reset_index().dropna()
    insts = sorted(tt.instrument.unique(), key=lambda i: list(P.STYLE).index(i))
    for r in tt.itertuples():
        ax.plot(r.ratio, insts.index(r.instrument) + {"NAUA22": -0.15, "NAUA24": 0.15}[r.sample],
                {"NAUA22": "o", "NAUA24": "s"}[r.sample], color=P.color(r.instrument), ms=4.5)
    ax.axvline(1, color=P.MUTED, lw=0.8)
    ax.set_xscale("log")
    ax.set_xlim(0.3, 1.6)
    ax.xaxis.set_major_locator(plt.FixedLocator([0.4, 0.6, 0.8, 1.0, 1.4]))
    ax.xaxis.set_major_formatter(plt.FormatStrFormatter("%.1f"))
    ax.xaxis.set_minor_formatter(plt.NullFormatter())
    ax.set_yticks(range(len(insts)))
    ax.set_yticklabels([P.label(i) for i in insts], fontsize=6.5)
    ax.invert_yaxis()
    ax.set_xlabel("reported (air / water) ÷ offline-table factor")
    ax.text(0.98, 0.02, "circles NAUA22, squares NAUA24", ha="right", transform=ax.transAxes,
            fontsize=6, color=P.INK2)
    P.panel_letter(ax, "a")
    ax = axs[1]
    for s, col, lab in (("M2", P.CAT[0], "ATD bulk (M2)"), ("NAUA22", P.CAT[7], "ATD impinger (NAUA22)"),
                        ("NAUA26", P.INK, "NAUA26 blank impinger")):
        g = d[(d["sample"] == s) & (d.instrument == "WISDOM")]
        ax.plot(g.T_K, g.inp_w, "X-" if s != "NAUA26" else "X--", color=col, ms=4, lw=1, label=f"WISDOM {lab}")
    from .nasa_ames import read_nasa_ames
    from .config import RAW
    w = read_nasa_ames(RAW / "Frankfurt_FRIDGE" / "wet suspension" / "Background Water.na.prn").data
    ax.plot(w[:, 0], w[:, 1] / 1000, ">", color=P.NEUTRAL_A, ms=2.5, ls="none", label="FRIDGE background water")
    g = d[(d["sample"] == "M2") & (d.instrument == "FRIDGE-CS")]
    ax.plot(g.T_K, g.inp_w, ">", color=P.CAT[0], ms=2.5, ls="none", alpha=0.6, label="FRIDGE ATD bulk (M2)")
    ax.set_yscale("log")
    ax.set_xlabel("Temperature (K)")
    ax.set_ylabel("INP per L water")
    ax.legend(fontsize=5.8, loc="upper right")
    P.panel_letter(ax, "b")
    fig.tight_layout()
    RESULTS["conversion"] = {f"{r.instrument}/{r.sample}": float(r.ratio) for r in tt.itertuples()}
    return P.save(fig, "figS2_conversion_blanks")


def fig_blind_vs_open(D):
    d = D["drop_freezing"]
    fig, ax = plt.subplots(figsize=(4.2, 3.2))
    rows = []
    for inst in ("WISDOM", "M-AL", "VODCA"):
        for s, mfc, ls in (("NAUA24", P.color(inst), "-"), ("NAUA09", "white", "--"), ("NAUA20", "white", ":")):
            g = d[(d.instrument == inst) & (d["sample"] == s)]
            g = g[g.ns_bet > 0]
            ax.plot(g.T_K, g.ns_bet, P.marker(inst) + ls, color=P.color(inst), mfc=mfc, ms=4, lw=0.9, mew=0.9)
        b = A.bin_spectra(d[(d.instrument == inst) & d["sample"].isin(["NAUA09", "NAUA20", "NAUA24"])], "ns_bet")
        for T, g in b.groupby("Tbin"):
            if "NAUA24" in set(g["sample"]) and len(g) > 1:
                ref = g[g["sample"] == "NAUA24"].lv.iloc[0]
                for r in g[g["sample"] != "NAUA24"].itertuples():
                    rows.append({"instrument": inst, "T": T, "open": r.sample, "log10_open_over_blind": r.lv - ref})
    ax.set_yscale("log")
    ax.set_xlabel("Temperature (K)")
    ax.set_ylabel("$n_{s,\\mathrm{BET}}$ (m$^{-2}$)")
    h = _legend_handles(["WISDOM", "M-AL", "VODCA"]) + [
        plt.Line2D([], [], color=P.INK2, ls="-", label="blind NAUA24"),
        plt.Line2D([], [], color=P.INK2, ls="--", mfc="white", marker="o", label="open NAUA09"),
        plt.Line2D([], [], color=P.INK2, ls=":", mfc="white", marker="o", label="open NAUA20")]
    ax.legend(handles=h, fontsize=6, loc="upper right")
    t = pd.DataFrame(rows)
    t.to_csv(TABLES / "blind_vs_open_SDAr01.csv", index=False)
    RESULTS["blind_vs_open"] = {
        "median_log10": float(t.log10_open_over_blind.median()) if len(t) else None,
        "by_instrument": {k: float(v) for k, v in t.groupby("instrument").log10_open_over_blind.median().items()},
        "n": int(len(t))}
    fig.tight_layout()
    return P.save(fig, "figS3_blind_vs_open")


def fig_cutsize_sensitivity(D):
    on = online_prepared(D)
    fig, axs = plt.subplots(1, 2, figsize=(7.2, 3.0), sharey=True)
    rows = []
    for ax, inst, lab in ((axs[0], "CSU-CFDC", ("bin-165 cut", "3-µm cut")), (axs[1], "TAMU-CFDC", ("5-µm cut", "2-µm cut"))):
        g = on[(on.instrument == inst) & ~on.breakthrough.astype(bool) & (on.SSw > -2)]
        g = g.copy()
        if inst == "CSU-CFDC":   # primary cut is per sample (bin 165 for NAUA, 3 um for AIDA); plot 165 vs 3 um
            sw = g.chamber == "AIDA"
            g.loc[sw, ["ns_bet", "ns_bet_alt"]] = g.loc[sw, ["ns_bet_alt", "ns_bet"]].to_numpy()
        m = (g.ns_bet > 0) & (g.ns_bet_alt > 0)
        for dust, mk in (("ATD", "o"), ("ASD", "s")):
            gg = g[m & (g.dust == dust)]
            ax.loglog(gg.ns_bet, gg.ns_bet_alt, mk, color=P.color(inst), ms=2.5, alpha=0.5, mew=0, label=dust)
            if len(gg):
                rows.append({"instrument": inst, "dust": dust,
                             "median_log10_alt_over_main": float(np.median(np.log10(gg.ns_bet_alt / gg.ns_bet)))})
        lim = [1e5, 1e12]
        ax.plot(lim, lim, color=P.MUTED, lw=0.8)
        ax.set_xlim(lim)
        ax.set_ylim(lim)
        ax.set_xlabel(f"{P.label(inst)} $n_s$, {lab[0]}" + ("" if inst == "CSU-CFDC" else " (primary)"))
        ax.set_ylabel(f"$n_s$, {lab[1]}")
        ax.legend(fontsize=6.5)
    for i, ax in enumerate(axs):
        P.panel_letter(ax, "ab"[i])
    fig.tight_layout()
    RESULTS["cutsize"] = rows
    return P.save(fig, "figS4_cutsize_sensitivity")


def surface_definition_stats(D):
    """Geometric specific surface of the airborne dust, for comparison with BET."""
    tab = D["aerosol"]
    r = tab[tab.valid].copy()
    smp = samples()
    dust = {**{e: "ATD" for e in (17, 20, 22, 23)}, **{e: "ASD" for e in (9, 18, 19, 20, 24, 25)}}
    r["dust"] = [("ATD" if e in (17, 20) else "ASD") if c == "AIDA" else dust.get(e, "ASD")
                 for c, e in zip(r.chamber, r.exp)]
    r["ssa_geo"] = r.S_m2m3 / r.M_kgm3 / 1000
    r = r[r.exp.isin([17, 18, 19, 20, 22, 23, 24, 25])]
    RESULTS["ssa_geo"] = {d: [float(r[r.dust == d].ssa_geo.median()), float(r[r.dust == d].ssa_geo.min()),
                              float(r[r.dust == d].ssa_geo.max())] for d in DUSTS}
    RESULTS["ssa_bet"] = {d: smp["dusts"][d]["ssa_bet_m2_g"] for d in DUSTS}


# =============================================================================
# Tables (LaTeX)
# =============================================================================

def table_instruments():
    rows = []
    for k, s in instruments().items():
        rows.append((s["label"], s["institution"], s["method"], s["kind"], s["reference"],
                     ", ".join(s["people"])))
    lines = [r"\begin{tabular}{p{2.6cm}p{3.2cm}p{6.6cm}p{2.9cm}}", r"\tophline",
             r"Instrument & Institution & Method & Ref. \\", r"\middlehline"]
    kinds = {"drop": "Immersion freezing of impinger and bulk suspensions",
             "drop_filter": None, "cfdc": "Continuous-flow diffusion chambers (online)",
             "filter": "Filter / wafer methods (deposition and condensation)", "aida": "Cloud chamber"}
    last = None
    for lab, inst, meth, kind, ref, ppl in rows:
        if kind != last and kinds.get(kind):
            lines.append(rf"\multicolumn{{4}}{{l}}{{\textit{{{kinds[kind]}}}}} \\")
        last = kind
        lines.append(rf"{lab} & {inst} & {meth} & \citet{{{ref}}} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    import re
    txt = "\n".join(lines).replace("A&M", r"A\&M").replace('"bin 165"', "``bin 165''")
    txt = re.sub(r"(\d) um\b", r"\1~$\\mu$m", txt)
    txt = re.sub(r"(\d) uL\b", r"\1~$\\mu$L", txt)
    txt = txt.replace("µ", r"$\mu$").replace("-1 K/min", "$-1$ K min$^{-1}$").replace("-2 K/min", "$-2$ K min$^{-1}$").replace("-0.3 K/min", "$-0.3$ K min$^{-1}$")
    (TABLES / "tab_instruments.tex").write_text(txt)


def table_two_pop():
    t = pd.read_csv(TABLES / "two_population_fit.csv")
    lines = [r"\begin{tabular}{lrrrrrrr}", r"\tophline",
             r"Dust & $a$ & $b$ (K$^{-1}$) & $c$ & $d$ (K$^{-1}$) & $f_1$ & $f_2$ & RMSE \\", r"\middlehline"]
    for r in t.itertuples():
        lines.append(rf"{r.dust} & {r.a:.1f} & {r.b:.3f} & {r.c:.1f} & {r.d:.3f} & {r.f1:.1f} & {r.f2:.1f} & {r.rmse_log10:.2f} \\")
        lines.append(rf" & & [{r.b_p05:.2f}, {r.b_p95:.2f}] & & [{r.d_p05:.2f}, {r.d_p95:.2f}] & [{r.f1_p05:.1f}, {r.f1_p95:.1f}] & [{r.f2_p05:.1f}, {r.f2_p95:.1f}] & \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_two_population.tex").write_text("\n".join(lines))


def table_bias():
    t = pd.read_csv(TABLES / "instrument_bias_drop_freezing.csv")
    p = t.pivot(index="instrument", columns="sample", values="bias_log10")
    q = t.pivot(index="instrument", columns="sample", values="bias_dT")
    order = [i for i in P.STYLE if i in p.index]
    cols = ["NAUA22", "M2", "NAUA24", "M1"]
    lines = [r"\begin{tabular}{lrrrr}", r"\tophline",
             r"Instrument & ATD imp. & ATD bulk & ASD imp. & ASD bulk \\", r"\middlehline"]
    for i in order:
        cells = []
        for c in cols:
            v, dT = p.loc[i, c] if c in p else np.nan, q.loc[i, c] if c in q else np.nan
            cells.append("--" if not np.isfinite(v) else f"{v:+.2f} ({dT:+.1f}\\,K)")
        lines.append(f"{P.label(i)} & " + " & ".join(cells) + r" \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_bias.tex").write_text("\n".join(lines).replace("µ", r"$\mu$"))


def table_cfdc():
    t = pd.read_csv(TABLES / "cfdc_immersion_values.csv")
    lines = [r"\begin{tabular}{llrrrrr}", r"\tophline",
             r"Instrument & Sample & $T$ (K) & SS$_w$ (\%) & $n_{s,\mathrm{BET}}$ (m$^{-2}$) & log$_{10}$ ratio & $N$ \\",
             r"\middlehline"]
    order = {i: k for k, i in enumerate(P.STYLE)}
    t = t.sort_values(["dust", "Tnom", "instrument", "sample"], key=lambda s: s.map(order) if s.name == "instrument" else s)
    for r in t.itertuples():
        star = "" if r.flag == "window" else "$^\\ast$"
        lines.append(rf"{P.label(r.instrument)} & {r.sample} ({r.dust}) & {r.T_K:.1f} & {r.SSw:.1f}{star} & {_fmt(r.ns)} & {r.log10_ratio:+.2f} & {r.n} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_cfdc.tex").write_text("\n".join(lines))


def table_aerosol():
    t = pd.read_csv(TABLES / "aerosol_summary.csv")
    lines = [r"\begin{tabular}{llrrrrr}", r"\tophline",
             r"Dust & Experiment & $N$ (cm$^{-3}$) & $S$ ($\mu$m$^2$\,cm$^{-3}$) & $M$ ($\mu$g\,m$^{-3}$) & $D_{s}$ ($\mu$m) & SSA$_\mathrm{geo}$ (m$^2$\,g$^{-1}$) \\",
             r"\middlehline"]
    for r in t.itertuples():
        lines.append(rf"{r.dust} & {r.chamber}{r.exp} & {r.N_cm3:.0f} & {r.S_um2cm3:.0f} & {r.M_ugm3:.0f} & {r.S_mode_um:.2f} & {r.ssa_geo_m2g:.2f} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_aerosol.tex").write_text("\n".join(lines))


def table_aida():
    t = pd.read_csv(TABLES / "aida_vs_drop.csv")
    lines = [r"\begin{tabular}{llrrrrr}", r"\tophline",
             r"Exp. & Dust & $T$ (K) & INP (std m$^{-3}$) & $f_\mathrm{ice}$ & $n_{s,\mathrm{BET}}$ (m$^{-2}$) & log$_{10}$ ratio \\",
             r"\middlehline"]
    for r in t.itertuples():
        lines.append(rf"{r.sample} & {r.dust} & {r.T_K:.1f} & {_fmt(r.inp)} & {r.fice:.4f} & {_fmt(r.ns_bet)} & {r.log10_ratio:+.2f} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_aida.tex").write_text("\n".join(lines))


def write_results():
    def conv(o):
        if isinstance(o, (np.floating, np.integer)):
            return o.item()
        if isinstance(o, np.ndarray):
            return o.tolist()
        raise TypeError(type(o))
    (TABLES / "results.json").write_text(json.dumps(RESULTS, indent=2, default=conv))


# =============================================================================
# Author list (generated from instruments.yaml + roles below)
# =============================================================================

LEAD = [
    ("Paul J.", "Connolly", "The University of Manchester, Department of Earth and Environmental Sciences, Manchester, UK"),
    ("Corinna", "Hoose", "Karlsruhe Institute of Technology (IMK-TRO)"),
    ("Xiaohong", "Liu", "University of Wyoming, Department of Atmospheric Science, Laramie, WY, USA"),
    ("Emma", "Simpson", "The University of Manchester, Department of Earth and Environmental Sciences, Manchester, UK"),
]
LAST = ("Ottmar", "Möhler", "Karlsruhe Institute of Technology")   # last author
EXTRA = [  # organisers / aerosol characterisation / offline sampling
    ("Paul J.", "DeMott", "Colorado State University"),
    ("Daniel J.", "Cziczo", "Massachusetts Institute of Technology"),
    ("Naruki", "Hiranuma", "Karlsruhe Institute of Technology"),
    ("Markus D.", "Petters", "North Carolina State University"),
    ("Sarah Suda", "Petters", "North Carolina State University"),
]
AFFIL_LONG = {
    "Karlsruhe Institute of Technology": "Institute of Meteorology and Climate Research Atmospheric Aerosol Research, Karlsruhe Institute of Technology, Karlsruhe, Germany",
    "Karlsruhe Institute of Technology (IMK-TRO)": "Institute of Meteorology and Climate Research Troposphere Research, Karlsruhe Institute of Technology, Karlsruhe, Germany",
    "Colorado State University": "Department of Atmospheric Science, Colorado State University, Fort Collins, CO, USA",
    "Massachusetts Institute of Technology": "Department of Earth, Atmospheric and Planetary Sciences, Massachusetts Institute of Technology, Cambridge, MA, USA",
    "North Carolina State University": "Department of Marine, Earth and Atmospheric Sciences, North Carolina State University, Raleigh, NC, USA",
    "Bielefeld University": "Faculty of Chemistry, Bielefeld University, Bielefeld, Germany",
    "University of Leeds": "School of Earth, Environment and Sustainability, University of Leeds, Leeds, UK",
    "Johannes Gutenberg University Mainz": "Institute for Atmospheric Physics, Johannes Gutenberg University Mainz, Mainz, Germany",
    "Weizmann Institute of Science": "Department of Earth and Planetary Sciences, Weizmann Institute of Science, Rehovot, Israel",
    "TU Wien": "Institute of Materials Chemistry, TU Wien, Vienna, Austria",
    "Goethe University Frankfurt": "Institute for Atmospheric and Environmental Sciences, Goethe University Frankfurt, Frankfurt am Main, Germany",
    "ETH Zurich": "Institute for Atmospheric and Climate Science, ETH Zurich, Zurich, Switzerland",
    "Leibniz Institute for Tropospheric Research (TROPOS)": "Leibniz Institute for Tropospheric Research (TROPOS), Leipzig, Germany",
    "Pacific Northwest National Laboratory": "Pacific Northwest National Laboratory, Richland, WA, USA",
    "Texas A&M University": "Department of Atmospheric Sciences, Texas A\\&M University, College Station, TX, USA",
    "CNR-ISAC Bologna": "Institute of Atmospheric Sciences and Climate (ISAC-CNR), Bologna, Italy",
}


def author_list():
    seen, people = set(), []
    for first, last, inst in LEAD:
        people.append((first, last, inst)); seen.add(last + first)
    rest = list(EXTRA)
    for spec in instruments().values():
        for p in spec["people"]:
            parts = p.split(" ")
            rest.append((" ".join(parts[:-1]), parts[-1], spec["institution"]))
    for first, last, inst in sorted(rest, key=lambda x: (x[1], x[0])):
        if last + first in seen:
            continue
        seen.add(last + first)
        people.append((first, last, inst))
    people = [p for p in people if p[1] != LAST[1]] + [LAST]
    return people


def table_authors():
    """Author block (Copernicus syntax): numbered 2015 affiliations, lettered "now at" lines."""
    people = author_list()
    from .config import META, load_yaml
    status = load_yaml(META / "authors.yaml") if (META / "authors.yaml").exists() else {}
    pending = {p["name"] for p in (status.get("pending_removal") or [])}
    now_at = status.get("now_at") or {}
    affs, nows = [], []
    for first, last, inst in people:
        a = AFFIL_LONG.get(inst, inst)
        if a not in affs:
            affs.append(a)
    for first, last, inst in people:
        for a in now_at.get(f"{first} {last}", []):
            if a not in nows:   # always a lettered "now at" line, even if also a 2015 affiliation
                nows.append(a)
    letters = "abcdefghijklmnopqrstuvwxyz"
    lines = []
    for first, last, inst in people:
        keys = [str(affs.index(AFFIL_LONG.get(inst, inst)) + 1)]
        for a in now_at.get(f"{first} {last}", []):
            keys.append(letters[nows.index(a)])
        k = ",".join(keys)
        if f"{first} {last}" in pending:   # shown struck through until removal is confirmed
            lines.append(rf"\Author[{k}]{{\pendingremoval{{{first}}}}}{{\pendingremoval{{{last}}}}}")
        else:
            lines.append(rf"\Author[{k}]{{{first}}}{{{last}}}")
    lines += [rf"\affil[{i + 1}]{{{a}}}" for i, a in enumerate(affs)]
    lines += [rf"\affil[{letters[i]}]{{now at: {a}}}" for i, a in enumerate(nows)]
    (TABLES / "authors.tex").write_text("\n".join(lines))
    pd.DataFrame(people, columns=["first", "last", "institution_2015"]).to_csv(TABLES / "authors.csv", index=False)
    return people


def write_zenodo_creators(path=None):
    """Keep the creators list in .zenodo.json in step with the paper's author list."""
    import json
    from .config import META, load_yaml, ROOT
    path = path or (ROOT / ".zenodo.json")
    status = load_yaml(META / "authors.yaml") if (META / "authors.yaml").exists() else {}
    pending = {p["name"] for p in (status.get("pending_removal") or [])}
    now_at = status.get("now_at") or {}
    orcid = status.get("orcid") or {}
    creators = []
    for first, last, inst in author_list():
        full = f"{first} {last}"
        if full in pending:
            continue
        aff = AFFIL_LONG.get(inst, inst).replace("\\&", "&")
        now = [a.replace("\\&", "&").replace("--", "\u2013") for a in now_at.get(full, [])]
        if now:
            aff += "; now at " + "; ".join(now)
        c = {"name": f"{last}, {first}", "affiliation": aff}
        o = str(orcid.get(full, "")).strip()
        if o and o.lower() != "none":
            c["orcid"] = o
        creators.append(c)
    meta = json.loads(path.read_text())
    meta["creators"] = creators
    path.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n")
    return creators


def acknowledged_people():
    """People listed in the acknowledgements rather than as authors (instruments.yaml)."""
    out = []
    for spec in instruments().values():
        out += [(p, spec["institution"]) for p in spec.get("acknowledge", [])]
    return out


# =============================================================================
# n_s(T) fits
# =============================================================================

LIT = {  # literature exponential fits, n_s = exp[a + b (T - 273.15)], geometric surface
    "Niemand et al. (2012)": {"a": 8.934, "b": -0.517, "T_min": 237.0, "T_max": 261.0},
    "Ullrich et al. (2017)": {"a": 150.577 - 0.517 * 273.15, "b": -0.517, "T_min": 237.1, "T_max": 261.2},
}
GROUPS = [("ATD", "impinger"), ("ATD", "bulk"), ("ASD", "impinger"), ("ASD", "bulk")]


def _online_binned(D, value):
    """CFDC window values and AIDA points as 'binned' tables (instrument, Tbin, lv)."""
    iv = cfdc_values(D, value)
    c = iv.assign(Tbin=iv.T_K, lv=np.log10(iv.ns))[["instrument", "sample", "dust", "chamber", "Tbin", "lv", "flag"]]
    a = D["aida"]
    a = a[a[value] > 0]
    a = a.assign(Tbin=a.T_K, lv=np.log10(a[value]), instrument="AIDA")[["instrument", "sample", "dust", "Tbin", "lv"]]
    return c, a


def ns_fits(D, n_boot=1000):
    """Exponential (and two-segment) n_s fits for every data set where possible."""
    d = drop_blind(D)
    dfilt = D["drop_freezing"]
    dfilt = dfilt[dfilt.instrument == "FRIDGE-filter"]
    rows_i, rows_e, boots = [], [], {}
    for value in ("ns_bet", "ns_geo"):
        bb = A.bin_spectra(pd.concat([d, dfilt]), value)
        cfdc, aida = _online_binned(D, value)
        # ---- per instrument ----------------------------------------------
        for (inst, s), g in bb.groupby(["instrument", "sample"]):
            if g.Tbin.nunique() < 4:
                continue
            spec = samples()["samples"][s]
            prep = "filter" if inst == "FRIDGE-filter" else spec["prep"]
            f = A.fit_ns_exp(g.Tbin, g.lv)
            rows_i.append({"surface": value, "instrument": inst, "sample": s, "dust": spec["dust"],
                           "prep": prep, **f})
        for (inst, dust), g in cfdc.groupby(["instrument", "dust"]):
            if g.Tbin.round().nunique() < 2 or len(g) < 3:
                continue
            f = A.fit_ns_exp(g.Tbin, g.lv)
            # slope without the artefact-prone 253-K point (245 and 248 K only)
            gl = g[g.Tbin < 250.5]
            fl = A.fit_ns_exp(gl.Tbin, gl.lv) if gl.Tbin.round().nunique() >= 2 and len(gl) >= 2 else {}
            rows_i.append({"surface": value, "instrument": inst, "sample": "+".join(sorted(g["sample"].unique())),
                           "dust": dust, "prep": "CFDC (SSw 4-7.5 %)", **f,
                           "b_245_248": fl.get("b", np.nan), "b_245_248_se": fl.get("b_se", np.nan),
                           "n_245_248": len(gl)})
        for s, g in aida.groupby("sample"):
            f = A.fit_ns_exp(g.Tbin, g.lv)
            rows_i.append({"surface": value, "instrument": "AIDA", "sample": s, "dust": g.dust.iloc[0],
                           "prep": "AIDA expansion", **f})
        # ---- ensembles ---------------------------------------------------
        sets = []
        for dust, prep in GROUPS:
            s = IMP[dust] if prep == "impinger" else BULK[dust]
            g = bb[(bb["sample"] == s) & (bb.instrument != "FRIDGE-filter")]
            if value == "ns_geo" and prep == "bulk":
                continue
            sets.append((dust, f"drop freezing, {prep}", g, True))
        for dust in DUSTS:
            sets.append((dust, "CFDC (SSw 4-7.5 %)", cfdc[cfdc.dust == dust], False))
            sets.append((dust, "AIDA expansions", aida[aida.dust == dust], False))
            sets.append((dust, "AIDA, 251-254 K", aida[(aida.dust == dust) & (aida.Tbin > 250)], False))
            sets.append((dust, "AIDA, 244-247 K", aida[(aida.dust == dust) & (aida.Tbin < 250)], False))
        for dust, label, g, hinge in sets:
            g = g[np.isfinite(g.lv)]
            if g.Tbin.nunique() < 3:
                continue
            f = A.fit_ns_exp(g.Tbin, g.lv)
            row = {"surface": value, "dust": dust, "data": label, "n_instruments": g.instrument.nunique(), **f}
            if g.instrument.nunique() >= 3:
                bt = A.bootstrap_fits(g, n_boot=n_boot, hinge=hinge)
                boots[(value, dust, label)] = bt
                for c in ("a", "b", "log10ns250"):
                    row[f"{c}_p05"], row[f"{c}_p95"] = np.percentile(bt[f"exp_{c}"], [5, 95])
            if hinge:
                h = A.fit_ns_hinge(g.Tbin, g.lv)
                row.update({f"hinge_{k}": v for k, v in h.items()})
                if (value, dust, label) in boots and "hinge_T_break" in boots[(value, dust, label)]:
                    bt = boots[(value, dust, label)]
                    for c in ("T_break", "b_cold", "b_warm", "log10ns_break"):
                        row[f"hinge_{c}_p05"], row[f"hinge_{c}_p95"] = np.percentile(bt[f"hinge_{c}"].dropna(), [5, 95])
                row["delta_aic_hinge_vs_exp"] = h["aic"] - (f["n"] * np.log((f["rmse_log10"] * np.log(10)) ** 2) + 2 * 2)
            rows_e.append(row)
    ti, te = pd.DataFrame(rows_i), pd.DataFrame(rows_e)
    ti.to_csv(TABLES / "ns_fits_instrument.csv", index=False)
    te.to_csv(TABLES / "ns_fits_ensemble.csv", index=False)
    pd.DataFrame([{"reference": k, **v} for k, v in LIT.items()]).to_csv(TABLES / "ns_fits_literature.csv", index=False)
    RESULTS["ns_fits_ensemble"] = te.replace({np.nan: None}).to_dict("records")
    return ti, te, boots


def fig_ns_fits(D, fits=None):
    ti, te, boots = fits if fits is not None else ns_fits(D)
    d = drop_blind(D)
    bb = A.bin_spectra(d, "ns_bet")
    cfdc, aida = _online_binned(D, "ns_bet")
    fig = plt.figure(figsize=(7.2, 7.6))
    gs = fig.add_gridspec(2, 2, height_ratios=[1, 1.15], hspace=0.28, wspace=0.08)
    cols = {"impinger": P.PREP_COLOR["impinger"], "bulk": P.PREP_COLOR["bulk"],
            "CFDC (SSw 4-7.5 %)": P.CAT[5], "AIDA, 251-254 K": P.INK}
    e = te[te.surface == "ns_bet"]
    for k, dust in enumerate(DUSTS):
        ax = fig.add_subplot(gs[0, k])
        for prep in ("impinger", "bulk"):
            s = IMP[dust] if prep == "impinger" else BULK[dust]
            g = bb[bb["sample"] == s]
            ax.plot(g.Tbin, 10 ** g.lv, ".", color=cols[prep], ms=2.5, alpha=0.35)
            r = e[(e.dust == dust) & (e.data == f"drop freezing, {prep}")].iloc[0]
            T = np.linspace(r.T_min, r.T_max, 100)
            ax.plot(T, np.exp(r.a + r.b * (T - A.T0)), "--", color=cols[prep], lw=1.1)
            ax.plot(T, np.exp(A.hinge_eval(T, {k2[6:]: r[k2] for k2 in r.index if k2.startswith("hinge_")})),
                    "-", color=cols[prep], lw=1.8, label=f"{prep}: two-segment")
            bt = boots[("ns_bet", dust, f"drop freezing, {prep}")]
            cur = np.array([A.hinge_eval(T, {"T_break": q.hinge_T_break, "log10ns_break": q.hinge_log10ns_break,
                                             "b_cold": q.hinge_b_cold, "b_warm": q.hinge_b_warm})
                            for q in bt.itertuples() if np.isfinite(q.hinge_T_break)])
            ax.fill_between(T, np.exp(np.percentile(cur, 5, 0)), np.exp(np.percentile(cur, 95, 0)),
                            color=cols[prep], alpha=0.15, lw=0)
        for lab, gg in (("CFDC (SSw 4-7.5 %)", cfdc[cfdc.dust == dust]),
                        ("AIDA, 251-254 K", aida[(aida.dust == dust) & (aida.Tbin > 250)])):
            ax.plot(gg.Tbin, 10 ** gg.lv, "o" if "CFDC" in lab else "*", color=cols[lab],
                    ms=3 if "CFDC" in lab else 5, alpha=0.6, mew=0)
            r = e[(e.dust == dust) & (e.data == lab)]
            if len(r):
                r = r.iloc[0]
                T = np.linspace(r.T_min, r.T_max, 50)
                ax.plot(T, np.exp(r.a + r.b * (T - A.T0)), "-", color=cols[lab], lw=1.6, label=lab + ": exponential")
        ax.set_yscale("log")
        ax.set_ylim(1e1, 1e12)
        ax.set_xlim(236, 270)
        ax.set_xlabel("Temperature (K)")
        if k == 0:
            ax.set_ylabel("$n_{s,\\mathrm{BET}}$ (m$^{-2}$)")
        else:
            ax.tick_params(labelleft=False)
        ax.set_title(P.DUST_LABEL[dust], loc="left")
        P.panel_letter(ax, "ab"[k])
    h = [plt.Line2D([], [], color=cols["impinger"], lw=1.8, label="impinger, two-segment fit"),
         plt.Line2D([], [], color=cols["bulk"], lw=1.8, label="bulk, two-segment fit"),
         plt.Line2D([], [], color=P.INK2, ls="--", lw=1.1, label="single exponential fit"),
         plt.Line2D([], [], color=cols["CFDC (SSw 4-7.5 %)"], marker="o", ms=3, lw=1.6, label="CFDCs, exponential"),
         plt.Line2D([], [], color=P.INK, marker="*", ms=5, lw=1.6, label="AIDA 251-254 K, exponential")]
    fig.legend(handles=h, loc="upper center", ncol=3, bbox_to_anchor=(0.5, 0.965), fontsize=6.5)
    # one row per instrument; marker = sample, colour = preparation
    t = ti[(ti.surface == "ns_bet") & (ti.n >= 3)].copy()
    rows = [i for i in P.STYLE if i in set(t.instrument)]
    # colour = data type, shape = dust (circle ATD, square ASD); all symbols filled
    style = {(dust, prep): (c, {"ATD": "o", "ASD": "s"}[dust], True)
             for dust in DUSTS
             for prep, c in (("impinger", P.PREP_COLOR["impinger"]), ("bulk", P.PREP_COLOR["bulk"]),
                             ("filter", P.NEUTRAL_B), ("CFDC (SSw 4-7.5 %)", P.CAT[5]),
                             ("AIDA expansion", P.INK))}
    offs = {("ATD", "impinger"): -0.27, ("ATD", "bulk"): -0.09, ("ASD", "impinger"): 0.09, ("ASD", "bulk"): 0.27}
    for k, (col, xlab) in enumerate((("b", "slope $b$ (K$^{-1}$)"), ("log10ns250", "log$_{10}$ $n_{s,\\mathrm{BET}}$ at 250 K"))):
        ax = fig.add_subplot(gs[1, k])
        for i, inst in enumerate(rows):
            if i % 2 == 0:
                ax.axhspan(i - 0.5, i + 0.5, color="#f4f3ef", lw=0, zorder=0)
            for j, r in enumerate(t[t.instrument == inst].itertuples()):
                c, m, filled = style[(r.dust, r.prep)]
                yy = i + offs.get((r.dust, r.prep), (j - 0.5) * 0.3)
                v, se = getattr(r, col), getattr(r, col + "_se")
                ax.errorbar(v, yy, xerr=1.96 * se, fmt=m, color=c, ms=3.8, lw=0.8, capsize=0,
                            mfc=c if filled else "white", mew=0.9)
        for dust, ls in (("ATD", "-"), ("ASD", "--")):
            for prep in ("impinger", "bulk"):
                r = e[(e.dust == dust) & (e.data == f"drop freezing, {prep}")].iloc[0]
                ax.axvline(r[col], color=P.PREP_COLOR[prep], lw=0.9, ls=ls, alpha=0.6, zorder=1)
        if col == "b":
            ax.axvline(-0.517, color=P.CAT[5], lw=1.2, ls=":")
            ax.text(-0.517, -0.75, "Niemand / Ullrich", fontsize=6, color=P.CAT[5], ha="center")
            ax.set_xlim(-1.75, 0.6)
        ax.set_yticks(range(len(rows)))
        ax.set_yticklabels([P.label(i) for i in rows] if k == 0 else [], fontsize=6.5)
        ax.set_ylim(len(rows) - 0.5, -1.0)
        ax.set_xlabel(xlab)
        ax.grid(axis="y", visible=False)
        P.panel_letter(ax, "cd"[k])
    h2 = [plt.Line2D([], [], ls="none", marker="s", color=c, ms=5, label=l)
          for c, l in ((P.PREP_COLOR["impinger"], "drop freezing, impinger"), (P.PREP_COLOR["bulk"], "drop freezing, bulk"),
                       (P.NEUTRAL_B, "FRIDGE NAUA filters (immersion)"), (P.CAT[5], "CFDC (SS$_w$ 4-7.5 %)"),
                       (P.INK, "AIDA, 251-254 K"))]
    leg = fig.legend(handles=h2, loc="lower left", ncol=3, bbox_to_anchor=(0.03, -0.05), fontsize=6.3,
                     title="(c, d) colour: data type", title_fontsize=6.8, alignment="left")
    h3 = [plt.Line2D([], [], ls="none", marker="o", color=P.INK2, ms=5, label="ATD"),
          plt.Line2D([], [], ls="none", marker="s", color=P.INK2, ms=5, label="ASD"),
          plt.Line2D([], [], color=P.INK2, lw=0.9, label="ensemble fit, ATD"),
          plt.Line2D([], [], color=P.INK2, lw=0.9, ls="--", label="ensemble fit, ASD")]
    fig.legend(handles=h3, loc="lower right", ncol=2, bbox_to_anchor=(0.99, -0.05), fontsize=6.3,
               title="(c, d) shape: dust; vertical lines", title_fontsize=6.8, alignment="left")
    fig.add_artist(leg)
    fig.text(0.5, -0.075, "Error bars: 95 % least-squares intervals.", ha="center", fontsize=6.3, color=P.INK2)
    return P.save(fig, "fig11_ns_fits")


def table_ns_fits():
    te = pd.read_csv(TABLES / "ns_fits_ensemble.csv")
    lines = [r"\begin{tabular}{lllrrrrrr}", r"\tophline",
             r"Surface & Dust & Data & $T$ range (K) & $a$ & $b$ (K$^{-1}$) & log$_{10}\ns$(250\,K) & RMSE & $N_\mathrm{inst}$ \\",
             r"\middlehline"]
    for r in te.itertuples():
        def iv(c):
            lo, hi = getattr(r, f"{c}_p05", np.nan), getattr(r, f"{c}_p95", np.nan)
            return f" [{lo:.2f}, {hi:.2f}]" if np.isfinite(lo) else ""
        surf = "BET" if r.surface == "ns_bet" else "geo"
        lines.append(rf"{surf} & {r.dust} & {r.data.replace('%', chr(92) + '%')} & {r.T_min:.0f}--{r.T_max:.0f} & {r.a:.2f} & {r.b:.3f}{iv('b')} & {r.log10ns250:.2f}{iv('log10ns250')} & {r.rmse_log10:.2f} & {r.n_instruments} \\")
    for k, v in LIT.items():
        lines.append(rf"geo & desert dust & {k} & {v['T_min']:.0f}--{v['T_max']:.0f} & {v['a']:.2f} & {v['b']:.3f} & {(v['a'] + v['b'] * (250 - 273.15)) / np.log(10):.2f} & & \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_ns_fits_ensemble.tex").write_text("\n".join(lines))
    h = te[te.hinge_T_break.notna()] if "hinge_T_break" in te else te.iloc[:0]
    lines = [r"\begin{tabular}{lllrrrrr}", r"\tophline",
             r"Surface & Dust & Data & $T_b$ (K) & log$_{10}\ns(T_b)$ & $b_\mathrm{low}$ (K$^{-1}$) & $b_\mathrm{high}$ (K$^{-1}$) & RMSE \\",
             r"\middlehline"]
    for r in h.itertuples():
        def iv(c, f=".2f"):
            lo, hi = getattr(r, f"hinge_{c}_p05", np.nan), getattr(r, f"hinge_{c}_p95", np.nan)
            return f" [{lo:{f}}, {hi:{f}}]" if np.isfinite(lo) else ""
        surf = "BET" if r.surface == "ns_bet" else "geo"
        lines.append(rf"{surf} & {r.dust} & {r.data.split(', ')[1]} & {r.hinge_T_break:.1f}{iv('T_break', '.1f')} & {r.hinge_log10ns_break:.2f} & {r.hinge_b_cold:.3f}{iv('b_cold')} & {r.hinge_b_warm:.3f}{iv('b_warm')} & {r.hinge_rmse_log10:.2f} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_ns_fits_hinge.tex").write_text("\n".join(lines))
    ti = pd.read_csv(TABLES / "ns_fits_instrument.csv")
    ti = ti[ti.surface == "ns_bet"]
    order = {i: n for n, i in enumerate(P.STYLE)}
    lines = [r"\begin{tabular}{lllrrrrrr}", r"\tophline",
             r"Instrument & Sample & Data & $T$ range (K) & $a$ & $b$ (K$^{-1}$) & log$_{10}\nsbet$(250\,K) & RMSE & $b_{245\text{--}248}$ (K$^{-1}$) \\",
             r"\middlehline"]
    ti = ti.sort_values(["dust", "prep", "instrument"], key=lambda s: s.map(order) if s.name == "instrument" else s)

    def b248(r):
        b = getattr(r, "b_245_248", np.nan)
        if not np.isfinite(b):
            return "--"
        se = getattr(r, "b_245_248_se", np.nan)
        return f"{b:.3f}$\\pm${se:.3f}" if np.isfinite(se) and se > 0 else f"{b:.3f}"
    for r in ti.itertuples():
        lab = P.label(r.instrument) if r.instrument in P.STYLE else r.instrument
        lines.append(rf"{lab} & {r.sample} ({r.dust}) & {r.prep.replace('%', chr(92) + '%')} & {r.T_min:.0f}--{r.T_max:.0f} & {r.a:.2f}$\pm${r.a_se:.2f} & {r.b:.3f}$\pm${r.b_se:.3f} & {r.log10ns250:.2f} & {r.rmse_log10:.2f} & {b248(r)} \\")
    lines += [r"\bottomhline", r"\end{tabular}"]
    (TABLES / "tab_ns_fits_instrument.tex").write_text("\n".join(lines).replace("µ", r"$\mu$"))
