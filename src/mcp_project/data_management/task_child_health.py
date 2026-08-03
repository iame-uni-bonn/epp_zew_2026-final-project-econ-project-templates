"""To run stata child_health.do do file.

In the DHS data, some data is on the women level at interview time, some on
the child level at time of birth. I eventually need all data on backwards
looking month level. The do file prepares the child health data for merge on
this level.

Runs child_health.do looping over every country listed in aid_dependency.dta,
reads that country's cleaned DHS file and saves one child-health file per
country.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
CHILD_HEALTH_OUT_DIR = BLD / "data" / "child_health"

ALL_COUNTRIES = dep_countries + indep_countries


def task_child_health(
    script: Path = SRC / "data_management" / "stata" / "child_health.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    dhs_clean_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        CHILD_HEALTH_OUT_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    CHILD_HEALTH_OUT_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
