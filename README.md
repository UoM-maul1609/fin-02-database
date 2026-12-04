# FIN-02 blind intercomparison: data and analysis

[![tests](https://github.com/UoM-maul1609/fin-02-database/actions/workflows/tests.yml/badge.svg)](https://github.com/UoM-maul1609/fin-02-database/actions/workflows/tests.yml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24789672.svg)](https://doi.org/10.5281/zenodo.24789672)

Reproducible analysis of the **formal (blind) intercomparison** of ice-nucleation
measurement techniques carried out during the second phase of the Fifth
International Workshop on Ice Nucleation (FIN-02), AIDA facility, Karlsruhe
Institute of Technology, March 2015.

Two dusts (Arizona Test Dust and an Argentinian soil dust, SDAr01) were
prepared by the referees and measured — without the participants knowing what
they were — by:

* **9 immersion-freezing (drop-freezing) techniques**, on impinger samples of
  the NAUA aerosol and on bulk suspensions of the weighed powder
  (BINARY, CSU-IS, KIT-CS, Leeds-µL-NIPI, M-AL, NCSU-CS, WISDOM, VODCA, FRIDGE);
* **7 continuous-flow diffusion chambers** sampling NAUA and AIDA
  (CSU-CFDC, ETH-PINC, KIT-INKA, SPIN-TROPOS, SPIN-MIT, PNNL-CIC, TAMU-CFDC);
* **2 filter/wafer methods** for deposition/condensation freezing
  (FRIDGE, DFPC-ISAC), and
* the **AIDA expansion cloud chamber**.

The repository contains every submitted data file, the campaign metadata, a
Python package that harmonises the submissions, and the manuscript.

## Quick start

```bash
conda env create -f environment.yml      # or: pip install -e ".[test]"
conda activate fin02
make figures      # builds data/processed/, figures/, tables/  (~3 min)
make test         # 29 regression / sanity tests
make paper        # paper/fin02_blind.pdf (needs a LaTeX installation)
```

`make quick` runs the same pipeline with fewer bootstrap replicates (~1 min).

## Repository layout

```
data/
  raw/                     every file submitted by the participants (unchanged)
    campaign_metadata/     sampling logs, experiment lists, file key, questionnaire
  metadata/
    instruments.yaml       instrument -> files -> sample mapping, people, references
    samples.yaml           blind key, impinger volumes/windows, bulk masses, SSA
  processed/               harmonised tidy tables (generated)
src/fin02/
  nasa_ames.py             tolerant reader for the submitted NASA-Ames files
  readers.py               one reader per instrument -> common tidy schema
  aerosol.py               NAUA/AIDA size distributions, time interpolation
  ns.py                    water->air conversion and n_s (BET and geometric)
  analysis.py              binning, ensemble statistics, two-population model, CFDC selection
  linelosses.py            sampling-line penetration
  figures.py               every figure and LaTeX table of the paper
  database.py              builds data/processed
scripts/run_all.py         end-to-end pipeline
tests/                     pytest suite
paper/                     manuscript (LaTeX), bibliography
figures/, tables/          generated outputs; tables/results.json holds every number quoted in the text
docs/data_issues.md        all corrections applied to submitted data
```

## Harmonised data

`data/processed/drop_freezing.csv` — one row per spectrum point:
`instrument, sample, run, T_K, inp_w (INP L-1 water), inp_a (INP m-3 air, common conversion),
inp_a_rep (as reported), ns_bet, ns_geo (m-2), *_lo/*_hi bounds, dust, prep, file`.

`data/processed/online.csv` — CFDC and filter data:
`instrument, sample, time_s, scan, T_K, SSw, inp (std m-3), breakthrough, ns_bet, ns_geo, S_ref, M_ref, ...`.

`data/processed/aida.csv` — AIDA expansions incl. activated fraction and n_s;
`data/processed/aerosol.csv` — NAUA/AIDA size-distribution summary.

## Key methodological choices

* Impinger INP per m³ of air are recomputed for **all** groups from INP per litre
  of water with the sampling-log volumes (37.0 mL / 3.13 m³ and 36.6 mL / 3.01 m³).
* `ns_bet = INP / (M × SSA_BET)` treats impinger and bulk samples identically;
  `ns_geo = INP / S` uses the SMPS+APS sphere-equivalent surface.
  **The BET SSA values (27.7 and 30.6 m² g⁻¹) were
  measured at KIT on the blind samples (±5 %; list circulated Feb 2016)** (`data/metadata/samples.yaml`).
* Spread statistics weight instruments equally (one value per instrument per 1-K bin).
* CFDCs are compared at SSw = 4–7.5 % (RHw ≈ 105 %), excluding droplet breakthrough;
  TAMU-CFDC uses the 5 µm cut; CSU-CFDC follows the operators' per-sample cut choice (channel 165 for NAUA, 3 µm for AIDA) and a 3–5 % SSw window for ATD at 253 K (`cfdc_window_overrides` in samples.yaml).

See `docs/data_issues.md` for every correction made to the submitted files.

## Data use

The data in `data/` were contributed by the FIN-02 blind-test participants, who
all agreed to their public release. They are licensed under the
[Creative Commons Attribution 4.0 International licence (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
(see `data/LICENSE`). If you use them, please cite the paper and the Zenodo
archive (https://doi.org/10.5281/zenodo.24789672).
The code in `src/`, `scripts/` and `tests/` is MIT-licensed (see `LICENSE`).

## Versions

Each version of the manuscript is tied to a git tag. Archive releases on
Zenodo (GitHub integration, metadata in `.zenodo.json`) and cite the concept
DOI in the paper.

* **v1.1.0 (2026-12-03)**: version submitted to Atmospheric Chemistry and Physics.
  - Co-author corrections: SPIN breakthrough limits applied to SPIN-TROPOS,
    lamina-spreading status of each CFDC, BET values measured at KIT on the
    blind samples, CFDC scan rates and activated fractions, author metadata.
* **v1.0.0 (2026-10-13)**: draft circulated to co-authors.
  - Python package `fin02`: readers for all 20 submitted data sets, common
    water-to-air conversion, BET and geometric n_s, time-matched aerosol surface.
  - Agreement statistics, two-population model, n_s(T) fits (single and
    two-segment exponential, per instrument and ensemble), CFDC comparison at
    SSw 4–7.5 %, sampling-line losses, sensitivity tests.
  - CSU-CFDC: the operators' per-sample optical threshold, and 104 % RH for ATD
    at 253 K, following P. DeMott and K. Suski.
  - Every correction applied to the submitted files is listed in
    `docs/data_issues.md`.

## Citation

See `CITATION.cff`. Overview of FIN-02: DeMott et al. (2018), AMT 11, 6231–6257,
doi:10.5194/amt-11-6231-2018.
