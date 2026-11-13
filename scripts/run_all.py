"""Rebuild the database, all figures, tables and headline numbers.

    python scripts/run_all.py            # everything
    python scripts/run_all.py --quick    # fewer bootstrap replicates
"""
import argparse
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from fin02 import database, figures as F, plotting  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("--quick", action="store_true")
args = ap.parse_args()

t0 = time.time()
plotting.setup()
D = database.build()
steps = [
    ("timeline", lambda: F.fig_timeline(D)),
    ("size distributions", lambda: F.fig_size_distributions(D)),
    ("drop-freezing spectra", lambda: F.fig_drop_spectra(D)),
    ("agreement statistics", lambda: F.fig_agreement(D)),
]
for name, fn in steps:
    print(f"[{time.time() - t0:5.1f}s] {name}: {fn()}")
fits = F.two_population_fits(D, n_boot=60 if args.quick else 400)
for name, fn in [
    ("impinger vs bulk", lambda: F.fig_impinger_vs_bulk(D, fits)),
    ("CFDC scans", lambda: F.fig_cfdc_scans(D)),
    ("CFDC activated fraction", lambda: F.table_cfdc_activated_fraction(D)),
    ("CFDC scan rates", lambda: F.table_cfdc_scan_rates(D)),
    ("summary (BET)", lambda: F.fig_summary(D, fits, "ns_bet", "fig07_summary_bet")),
    ("summary (geometric)", lambda: F.fig_summary(D, fits, "ns_geo", "fig10_summary_geometric")),
    ("online vs drop", lambda: F.fig_ratios(D)),
    ("below water saturation", lambda: F.fig_below_saturation(D)),
    ("line losses", lambda: F.fig_line_losses(D)),
    ("conversion and blanks", lambda: F.fig_conversion_and_blanks(D)),
    ("blind vs open", lambda: F.fig_blind_vs_open(D)),
    ("cut-size sensitivity", lambda: F.fig_cutsize_sensitivity(D)),
    ("surface definition", lambda: F.surface_definition_stats(D)),
]:
    print(f"[{time.time() - t0:5.1f}s] {name}: {fn()}")
nsf = F.ns_fits(D, n_boot=150 if args.quick else 1000)
for name, fn in [
    ("n_s fits", lambda: F.fig_ns_fits(D, nsf)),
    ("n_s fit tables", F.table_ns_fits),
]:
    print(f"[{time.time() - t0:5.1f}s] {name}: {fn()}")
for t in (F.table_authors, F.write_zenodo_creators, F.table_instruments, F.table_two_pop, F.table_bias, F.table_cfdc, F.table_aerosol, F.table_aida):
    t()
F.write_results()
print(f"done in {time.time() - t0:.0f} s")
