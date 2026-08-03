"""Functions building the DHS summary-statistics table by aid-dependency group.

Recoding of v133/v025/v190/v613 happens upstream in dhs_country_clean.do, so
the cleaned per-country files in bld/data/dhs_clean already contain the
recoded values. This module appends the cleaned country files, merges on the
aid-dependency status (aid_dep, labelled "High"/"Low"), and summarizes.
"""

from pathlib import Path
from typing import cast

import pandas as pd

SUMMARY_VARS: tuple[str, ...] = ("v012", "v133", "v025", "v613")
STATS: tuple[str, ...] = ("mean", "sd", "min", "max")
STAT_LABELS: dict[str, str] = {"mean": "Mean", "sd": "SD", "min": "Min", "max": "Max"}

DEPENDENCY_LABELS: dict[int, str] = {1: "High", 0: "Low"}


def get_variable_labels(country_paths: list[Path]) -> dict[str, str]:
    """Read the Stata variable labels for the summary variables.

    Variable labels are the same across countries (they come from the DHS
    questionnaire), so it is enough to read them from the first file.

    Args:
        country_paths (list[Path]): Paths to the cleaned per-country DHS files.

    Returns:
        dict[str, str]: Mapping from variable name (e.g. "v012") to its
        Stata variable label (e.g. "respondent's current age"), title-cased.

    """
    with pd.io.stata.StataReader(country_paths[0]) as reader:
        labels = reader.variable_labels()
    return {var: labels.get(var, var).strip().capitalize() for var in SUMMARY_VARS}


def append_country_files(country_paths: list[Path]) -> pd.DataFrame:
    frames: list[pd.DataFrame] = [
        cast("pd.DataFrame", pd.read_stata(path, convert_categoricals=False))
        for path in country_paths
    ]
    return pd.concat(frames, ignore_index=True)


def add_dependency_group(
    data: pd.DataFrame, aid_dependency: pd.DataFrame
) -> pd.DataFrame:

    merged = data.merge(aid_dependency, on="v000", how="left", validate="many_to_one")
    merged = (
        merged.copy()
    )  # defragment before adding a column (avoids PerformanceWarning)
    merged["dependency"] = merged["aid_dep"].map(DEPENDENCY_LABELS)
    return merged


def summary_by_dependency(data: pd.DataFrame) -> pd.DataFrame:

    results = {}
    for group in ("High", "Low"):
        subset = data.loc[data["dependency"] == group, list(SUMMARY_VARS)]
        stacked = pd.concat(
            {
                "mean": subset.mean(),
                "sd": subset.std(),
                "min": subset.min(),
                "max": subset.max(),
            },
        )
        stacked.index = stacked.index.reorder_levels([1, 0])
        results[group] = stacked

    table = pd.DataFrame(results)
    table.index.names = ["variable", "stat"]
    table = table.reindex(
        pd.MultiIndex.from_product([SUMMARY_VARS, STATS], names=["variable", "stat"]),
    )
    return table[["High", "Low"]]


def build_summary_table(
    country_paths: list[Path],
    aid_dependency: pd.DataFrame,
) -> pd.DataFrame:
    appended = append_country_files(country_paths)
    with_group = add_dependency_group(appended, aid_dependency)
    return summary_by_dependency(with_group)


def table_to_markdown(
    table: pd.DataFrame,
    variable_labels: dict[str, str] | None = None,
) -> str:
    """Format the summary table as Markdown, the format the template expects.

    Mirrors the escaping used in task_create_results_table
    (mcp_project.final.task_final_template) so it can be dropped into paper.md
    via a ``{table}``/``{include}`` block the same way estimation_results.md is.

    Args:
        table (pandas.DataFrame): Output of build_summary_table.
        variable_labels (dict[str, str] | None): Mapping from variable name
            (e.g. "v012") to a human-readable label (e.g. "Respondent's
            current age"), as produced by get_variable_labels. If None, the
            raw variable names are used.

    Returns:
        str: Markdown source for the table.

    """
    variable_labels = variable_labels or {}

    formatted = table.copy()
    for col in formatted.columns:
        formatted[col] = formatted[col].map(
            lambda x: "" if pd.isna(x) else f"{x:.2f}",
        )
    formatted = formatted.reset_index()

    formatted["variable"] = formatted["variable"].map(
        lambda v: variable_labels.get(v, v),
    )
    formatted["variable"] = formatted["variable"].mask(
        formatted["variable"].duplicated(),
        "",
    )
    formatted["stat"] = formatted["stat"].map(STAT_LABELS)

    formatted = formatted.rename(columns={"variable": "Variable", "stat": "Statistic"})

    # Escape special Markdown characters, as in task_create_results_table.
    for char in "|", "[", "]":
        escaped = f"\\{char}"
        formatted.columns = formatted.columns.str.replace(char, escaped, regex=False)

    return formatted.to_markdown(index=False)
