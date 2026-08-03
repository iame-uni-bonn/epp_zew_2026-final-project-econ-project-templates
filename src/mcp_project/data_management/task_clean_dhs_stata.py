"""Run dhs_country_clean.do for every country.

Loops over every country listed in aid_dependency.dta and cleans each one,
so this task reruns whenever the do-file changes, aid_dependency.dta changes
(e.g. a country was added or removed), or any individual country's raw file
changes.

The project is still very much in progress, so I wanted a way to
automatically run everything for a newly added country. Also, since the aid
dependency may be coded relatively, it is possible that adding or removing
countries changes the status of existing countries, which I then want to be
rerun as well to catch these changes.
"""

import shutil
import subprocess
from pathlib import Path

from mcp_project.config import BLD, ROOT, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries

STATA_EXECUTABLE = "/Applications/Stata/StataBE.app/Contents/MacOS/StataBE"

DHS_RAW_DIR = SRC / "data" / "DHS"
DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
LOG_DIR = BLD / "logs"

ALL_COUNTRIES = dep_countries + indep_countries


def run_stata_batch(script: Path) -> None:

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    default_log = ROOT / f"{script.stem}.log"
    subprocess.run(
        [STATA_EXECUTABLE, "-b", "do", str(script)],
        check=True,
        cwd=ROOT,
    )
    if default_log.exists():
        shutil.move(str(default_log), str(LOG_DIR / default_log.name))


def task_clean_dhs_stata(
    script: Path = SRC / "data_management" / "stata" / "dhs_country_clean.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    raw_files: list[Path] = [  # noqa: B006
        DHS_RAW_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}{suffix}.dta"
        for c in ALL_COUNTRIES
        for suffix in ("", "_constvars")
    ],
) -> None:
    DHS_CLEAN_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
