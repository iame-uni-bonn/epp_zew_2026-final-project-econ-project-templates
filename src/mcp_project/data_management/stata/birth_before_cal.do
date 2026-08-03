use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/dhs_clean/`country'.dta", clear

keep caseid v00 v000 b3* v017 v008

forval x = 1/9 {
	foreach v in 3 {
			rename b`v'_0`x' b`v'_`x'
	}
}



* stores labels for each var ending in _1 *
foreach v of var*_1{
        local l`v' : variable label `v'
 }

reshape long b3_ , i(caseid v00 v000 v017 v008) j(child_id) string

* re-attach labels and rename *
foreach variable of var*_{
	rename `variable' `variable'1
}
foreach v of var*_1 {
	label var `v' "`l`v''"
}
* remove "_1" suffix
foreach x of var*_1 {
local y_`x' = regexr("`x'", "_1", "")
rename `x' `y_`x''
}

destring child_id, replace

gen b3_before = b3 - v017
gen b3_y1 = 1 if b3_before >= -12 & b3_before <= 0
gen b3_y2 = 1 if b3_before >= -24 & b3_before <= 0

label var b3_y1 "birth within year before calendar start"
label var b3_y2 "birth iwithn two years before calendar start"

foreach x in 1 2 {
	bysort caseid: egen b3_y`x'max = max(b3_y`x')
	replace b3_y`x'max = 0 if b3_y`x'max == .
}
label var b3_y1max "birth in year before calendar start"
label var b3_y2max "birth in two years before calendar start"

keep caseid *max

duplicates drop

save "bld/data/birth_before_cal/`country'.dta", replace

}
