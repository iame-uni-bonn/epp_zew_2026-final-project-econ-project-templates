"""Define Mexico City Policy (MCP) periods.

In my previous Stata versions, I hardcoded the periods, which was probably
fine for this specific purpose, since they don't change (frequently), but I
wanted to try making it more "automatic".

Instead of hardcoding the MCP periods, the MCP status and presidential
periods, I only define the start of each MCP period and derive the other two
automatically from there.
"""

import pandas as pd

PRES_PERIOD_START_YEAR = 1981
PRES_PERIOD_END_YEAR = 2028
PRES_PERIOD_LENGTH = 4

MCP_PERIOD_START_YEARS = [1981, 1985, 1993, 2001, 2009, 2017, 2021, 2025]

_mcp_period_bins = [*MCP_PERIOD_START_YEARS, PRES_PERIOD_END_YEAR + 1]
MCP_PERIOD_LABELS = [
    f"{_mcp_period_bins[i]}-{_mcp_period_bins[i + 1] - 1}"
    for i in range(len(MCP_PERIOD_START_YEARS))
]

MCP_STATUS_LABELS = ["off", "on"]

DHS_SWITCH_BY_PRES_PERIOD = {
    "2009-2012": "BO",  # Bush to Obama
    "2017-2020": "OT",  # Obama to Trump
    "2021-2024": "TB",  # Trump to Biden
}


def assign_presidential_period(year: pd.Series) -> pd.Series:

    n_terms = (PRES_PERIOD_END_YEAR + 1 - PRES_PERIOD_START_YEAR) // PRES_PERIOD_LENGTH
    bins = [PRES_PERIOD_START_YEAR + i * PRES_PERIOD_LENGTH for i in range(n_terms + 1)]
    labels = [f"{bins[i]}-{bins[i + 1] - 1}" for i in range(n_terms)]
    return pd.cut(year, bins=bins, labels=labels, right=False, ordered=True)


def assign_mcp_period(year: pd.Series) -> pd.Series:

    return pd.cut(
        year, bins=_mcp_period_bins, labels=MCP_PERIOD_LABELS, right=False, ordered=True
    )


def assign_dhs_switch(presperiod: pd.Series) -> pd.Series:
    return presperiod.astype(object).map(DHS_SWITCH_BY_PRES_PERIOD)


def assign_mcp_status(mcp_period: pd.Series) -> pd.Series:

    period_index = mcp_period.cat.codes
    is_on = period_index % 2 == 1
    labels = pd.Series(is_on, index=mcp_period.index).map({False: "off", True: "on"})
    labels[period_index == -1] = None
    return pd.Series(
        pd.Categorical(labels, categories=MCP_STATUS_LABELS, ordered=True),
        index=mcp_period.index,
    )
