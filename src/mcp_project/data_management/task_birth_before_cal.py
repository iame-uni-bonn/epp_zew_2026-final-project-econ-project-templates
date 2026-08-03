"""Run stata birth_before_cal.do do file.

I want to know (from the women level file) how many children a woman has at
any time of the fertility calendar and how many births she has had before
the recording start of the fertility calendar.

Loops over every country listed in aid_dependency.dta, reads that country's
cleaned DHS file (bld/data/dhs_clean/{country}.dta, saves one
births-before-calendar file per country.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
BIRTH_BEFORE_CAL_OUT_DIR = BLD / "data" / "birth_before_cal"

ALL_COUNTRIES = dep_countries + indep_countries


def task_birth_before_cal(
    script: Path = SRC / "data_management" / "stata" / "birth_before_cal.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    dhs_clean_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        BIRTH_BEFORE_CAL_OUT_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    BIRTH_BEFORE_CAL_OUT_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
