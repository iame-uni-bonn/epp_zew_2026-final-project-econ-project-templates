
use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/dhs_clean/`country'.dta", clear

keep caseid b0_* b3_* b5_* b7_* hw* m19_* v008 v017 v000

drop hwidx* hw13* hw18* hw19*

forval x = 1/6 {
	foreach v in 0 5 7 {
			rename b`v'_0`x' b`v'_`x'
	}
}
forval x = 1/9 {
	foreach v in 3 {
			rename b`v'_0`x' b`v'_`x'
	}
}

capture drop *21 *22 *23
forval x =  1/19 {
	gen b3pre_`x' = b3_`x' - b3_`=`x'+1'
	label var b3pre_`x' "number of month between this and previous birth"
}


keep caseid *_1 *_2 *_3 *_4 *_5 *_6 v008 v017 v000

* stores labels for each var ending in _1 *
foreach v of var*_1{
        local l`v' : variable label `v'
 }

reshape long b0_ b3_ b3pre_ b5_ b7_ hw1_ hw2_ hw3_ hw4_ hw6_ hw70_ hw71_ hw72_ hw73_ hw7_ hw8_ hw9_ hw10_ hw11_ hw12_ m19_ , i(caseid v008 v017 v000) j(child_id) string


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



egen caseid_child = concat(caseid child_id), p("_")
label var caseid_child "distinct individual child id"

foreach x in 0 3 12 {
gen b7_`x'_dum = 0
replace b7_`x'_dum = 1 if b7 <= `x'
label var b7_`x'_dum "death within first `x' month"
}

* (severely) stunted dummy *
gen sev_stun_hw70 = 0
replace sev_stun_hw70 = . if hw70 == .
replace sev_stun_hw70 = 1 if hw70 < -300
label var sev_stun_hw70 "severely stunted"
gen stun_hw70 = 0
replace stun_hw70 = . if hw70 == .
replace stun_hw70 = 1 if hw70 < -200 & hw70 >= -300 & hw70 != .
label var stun_hw70 "stunted"


* (severely) wasted dummy *
gen sev_was_hw72 = 0
replace sev_was_hw72 = . if hw72 == .
replace sev_was_hw72 = 1 if hw72 < -300
label var sev_was_hw72 "severely wasted"
gen was_hw72 = 0
replace was_hw72 = . if hw72 == .
replace was_hw72 = 1 if hw72 < -200 & hw72 >= -300
label var was_hw72 "wasted"


* under/overweight for age dummy *

gen overw_hw72 = 0
replace overw_hw72 = . if hw72 == .
replace overw_hw72 = 1 if hw72 > 200 & hw72 < 9990 & hw72 != .
label var overw_hw72 "overweight for age"

gen sev_underw_hw71 = 0
replace sev_underw_hw71 = . if hw71 == .
replace sev_underw_hw71 = 1 if hw71 < -300
label var sev_underw_hw71 "severely underweight for age"

gen underw_hw71 = 0
replace underw_hw71 = . if hw71 == .
replace underw_hw71 = 1 if hw71 < -200 & hw71 >= -300
gen overw_hw71 = 0
replace overw_hw71 = . if hw71 == .
replace overw_hw71 = 1 if hw71 > 200 & hw71 < 9990 & hw71 != .

* low birthweight *
replace m19 = . if m19 > 9900
gen low_m19 = .
replace low_m19 = 0 if m19 != .
replace low_m19 = 1 if m19 < 2500

drop if b3 == .

gen cmc = b3


gen problem = 0
foreach var in hw7 hw8 hw9 hw70 hw71 hw72 hw73{
replace problem = 1 if `var' > 9990 & `var' != .
}

destring child_id, replace

save "bld/data/child_health/`country'.dta", replace
}
