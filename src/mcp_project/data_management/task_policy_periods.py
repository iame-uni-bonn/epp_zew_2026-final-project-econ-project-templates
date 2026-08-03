"""Build a lookup table of policy period variables.

Runs the python file to make the presidential and MCP periods.
"""

from pathlib import Path

import pandas as pd

from mcp_project.config import BLD, SRC
from mcp_project.data_management.policy_periods import (
    PRES_PERIOD_END_YEAR,
    PRES_PERIOD_START_YEAR,
    assign_dhs_switch,
    assign_mcp_period,
    assign_mcp_status,
    assign_presidential_period,
)

FIRST_YEAR = PRES_PERIOD_START_YEAR
LAST_YEAR = PRES_PERIOD_END_YEAR


def task_build_policy_periods(
    script: Path = SRC / "data_management" / "policy_periods.py",
    produces: Path = BLD / "data" / "policy_periods.feather",
) -> None:
    df = pd.DataFrame({"year": range(FIRST_YEAR, LAST_YEAR + 1)})
    df["mcpperiod"] = assign_mcp_period(df["year"])
    df["mcp"] = assign_mcp_status(df["mcpperiod"])
    df["presperiod"] = assign_presidential_period(df["year"])
    df["dhs_switch"] = assign_dhs_switch(df["presperiod"])
    df.to_feather(produces)
