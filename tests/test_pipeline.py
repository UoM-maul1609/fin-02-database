"""Regression and sanity tests for the FIN-02 blind-test pipeline.

Run with:  pytest -q
"""
import numpy as np
import pandas as pd
import pytest

from fin02 import aerosol as aer
from fin02 import analysis as A
from fin02 import linelosses as LL
from fin02 import ns
from fin02.config import instruments, samples
from fin02.nasa_ames import read_nasa_ames
from fin02.config import RAW
from fin02.readers import load_all, load_instrument


@pytest.fixture(scope="module")
def drop():
    return ns.drop_freezing_ns(pd.concat([load_all("drop"), load_all("drop_filter")]))


@pytest.mark.parametrize("inst", list(instruments()))
def test_every_instrument_loads(inst):
    df = load_instrument(inst, instruments()[inst])
    assert len(df) > 0
    assert df.T_K.dropna().between(230, 280).all()


def test_nasa_ames_header_count():
    na = read_nasa_ames(RAW / "Bielefeld" / "FIN02-2015-03-24_BINARY_FIN02-22-E_r00.txt")
    assert na.nlhead == 35
    assert na.data.shape[1] == 9


def test_offline_conversion_factor():
    # 37 mL of impinger water for 3.13 m3 of air (Table I9 of the offline tables)
    assert ns.water_to_air("NAUA22") == pytest.approx(0.01182, rel=1e-3)


def test_reported_air_values_consistent_after_dilution_fix(drop):
    """All groups except VODCA / KIT-CS / M-AL used exactly the offline factor."""
    d = drop[drop["sample"].isin(["NAUA22", "NAUA24"])]
    for inst in ("BINARY", "CSU-IS", "Leeds-NIPI", "NCSU-CS", "WISDOM"):
        g = d[d.instrument == inst]
        r = (g.inp_a_rep / g.inp_a).dropna()
        assert np.median(r) == pytest.approx(1.0, rel=0.02), inst


def test_bulk_concentration():
    # 2.0978 g ATD in 226.14 g water -> 9.28 kg m-3
    assert ns.bulk_concentration_kg_m3("M2") == pytest.approx(9.2766, rel=1e-3)


def test_impinger_aerosol_positive():
    for s in ("NAUA22", "NAUA24"):
        a = aer.impinger_aerosol(s)
        assert 1e-4 < a["S_mean"] < 1e-1
        ssa_geo = a["S_mean"] / a["M_mean"] / 1000
        assert 1 < ssa_geo < 10       # m2 g-1, sphere-equivalent


def test_ns_bet_definition(drop):
    g = drop[(drop.instrument == "CSU-IS") & (drop["sample"] == "M2")].iloc[0]
    C = ns.bulk_concentration_kg_m3("M2")
    ssa = samples()["dusts"]["ATD"]["ssa_bet_m2_g"] * 1000
    assert g.ns_bet == pytest.approx(g.inp_w * 1000 / (C * ssa))


def test_tamu_files_mapped_by_time():
    df = load_instrument("TAMU-CFDC", instruments()["TAMU-CFDC"])
    t19 = df[df["sample"] == "AIDA19"].time_s
    t20 = df[df["sample"] == "AIDA20"].time_s
    assert t19.max() < 12.2 * 3600 < t20.min()


def test_penetration_limits():
    P, _ = LL.penetration(np.array([1e-7, 1e-6, 1e-5]), 1.0, 0.0046, 1.0)
    assert np.all((P >= 0) & (P <= 1))
    assert P[1] > 0.95


def test_two_population_recovers_synthetic():
    T = np.arange(245, 266, 1.0)
    p = (100.0, -0.36, 260.0, -0.95)
    bulk = pd.DataFrame({"Tbin": T, "lv": A.two_pop(T, p) / np.log(10), "instrument": "x"})
    imp = pd.DataFrame({"Tbin": T, "lv": A.two_pop(T, p, 20.0, 1.5) / np.log(10), "instrument": "x"})
    f = A.fit_two_population(bulk, imp)
    assert f["f1"] == pytest.approx(20.0, rel=0.05)
    assert f["f2"] == pytest.approx(1.5, rel=0.1)
    assert f["rmse_log10"] < 1e-3
