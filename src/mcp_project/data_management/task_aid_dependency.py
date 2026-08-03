"""Build the aid dependency lookup table as a Stata .dta file.

Saved as .dta so it can be merged directly onto Stata datasets later.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import aid_dependency


def task_build_aid_dependency(
    script: Path = SRC / "data_management" / "aid_dependency.py",
    produces: Path = BLD / "data" / "aid_dependency.dta",
) -> None:
    df = aid_dependency()
    df.to_stata(produces, write_index=False)
