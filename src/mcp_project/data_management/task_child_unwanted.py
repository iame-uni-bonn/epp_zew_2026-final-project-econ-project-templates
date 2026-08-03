"""Task to run stata child_unwanted.do do file.

The DHS data has an indicator for whether a pregnancy was intended/wanted or
not, but it has many missings and is often only available for the last
birth. I need to infer from other "clues" (like birth control failing)
whether a pregnancy was wanted, in order to deduce whether a pregnancy
termination was spontaneous (miscarriage/stillbirth) or induced (abortion).

Runs child_unwanted.do once, loops over every country listed in
aid_dependency.dta, reads that country's cleaned DHS file, saves one
child-unwanted file per country.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
CHILD_UNWANTED_OUT_DIR = BLD / "data" / "child_unwanted"

ALL_COUNTRIES = dep_countries + indep_countries


def task_child_unwanted(
    script: Path = SRC / "data_management" / "stata" / "child_unwanted.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    dhs_clean_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        CHILD_UNWANTED_OUT_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    CHILD_UNWANTED_OUT_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
