# Data issues found during harmonisation

All corrections are applied in code (`src/fin02/readers.py`, `ns.py`,
`data/metadata/*.yaml`); the files in `data/raw/` are unchanged.

| Data set | Issue | Treatment | Effect |
|---|---|---|---|
| Leeds µL-NIPI, impinger files (7 of 12) | Diluted arrays (×0.1, ×0.01) report INP per litre of the *diluted* water ("after dilution"); the per-m³-air column was already correct | Water values divided by the dilution factor (parsed from the header) | ×10–100 for those files; afterwards all 12 files reproduce the group's own air values exactly |
| WISDOM | "INP per m³ air" column low by 10³ (L vs m³) | Air values recomputed from water values | ×1000 |
| TAMU-CFDC, V2 (2016-11-01) | 25 March AIDA files labelled the other way round from V1 (comp1_V2 is the afternoon) | AIDA19 = `150325AIDAcomp2_V2.csv`, AIDA20 = `150325AIDAcomp1_V2.csv` (time stamps) | Changes the dust assigned to two TAMU files |
| TAMU-CFDC | 2 µm and 5 µm cut sizes | 5 µm primary, 2 µm in sensitivity test | 2 µm gives ×2.6 (ATD) and ×10 (ASD) |
| CSU-CFDC | Two optical thresholds; large aerosol in NAUA samples; small ice from evaporation section for ATD at 253 K (DeMott, 2020) | Operators' per-sample choice (Cutsize_Justification.xlsx): channel 165 for NAUA, 3 µm for AIDA (Aero_Flag points removed); ATD 253 K window SSw 3–5 % (≈104 % RH) | 3 µm gives ×2–3 vs channel 165 |
| M-AL | Group requested +2.5 K on all temperatures (e-mail 2016-07-20); two earlier versions had wrong units | +2.5 K applied; latest (Sept 2015 / Jan 2016) files used | — |
| VODCA | 2017-11-20 spreadsheet (with CIs) supersedes 2016 text files; M1/M2 values differ up to ×8; group's own water→air factor is 0.83 and 0.44 × the log value | Spreadsheet used; common conversion | — |
| KIT-CS, M-AL | Own water→air factor 2–8 % lower than log value | Common conversion | <8 % |
| FRIDGE-CS | Impinger results only per m³ air; bulk results per m³ water | Water conc. back-calculated with log volumes; bulk /1000 | — |
| ETH-PINC | Time relative to the AIDA/NAUA reference time | Converted using the reference time in each header | — |
| KIT-INKA | V1 reported SSw as a fraction; V2 (2016-06-24) states all data below breakthrough | V2 used | — |
| SPIN-TROPOS `Sample1_AIDA_02` | Malformed time stamp (fixed by C. Hoose, 2015) | Fixed file used | — |
| AIDA aerosol, AIDA19 | First size distribution (-9852 s) has half the surface of all later ones (chamber not yet mixed) | Excluded | — |
| NC State, Weizmann, CNR-ISAC, KIT AIDA, KIT CS | Header line counts off by one or more | Tolerant parser (keeps only full numeric rows of the dominant width) | — |
