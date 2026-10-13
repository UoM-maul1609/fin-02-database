"""Conversion of INP concentrations to ice-nucleation active site density n_s.

Two surface-area definitions are carried through the analysis:

``ns_bet``  surface = aerosol (or suspended) mass x BET specific surface area.
            This is the only definition that can be applied identically to
            the bulk suspensions (where only the dust mass is known) and to
            airborne / impinger samples, so it is the primary metric for
            the impinger-versus-bulk comparison (as in the 2016-2020 analysis).
``ns_geo``  surface = geometric (sphere-equivalent) surface from the
            SMPS+APS size distribution.  Used for comparison with
            literature parameterisations derived the same way.

Units: INP per m3 (air) or per L (water); surfaces in m2 m-3; n_s in m-2.
"""
from __future__ import annotations

import numpy as np
import pandas as pd

from . import aerosol as aer
from .config import samples


def _ssa_m2_kg(dust):
    return samples()["dusts"][dust]["ssa_bet_m2_g"] * 1000.0


def bulk_concentration_kg_m3(sample):
    s = samples()["samples"][sample]
    return s["dust_mass_g"] / s["water_mass_g"] * 1000.0     # kg dust per m3 water


def water_to_air(sample):
    """L of impinger water per m3 of sampled air (offline tables)."""
    s = samples()["samples"][sample]
    return s["water_volume_mL"] / 1000.0 / s["air_volume_m3"]


def drop_freezing_ns(drop: pd.DataFrame, table=None) -> pd.DataFrame:
    """Add common-conversion air concentrations and n_s to drop-freezing data."""
    tab = aer.aerosol_table() if table is None else table
    smp = samples()["samples"]
    out = []
    for (inst, sample), g in drop.groupby(["instrument", "sample"], sort=False):
        g = g.copy()
        spec = smp[sample]
        dust, prep = spec["dust"], spec["prep"]
        ssa = _ssa_m2_kg(dust)
        g["dust"], g["prep"] = dust, prep
        g["blind"] = spec.get("blind", True)
        if prep == "impinger" and inst != "FRIDGE-filter":
            k = water_to_air(sample)
            if g.inp_w.isna().all():                      # FRIDGE-CS: air only
                for c in ("", "_lo", "_hi"):
                    g["inp_w" + c] = g["inp_a_rep" + c] / k
                g["inp_w_backcalc"] = True
            else:
                g["inp_w_backcalc"] = False
            a = aer.impinger_aerosol(sample, table=tab)
            for c in ("", "_lo", "_hi"):
                g["inp_a" + c] = g["inp_w" + c] * k
                g["ns_geo" + c] = g["inp_a" + c] / a["S_mean"]
                g["ns_bet" + c] = g["inp_a" + c] / (a["M_mean"] * ssa)
            g["S_ref"], g["M_ref"] = a["S_mean"], a["M_mean"]
        elif inst == "FRIDGE-filter":
            # filter sampled for a short window; use NAUA aerosol at that time
            t0 = g["t_start"].map(aer.hms)
            t1 = g["t_end"].map(aer.hms)
            tm = 0.5 * (t0 + t1)
            a = aer.naua_at(tm.to_numpy(), [int(sample[4:])], table=tab)
            S = a.S_m2m3.to_numpy() / samples()["naua_std_factor"]
            M = a.M_kgm3.to_numpy() / samples()["naua_std_factor"]
            for c in ("", "_lo", "_hi"):
                g["inp_a" + c] = g["inp_a_rep" + c]
                g["ns_geo" + c] = g["inp_a" + c] / S
                g["ns_bet" + c] = g["inp_a" + c] / (M * ssa)
            g["S_ref"], g["M_ref"] = S, M
        elif prep == "blank":
            for c in ("", "_lo", "_hi"):
                g["ns_bet" + c] = np.nan
                g["ns_geo" + c] = np.nan
        else:  # bulk suspension
            C = bulk_concentration_kg_m3(sample)
            for c in ("", "_lo", "_hi"):
                g["ns_bet" + c] = g["inp_w" + c] * 1000.0 / (C * ssa)
                g["ns_geo" + c] = np.nan
            g["M_ref"] = C
        out.append(g)
    df = pd.concat(out, ignore_index=True)
    # clean: positive, finite values only; lower bounds clipped at 1 % of value
    df = df[np.isfinite(df.T_K) & (df.inp_w.fillna(df.get("inp_a", np.nan)) > 0)]
    for base in ("inp_w", "inp_a", "ns_bet", "ns_geo"):
        lo = base + "_lo"
        if lo in df:
            df.loc[df[lo] <= 0, lo] = 0.01 * df.loc[df[lo] <= 0, base]
    return df.reset_index(drop=True)


def _aida_std_factor(sample):
    s = samples()["samples"][sample]
    return (s["T0_K"] / 273.15) * (1013.25 / s["p0_hPa"])


def online_ns(on: pd.DataFrame, table=None) -> pd.DataFrame:
    """Add aerosol surface at measurement time and n_s for CFDC/filter data."""
    tab = aer.aerosol_table() if table is None else table
    smp = samples()["samples"]
    fac_naua = samples()["naua_std_factor"]
    out = []
    for (inst, sample), g in on.groupby(["instrument", "sample"], sort=False):
        g = g.copy()
        spec = smp[sample]
        g["dust"], g["chamber"] = spec["dust"], spec["chamber"]
        ssa = _ssa_m2_kg(spec["dust"])
        t = g["time_s"].to_numpy(float)
        if spec["chamber"] == "NAUA":
            a = aer.naua_at(t, spec["aerosol_exp"], table=tab)
            S = a.S_m2m3.to_numpy() / fac_naua
            M = a.M_kgm3.to_numpy() / fac_naua
        else:
            exp = int(sample[4:])
            if np.all(np.isnan(t)):   # filter without time: use pre-expansion SD
                pre = aer.aida_pre_expansion(exp, tab)
                S = np.full(len(g), pre.S_m2m3)
                M = np.full(len(g), pre.M_kgm3)
                ex = np.zeros(len(g), bool)
            else:
                a = aer.aida_at(t, exp, table=tab)
                S, M, ex = a.S_m2m3.to_numpy(), a.M_kgm3.to_numpy(), a.extrap.to_numpy()
            f = _aida_std_factor(sample)
            S, M = S / f, M / f
        g["S_ref"], g["M_ref"] = S, M
        for c in ("", "_lo", "_hi"):
            g["ns_geo" + c] = g["inp" + c] / S
            g["ns_bet" + c] = g["inp" + c] / (M * ssa)
        if "inp_alt" in g:
            g["ns_bet_alt"] = g["inp_alt"] / (M * ssa)
            g["ns_geo_alt"] = g["inp_alt"] / S
        out.append(g)
    df = pd.concat(out, ignore_index=True)
    for base in ("ns_bet", "ns_geo"):
        bad = df[base + "_lo"] <= 0
        df.loc[bad, base + "_lo"] = 0.01 * df.loc[bad, base]
    df["RHw"] = 100.0 + df["SSw"]
    return df


def aida_ns(aida: pd.DataFrame, table=None) -> pd.DataFrame:
    """n_s from AIDA expansions using the activated fraction.

    f_ice = INP / N_aer (both per std m3, N_aer = dilution-corrected total
    aerosol in the AIDA file), and n_s = -ln(1 - f_ice) / A, with the mean
    particle surface A = S/N (geometric) or (M/N) x SSA (BET) from the last
    size distribution before the expansion.
    """
    tab = aer.aerosol_table() if table is None else table
    smp = samples()["samples"]
    out = []
    for sample, g in aida.groupby("sample"):
        g = g.copy()
        exp = int(sample[4:])
        pre = aer.aida_pre_expansion(exp, tab)
        dust = smp[sample]["dust"]
        ssa = _ssa_m2_kg(dust)
        A_geo = pre.S_m2m3 / pre.N_m3
        A_bet = pre.M_kgm3 / pre.N_m3 * ssa
        g["dust"] = dust
        for c in ("", "_lo", "_hi"):
            f = np.clip(g["inp" + c] / g["n_aer"], 0, 0.999)
            g["fice" + c] = f
            g["ns_geo" + c] = -np.log1p(-f) / A_geo
            g["ns_bet" + c] = -np.log1p(-f) / A_bet
        g["A_geo"], g["A_bet"] = A_geo, A_bet
        out.append(g)
    return pd.concat(out, ignore_index=True)
