
use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/dhs_clean/`country'.dta", clear
keep caseid v00 v001 v008 v000 v017 dhsclust dhsid vcal_1 vcal_2

* make fertility and contraception calendar string into separate variables *
forval i = 1/80 {
	gen vcal_1_`i' = substr(vcal_1, `i', 1)
	gen vcal_2_`i' = substr(vcal_2, `i', 1)
}

* reshape such that fertility and contraception calendar info is in long format *
reshape long vcal_1_ vcal_2_ , i(caseid) j(cmc)

* match fert and disc calendar data to correct century month code *
replace cmc = cmc * (-1)
replace cmc = cmc + v017 + 80
label var cmc "country month code"

rename vcal_1_ fert
rename vcal_2_ disc
label var fert "fertility calendar"
label var disc "contraception discontinuation calendar"
label var caseid "caseid"

order caseid cmc fert disc

gen interviewed = 1 if cmc <= v008
label var interviewed "interview data available for that woman in that month"
// last few month of fert and disc calendar can be empty for some people,
// because DHS interviewes are spaced over a couple of month per wave

save "bld/data/calendar/reshaped/`country'.dta", replace
}
