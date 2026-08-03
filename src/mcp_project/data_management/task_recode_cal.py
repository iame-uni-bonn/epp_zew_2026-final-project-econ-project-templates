"""Task to run stata recode_cal.do do file.

The fertility calendar tells me what happens in terms of contraception,
pregnancies, births and terminations each month. I can get additional
information (like current and total number of children at any point,
whether contraception failed, if a termination was likely planned or
spontaneous, ...) extracted from the existing variables and adding more
from the individual woman and child health files.

I tried to comply with the rules for complex data management by
disentangling the DHS data structure to fit my needs. Instead of having a
large amount of variables with structure in the names, I break them down
into their separate components. While the DHS data is stored at the
woman-survey date level, I need to extract a five year period from one
string variable and then make a dataset on the child-month level. While the
steps may not be entirely compliant with the three rules, I try to reduce
redundant information within one table by splitting them up and only
merging at the last step. However, since even the intermediate datasets are
used for direct analysis sometimes (e.g. descriptive statistics), they may
not be strictly adherent to the rules, in favour of reducing the amount of
separate tables I need to store, as the country files can get quite big and
I have more then the two countries added here for demonstration purposes.

Runs recode_cal.do and loops over every country listed in aid_dependency.dta.
Then it uses the reshaped calendar, the constant-variables files, the birth
and unwanted child files to make the final calendar.
"""

from pathlib import Path

from mcp_project.config import BLD, SRC
from mcp_project.data_management.aid_dependency import dep_countries, indep_countries
from mcp_project.data_management.task_clean_dhs_stata import run_stata_batch

DHS_CLEAN_DIR = BLD / "data" / "dhs_clean"
CAL_RESHAPED_DIR = BLD / "data" / "calendar" / "reshaped"
B3_DIR = BLD / "data" / "b3_correct_fert_births"
CHILD_UNWANTED_DIR = BLD / "data" / "child_unwanted"
CAL_DECODED_DIR = BLD / "data" / "calendar" / "decoded"

ALL_COUNTRIES = dep_countries + indep_countries


def task_recode_cal(
    script: Path = SRC / "data_management" / "stata" / "calendar" / "recode_cal.do",
    aid_dependency_path: Path = BLD / "data" / "aid_dependency.dta",
    reshaped_cal_files: list[Path] = [  # noqa: B006
        CAL_RESHAPED_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    dhs_clean_constvars_files: list[Path] = [  # noqa: B006
        DHS_CLEAN_DIR / f"{c}_constvars.dta" for c in ALL_COUNTRIES
    ],
    b3_correct_fert_births_files: list[Path] = [  # noqa: B006
        B3_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    child_unwanted_files: list[Path] = [  # noqa: B006
        CHILD_UNWANTED_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
    produces: list[Path] = [  # noqa: B006
        CAL_DECODED_DIR / f"{c}.dta" for c in ALL_COUNTRIES
    ],
) -> None:
    CAL_DECODED_DIR.mkdir(parents=True, exist_ok=True)
    run_stata_batch(script)
