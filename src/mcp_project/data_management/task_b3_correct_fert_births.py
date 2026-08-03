"""Execute stata b3_correct_fert_births.do do file.

Births are recorded per woman, but I eventually need them to be on a
woman-month level to be merged to the fertility calendar. Additionally, I
have to handle the problem of twin births, which if untreated result in
merging errors.

The do file loops over every country listed in aid_dependency.dta, reads
that country's cleaned DHS file and saves one fertility-births file per
country.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
B3_OUT_DIR = BLD / "data" / "b3_correct_fert_births"

ALL_COUNTRIES = dep_countries + indep_countries


def task_b3_correct_fert_births(
    script: Path = SRC / "data_management" / "stata" / "b3_correct_fert_births.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    dhs_clean_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        B3_OUT_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    B3_OUT_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
