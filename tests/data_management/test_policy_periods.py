"""Tests for policy_periods.py."""

import pandas as pd
import pytest

from mcp_project.data_management.policy_periods import (
    assign_mcp_period,
    assign_mcp_status,
    assign_presidential_period,
)


@pytest.mark.unit
def test_assign_mcp_period_known_years():
    year = pd.Series([1981, 1984, 1985, 1992, 1993, 2000, 2024, 2025, 2028])
    result = assign_mcp_period(year)
    expected = [
        "1981-1984",
        "1981-1984",
        "1985-1992",
        "1985-1992",
        "1993-2000",
        "1993-2000",
        "2021-2024",
        "2025-2028",
        "2025-2028",
    ]
    assert list(result.astype(object)) == expected
    assert result.cat.ordered


@pytest.mark.unit
def test_assign_mcp_status_alternates_starting_off():
    year = pd.Series([1981, 1985, 1993, 2001, 2009, 2017, 2021, 2025])
    mcp_period = assign_mcp_period(year)
    result = assign_mcp_status(mcp_period)
    expected = ["off", "on", "off", "on", "off", "on", "off", "on"]
    assert list(result.astype(object)) == expected
    assert list(result.categories) == ["off", "on"]
    assert result.ordered


@pytest.mark.unit
def test_assign_presidential_period_known_years():
    year = pd.Series([1981, 1984, 1985, 2024, 2025, 2028])
    result = assign_presidential_period(year)
    expected = [
        "1981-1984",
        "1981-1984",
        "1985-1988",
        "2021-2024",
        "2025-2028",
        "2025-2028",
    ]
    assert list(result.astype(object)) == expected
    assert result.cat.ordered
