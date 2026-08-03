*******************************************************************************
		*** which pregnancy was likely wanted and which was not ***
*******************************************************************************
use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/dhs_clean/`country'.dta", clear

keep v613 m10_* b3_* b5_* caseid v605 v017 v008

*******************************************************************************
			*** index and count number of children and births ***
*******************************************************************************

egen child_i = rowtotal(b5_*)
egen child_ib = rownonmiss(b5_*)

forval x = 1/9 {
	rename b3_0`x' b3_`x'
	rename b5_0`x' b5_`x'
}

capture drop *_21 *_22 *_23 *_24 // only up to 20 in CB and BO

foreach indic in i ib {

* count (alive) children *
forval n = 1/20{
	if "`indic'" == "i" {
			egen t_ci_count_`n' = rowtotal(b5_1 - b5_`n')
	}
	else if "`indic'" == "ib" {
			egen t_cib_count_`n' = rownonmiss(b5_1 - b5_`n')
	}
}

* reverse index for children *
forval n = 0/20{
	gen t_c`indic'_sum_`n' = 0
}
replace t_c`indic'_sum_0 = child_`indic'

forval n = 1/20{
	replace t_c`indic'_sum_`n' = child_`indic' - t_c`indic'_count_`n'
}

forval n = 1/20{
	gen rev_child_`indic'_`n' = t_c`indic'_sum_`=`n'-1'
}
}

drop t_*

gen b3_00 = 0
label var b3_00 "indicator for no children (if applicable)"

reshape long b3_ b5_ m10_ rev_child_ib_ rev_child_i_, i(caseid) j(child_id)

label var child_id "child birth line number"
label val child_id .
rename child_i child_n
label var child_n "number of alive children"
rename child_ib child_nb
label var child_nb "number of children born"
rename b3_ b3
label var b3 "cmc code of child birth"
rename b5_ child_alive
label var child_alive "child alive dummy"
rename rev_child_i_ child_i_rev
label var child_i_rev "index number of alive children"
rename rev_child_ib_ child_ib_rev
label var child_ib "index number of children born"
rename m10_ m10
label var m10 "pregnancy wanted at time question"
label def m10 1 "then" 2 "later" 3 "no more"
label val m10 m10


*******************************************************************************
	* make multiples (more than one child per birth) into one birthevent *
*******************************************************************************

* index and total number of distinct births *
duplicates tag caseid b3 if b3 != . , gen(twin)
sort caseid b3
egen distinct = tag(caseid b3)
byso caseid: replace distinct = sum(distinct)
replace distinct = . if b3 == .
rename distinct births_i
label var births_i "index number of births"

bysort caseid: egen births_n = max(births_i)
label var births_n "number of births"
replace births_n = . if b3 == .


*******************************************************************************
  * indicator for number of children at the start of the fertility calendar *
*******************************************************************************

replace b3 = v017 if child_id == 0
sort caseid b3 child_ib_rev child_id
foreach var in child_i_rev child_ib_rev births_i births_n {
	replace `var' = `var'[_n-1] if child_id[_n] == 0 & caseid[_n] == caseid[_n-1]
} // women who already have children before the calendar starts

replace births_n  = births_n[_n+1] if child_id[_n] == 0 & caseid[_n] == caseid[_n+1]
foreach var in child_i_rev child_ib_rev births_i {
replace `var' = 0 if child_id == 0 & caseid[_n] != caseid[_n-1] & child_i_rev[_n+1] == 1
replace `var' = 0 if child_id == 0 & caseid[_n] != caseid[_n-1] & child_i_rev[_n+1] == 0
} // women who have children in calendar

replace births_n = 0 if child_id == 0 & child_n == 0
 // women who have no children at all, neither before nor in calendar



*******************************************************************************
					* which pregnancies were wanted *
*******************************************************************************
/*
variable v605 "desire for more children" is useless in this case, because it only
shows whether people want more children at the time of the interview, but it does
not show for each pregnancy whether the child was wanted at that time.
*/

*******************************************************************************
		* based on question if child was wanted (m10_*) *
*******************************************************************************
/*
m10_* is only available for at maximum the last six children, but in the vast
majority of cases only for the last child
*/
gen unw_m10 = .
label var unw_m10 "pregnancy unwanted, based on question m10 (no more or later)"
replace unw_m10= 1 if m10 == 3 | m10 == 2 // wanted later or no more
replace unw_m10= 0 if m10 == 1  // wanted then

gen unw_m10_nm = .
label var unw_m10_nm "pregnancy unwanted, based on question m10 (no more)"
replace unw_m10_nm = 1 if m10 == 3  // wanted no more
replace unw_m10_nm = 0 if m10 == 1 | m10 == 2 // wanted then or later

*******************************************************************************
		* based on comparing number of actual to wanted children *
*******************************************************************************

gen unw_n = child_i_rev - v613
label var unw_n "difference between actual and desired number of children"

gen unw_n_dum = .
label var unw_n_dum "actual number of children higher than desired number of children"
replace unw_n_dum = 1 if unw_n > 0 & v613 != .
replace unw_n_dum = 0 if unw_n <= 0 | v613 == .
/*
note: answers like "up to god" and other non-numeric responses are not a strict
maximum, therefore here interpreted as impossible to exceed
*/


*******************************************************************************
		* combining the two unwanted vars, with m10 overwriting n *
*******************************************************************************
gen unw = .
label var unw "child unwanted, combines m10 and child_n_unw"
replace unw = unw_n_dum
replace unw = unw_m10 if unw_m10 !=.

sort caseid b3 child_id

*******************************************************************************
			* unwanted status for birthevent of multiples *
*******************************************************************************

* wanted, if more children were wanted at start of pregnancy *
egen unw_mean = mean(unw), by(caseid b3 twin)
label var unw_mean "mean of unwanted dummy within tuplet births"
replace unw = 0 if unw_mean > 0 & unw_mean < 1


* next pregnancy unwanted if number of children >= desired number *
gen unw_next = 0
replace unw_next = 1 if unw_mean > 0 & unw_mean < 1
replace unw_next = 1 if v613 == 0
replace unw_next = 1 if unw_n >= 0 & v613 != .

foreach var in  unw_n unw_n_dum unw_mean unw {
	replace `var' = . if child_id == 0
}

* switch from per child to per (livebirth) pregnancy to fit fertility calendar *
egen twinmax= max(twin), by(caseid)
sort twinmax caseid b3
drop if b3 == .

*save labels *
foreach v of var*{
        local l`v' : variable label `v'
		di "`l`v''"
 }

collapse (mean) child_id births_i births_n child_n child_nb child_alive v613 twin* unw_n unw_n_dum unw unw_mean (max) *unw_m10* unw_next child_i_rev, by(caseid b3)
sort caseid b3

* apply labels *
foreach v of var* {
	label var `v' "`l`v''"
}

sort twinmax caseid b3

drop unw_mean
gen cmc_b3 = b3

replace b3 = . if child_id == 0
gen child_des = v613 - child_i_rev
replace child_des = 99 if child_des > 80 // for non-numeric response
label var child_des "number of additionally desired children"


sort caseid cmc_b3
order caseid cmc_b3 b3

save "bld/data/child_unwanted/`country'.dta", replace
}
