*******************************************************************************
	* bring birth history (b_*) into long format to fit the calendar *
*******************************************************************************
use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/dhs_clean/`country'.dta", clear
keep caseid v00 v000 b3* b5* b7*

forval x = 1/9 {
	foreach v in 3 5 7 {
			rename b`v'_0`x' b`v'_`x'
	}
}

keep caseid v00 v000 *_1 *_2 *_3 *_4 *_5 *_6


* stores labels for each var ending in _1 *
foreach v of var*_1{
        local l`v' : variable label `v'
 }

reshape long b3_ b5_ b7_ , i(caseid v00 v000) j(child_id) string

* re-attach labels and rename *
foreach variable of var*{
	rename `variable' `variable'1
}
foreach x in caseid1 child_id1 v001 v0001 {
local y_`x' = regexr("`x'", "1", "")
rename `x' `y_`x''
}
foreach v of var*_1 {
	label var `v' "`l`v''"
}
foreach x of var*_1 {
local y_`x' = regexr("`x'", "_1", "")
rename `x' `y_`x''
}

duplicates drop caseid b3, force
drop if b3 == .
gen cmc = b3

save "bld/data/b3_correct_fert_births/`country'.dta", replace

}
