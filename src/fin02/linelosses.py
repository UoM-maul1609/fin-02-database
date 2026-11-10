"""Sampling-line penetration for the NAUA/AIDA aerosol (Baron & Willeke style).

Penetration through a straight horizontal tube for laminar flow combines

* diffusion (Gormley & Kennedy, 1949),
* gravitational settling in a horizontal tube (Heyder & Gebhart, 1977), and
* inertial deposition in bends (Pui et al., 1987, laminar),

and is evaluated for each sampling configuration reported in the referee
questionnaire.  The result is applied to the measured surface-area
distribution to give the fraction of aerosol surface that reaches each
instrument.
"""
from __future__ import annotations

import numpy as np

KB = 1.380649e-23
G = 9.81


def air_props(T=293.15, p=99000.0):
    mu = 1.716e-5 * (T / 273.15) ** 1.5 * (273.15 + 110.4) / (T + 110.4)
    rho = p / (287.05 * T)
    mfp = 0.0665e-6 * (101325 / p) * (T / 293.15)
    return mu, rho, mfp


def cunningham(d, mfp):
    kn = 2 * mfp / d
    return 1 + kn * (1.142 + 0.558 * np.exp(-0.999 / kn))


def penetration(d, L, D, Q_lpm, n_bends=0, angle_deg=90.0, rho_p=2600.0, T=293.15, p=99000.0):
    """Fraction of particles of diameter ``d`` (m) penetrating a tube.

    L tube length (m), D inner diameter (m), Q flow (L/min).
    """
    d = np.asarray(d, float)
    mu, rho, mfp = air_props(T, p)
    Q = Q_lpm / 1000.0 / 60.0
    U = Q / (np.pi * D ** 2 / 4)
    Cc = cunningham(d, mfp)
    # diffusion
    Dif = KB * T * Cc / (3 * np.pi * mu * d)
    mu_d = np.pi * Dif * L / Q
    P_diff = np.where(mu_d < 0.009,
                      1 - 2.56 * mu_d ** (2 / 3) + 1.2 * mu_d + 0.1767 * mu_d ** (4 / 3),
                      0.819 * np.exp(-3.657 * mu_d) + 0.097 * np.exp(-22.3 * mu_d)
                      + 0.032 * np.exp(-57 * mu_d))
    # gravitational settling, horizontal tube
    vts = rho_p * d ** 2 * G * Cc / (18 * mu)
    eps = 0.75 * L * vts / (D * U)
    eps = np.clip(eps, 0, 1)
    P_grav = 1 - (2 / np.pi) * (2 * eps * np.sqrt(1 - eps ** (2 / 3)) - eps ** (1 / 3)
                                * np.sqrt(1 - eps ** (2 / 3)) + np.arcsin(eps ** (1 / 3)))
    # bends (laminar, Pui et al. 1987)
    Stk = rho_p * d ** 2 * Cc * U / (18 * mu * D)
    P_bend = np.clip(1 - Stk * np.deg2rad(angle_deg), 0, 1) ** n_bends
    Re = rho * U * D / mu
    return P_diff * P_grav * P_bend, Re


# Sampling configurations.  "source" records where each number comes from.
CONFIGS = {
    "pessimistic configuration": dict(L=5.0, D=0.010, Q_lpm=5.0, n_bends=1,
                                    source="upper-bound case of the 2020 draft"),
    "CSU-CFDC": dict(L=1.0, D=0.0046, Q_lpm=1.5, n_bends=0,
                     source="questionnaire: 1 m of 1/4-in. conductive tube, no bends; flow assumed"),
    "TAMU-CFDC": dict(L=2.8, D=0.0046, Q_lpm=1.0, n_bends=2,
                      source="questionnaire: 2.8 m, 2 bends; diameter and flow assumed"),
    "PNNL-CIC": dict(L=1.0, D=0.0046, Q_lpm=1.0, n_bends=0,
                     source="questionnaire: ~100 cm conductive silicone tube, no bend; flow assumed"),
    "SPIN-TROPOS": dict(L=2.0, D=0.0046, Q_lpm=1.0, n_bends=1,
                        source="questionnaire: 1 L/min on a shared line; length assumed"),
    "FRIDGE-dep": dict(L=1.0, D=0.0046, Q_lpm=1.15, n_bends=1,
                       source="questionnaire: ~1 m, one 90-degree bend; flow from file header"),
    "FRIDGE-filter": dict(L=0.5, D=0.0046, Q_lpm=7.72, n_bends=0,
                          source="questionnaire: ~0.5 m on top of NAUA; flow from file header"),
    "Impinger": dict(L=1.0, D=0.0095, Q_lpm=12.5, n_bends=1,
                     source="offline tables: 12.5 L/min; length and diameter assumed"),
}


def surface_penetration(sd, cfg):
    """Fraction of total surface penetrating, for a size distribution ``sd``.

    ``sd`` needs columns d_um and dSdlogd (KIT SMPS+APS combined distribution).
    """
    from .readers import merged_sd
    s = merged_sd(sd)
    d = s.d_um.to_numpy() * 1e-6
    w = s.dSdlogd.to_numpy()
    lnd = np.log10(d)
    P, Re = penetration(d, cfg["L"], cfg["D"], cfg["Q_lpm"], cfg.get("n_bends", 0))
    tot = np.trapezoid(w, lnd)
    return float(np.trapezoid(w * P, lnd) / tot), float(np.max(Re))
