"""Task producing the DHS summary-statistics table by aid-dependency group."""

from pathlib import Path
from typing import cast

import pandas as pd

from mcp_project.config import BLD, DOCUMENTS, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.final.table_dependency import (
    build_summary_table,
    get_variable_labels,
    table_to_markdown,
)

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
ALL_COUNTRIES = dep_countries + indep_countries


def task_create_dependency_summary_table(
    script: Path = SRC / "final" / "table_dependency.py",
    country_paths: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    produces: Path = DOCUMENTS / "tables" / "dependency_summary.md",
) -> None:
    """Build and store the summary statistics table (mean, sd, min, max by group).

    Appends the cleaned per-country DHS files, merges in the aid-dependency
    status (aid_dep, taken directly from aid_dependency.dta and labelled
    "High"/"Low"), and computes summary stats by group. Written as Markdown,
    the format the template's paper.md/task_documents.py already handle.
    """
    aid_dependency = cast("pd.DataFrame", pd.read_stata(aid_dependency_path))

    table = build_summary_table(country_paths, aid_dependency)
    variable_labels = get_variable_labels(country_paths)
    markdown = table_to_markdown(table, variable_labels)

    produces.parent.mkdir(parents=True, exist_ok=True)
    produces.write_text(markdown)
