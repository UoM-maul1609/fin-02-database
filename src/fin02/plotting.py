"""Shared figure style and fixed instrument -> (colour, marker) encoding.

Identity is always carried by colour *and* marker shape (more than eight
instruments share some panels, so colour alone is never relied upon), and the
mapping is fixed so an instrument looks the same in every figure.
"""
from __future__ import annotations

import matplotlib as mpl
import numpy as np
import matplotlib.pyplot as plt

from .config import FIGURES, instruments

# validated categorical order (dataviz reference palette, light mode)
CAT = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100", "#e87ba4", "#008300", "#6250d6", "#e34948"]
INK = "#0b0b0b"
INK2 = "#52514e"
MUTED = "#898781"
GRID = "#e1e0d9"
NEUTRAL_A = "#3d3c3a"
NEUTRAL_B = "#8f8d87"

STYLE = {
    # drop-freezing instruments
    "BINARY": (CAT[0], "o"), "CSU-IS": (CAT[1], "s"), "KIT-CS": (CAT[2], "D"),
    "Leeds-NIPI": (CAT[3], "^"), "M-AL": (CAT[4], "v"), "NCSU-CS": (CAT[5], "P"),
    "WISDOM": (CAT[6], "X"), "VODCA": (CAT[7], "<"), "FRIDGE-CS": (NEUTRAL_A, ">"),
    "FRIDGE-filter": (NEUTRAL_B, "h"),
    # online instruments
    "CSU-CFDC": (CAT[0], "o"), "ETH-PINC": (CAT[1], "s"), "KIT-INKA": (CAT[2], "D"),
    "SPIN-TROPOS": (CAT[3], "^"), "SPIN-MIT": (CAT[4], "v"), "PNNL-CIC": (CAT[5], "P"),
    "TAMU-CFDC": (CAT[6], "X"), "DFPC-ISAC": (CAT[7], "h"), "FRIDGE-dep": (NEUTRAL_A, ">"),
    "AIDA": (INK, "*"),
}

PREP_COLOR = {"impinger": "#e34948", "bulk": "#2a78d6", "filter": NEUTRAL_B}
DUST_LABEL = {"ATD": "Arizona Test Dust (ATD)", "ASD": "Argentinian soil dust (ASD)"}


def label(inst):
    return instruments()[inst]["label"]


def color(inst):
    return STYLE[inst][0]


def marker(inst):
    return STYLE[inst][1]


def setup():
    mpl.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 8.5,
        "axes.titlesize": 9,
        "axes.labelsize": 8.5,
        "axes.edgecolor": "#c3c2b7",
        "axes.labelcolor": INK,
        "axes.linewidth": 0.8,
        "axes.grid": True,
        "grid.color": GRID,
        "grid.linewidth": 0.5,
        "axes.axisbelow": True,
        "xtick.color": INK2,
        "ytick.color": INK2,
        "xtick.labelsize": 7.5,
        "ytick.labelsize": 7.5,
        "legend.fontsize": 7,
        "legend.frameon": False,
        "lines.linewidth": 1.5,
        "lines.markersize": 4.5,
        "figure.dpi": 150,
        "savefig.dpi": 300,
        "savefig.bbox": "tight",
        "axes.spines.top": False,
        "axes.spines.right": False,
        "text.color": INK,
    })


def panel_letter(ax, letter, x=-0.02, y=1.02):
    ax.text(x, y, f"({letter})", transform=ax.transAxes, fontsize=9, fontweight="bold",
            ha="right", va="bottom", color=INK)


def _fix_log_axis(axis):
    """One labelled major tick per decade (every second decade labelled when
    the axis spans more than eleven), minor ticks at 2-9 for short ranges."""
    from matplotlib import ticker
    if axis.get_scale() != "log" or not isinstance(axis.get_major_locator(), ticker.LogLocator):
        return
    lo, hi = sorted(axis.get_view_interval())
    if lo <= 0:
        return
    span = np.log10(hi) - np.log10(lo)
    axis.set_major_locator(ticker.LogLocator(base=10, numticks=100))
    step = 2 if span > 11.5 else 1
    def fmt(v, _):
        e = int(round(np.log10(v)))
        return f"$10^{{{e}}}$" if e % step == 0 else ""
    axis.set_major_formatter(ticker.FuncFormatter(fmt))
    if span <= 4.5:
        axis.set_minor_locator(ticker.LogLocator(base=10, subs=np.arange(2, 10), numticks=200))
    else:
        axis.set_minor_locator(ticker.NullLocator())
    axis.set_minor_formatter(ticker.NullFormatter())


def fix_log_axes(fig):
    for ax in fig.axes:
        _fix_log_axis(ax.xaxis)
        _fix_log_axis(ax.yaxis)


CHAMBER_TITLE = "Symbol fill (CFDCs)"


def chamber_handles(ms=5):
    """Legend entries explaining the filled/open convention for CFDC data."""
    return [plt.Line2D([], [], ls="none", marker="o", color=INK2, mfc=INK2, ms=ms,
                       label="filled: sampled from NAUA"),
            plt.Line2D([], [], ls="none", marker="o", color=INK2, mfc="white", mew=0.9, ms=ms,
                       label="open: sampled from AIDA")]


def save(fig, name):
    fix_log_axes(fig)
    for ext in ("pdf", "png"):
        fig.savefig(FIGURES / f"{name}.{ext}")
    plt.close(fig)
    return FIGURES / f"{name}.pdf"
