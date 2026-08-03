"""Minimal example with only two countries for testing/demonstration purposes.

This is a sort of place-holder for this assignment, as the actual process to
defining a country's aid dependency status is not yet finalised. However, this
process will eventually produce a dta file containing the country name as DHS
code in a variable called v000 and the aid dependency status in binary form.
Therefore, I want this in a separate dta file, to already mimic the eventual
output form, and thus be able to add this easily into the tasks once it's
final.

Manually filling the dep_countries and indep_countries lists is only for
python practice and demonstration purposes. In the final project, this file
won't have to be created from scratch, but comes from aid spending
calculations.
"""

import pandas as pd

dep_countries = ["RW7"]
indep_countries = ["GM7"]


def aid_dependency() -> pd.DataFrame:
    countries = dep_countries + indep_countries
    aid_dep = [1] * len(dep_countries) + [0] * len(indep_countries)
    return pd.DataFrame({"v000": countries, "aid_dep": aid_dep})
