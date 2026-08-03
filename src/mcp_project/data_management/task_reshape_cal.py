"""Task running the Stata reshape_cal.do script.

The fertility calendar in the DHS data comes as one long string in a single
variable, with every letter representing one month. Depending on the month
of the interview, calendars have different numbers of letters. From this
string, I need to construct a dataset on the woman-month level for my
analysis.

Runs reshape_cal.do once. The do-file loops over every country listed in
aid_dependency.dta, reads that country's cleaned DHS file
(bld/data/dhs_clean/{country}.dta, produced by task_clean_dhs_stata.py), and
saves one reshaped fertility/contraception calendar file per country.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
CAL_RESHAPED_DIR = BLD / "data" / "calendar" / "reshaped"

ALL_COUNTRIES = dep_countries + indep_countries


def task_reshape_cal(
    script: Path = SRC / "data_management" / "stata" / "calendar" / "reshape_cal.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    dhs_clean_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        CAL_RESHAPED_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    """Reshape the fertility/contraception calendar into long format per country."""
    CAL_RESHAPED_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
