*** create indicators from fertility and contraception calendar ***


use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)

foreach country of local countries {
use "bld/data/calendar/reshaped/`country'.dta"

*******************************************************************************
				*** variables for fertility information ***
*******************************************************************************

* pregnancy *
gen preg = .
replace preg = 0 if cmc >= v017 & cmc <= v008
replace preg = 1 if fert == "P" | fert == "B" | fert == "T"
label var preg "pregnancy dummy"


* pregnancy end *
gen preg_end = .
replace preg_end = 0 if cmc >= v017 & cmc <= v008
replace preg_end = 1 if fert == "T" | fert == "B"
label var preg_end "pregancy end dummy"


* birth *
gen birth = .
replace birth = 0 if cmc >= v017 & cmc <= v008
replace birth = 1 if fert == "B"
label var birth "birth dummy"

gen birth_pregend = .
replace birth_pregend = 0 if preg_end == 1
replace birth_pregend = 1 if birth == 1
label var birth_pregend "births per pregnancy end"
// 1 for birth, 0 for preg end, . for no preg end or no info


* termination *
gen term = .
replace term = 0 if cmc >= v017 & cmc <= v008
replace term = 1 if fert == "T"
label var term "termination dummy"

gen term_pregend = .
replace term_pregend = 0 if preg_end == 1
replace term_pregend = 1 if term == 1
label var term_pregend "termonationss per pregnancy end"
// 1 for term, 0 for preg end, . for no preg end or no info


* contraception *
gen cont = .
replace cont = 0 if cmc >= v017 & cmc <= v008
replace cont = 1 if fert != "B" & fert != "P" & fert != "?" & fert != "T" & fert != "0" & fert != " " & fert != ""
label var cont "contraception use"

gen cont_pregpossible = 0 if preg != 1 & cmc >= v017 & cmc <= v008
replace cont_pregpossible = 1 if cont == 1
label var cont_pregpossible "using contraception when pregnancy possible (i.e. not already pregnant)"
// 1 for contraception, 0 no for contraception, . for already pregnant or no info


* supplement fertility calendar with births dates from b3 *
merge 1:1 caseid cmc using "bld/data/b3_correct_fert_births/`country'.dta"
drop if _merge == 2
drop _merge


*******************************************************************************
				*** flag problematic cases/month/people ***
*******************************************************************************

* variable to tag all cases with inconsistencies or problems, to be dropped *
gen DROP = .
label var DROP "drop entire caseid, due to inconsistency problem"

* flag where birth dates reportend in fertility calendar differ from b3 *
gen flag_vcal_b3_i = .
label var flag_vcal_b3_i "flag where birth dates in vcal and in b3 differ"
replace flag_vcal_b3_i = 0 if b3 != . & fert == "B"
replace flag_vcal_b3_i = 1 if b3 != . & fert != "B"
replace flag_vcal_b3_i = 1 if b3 == . & fert == "B"
bysort caseid: egen flag_vcal_b3 = max(flag_vcal_b3_i)
label var flag_vcal_b3 "flag entire person where birth dates in vcal and b3 differ"
replace DROP = 1 if flag_vcal_b3 == 1
tab flag_vcal_b3, mis


*** flag incomplete pregnancy info ***
gen flag_preg_i = .
label var flag_preg_i "pregnancy start or end outside fertilitycalendar"
replace flag_preg_i = 1 if cmc == v008 & fert == "P"
gsort caseid -cmc
replace flag_preg_i = flag_preg_i[_n-1] if flag_preg_i[_n-1] != . & preg == 1 & preg_end[_n] != 1
// still pregnant at interview
replace flag_preg = 1 if cmc == v017 & preg == 1
// pregnant or birth or term at calendar start
sort caseid cmc
replace flag_preg_i = 1 if flag_preg_i[_n-1] == 1 & preg == 1 & preg_end[_n-1] != 1



*******************************************************************************
	*** index and count births, terminations and pregnancies per person ***
*******************************************************************************

gsort caseid -cmc
foreach indic in birth term preg_end {
	egen `indic'_i = seq() if `indic' == 1, by (caseid)
}
gen preg_i = preg_end_i
gsort caseid -cmc
bysort caseid: replace preg_i = preg_i[_n-1] if fert == "P" & preg_i[_n-1] != . & flag_preg_i != 1

label var birth_i "births, index number (recent to oldest)"
label var term_i "termination, index number (recent to oldest)"
label var preg_end_i "pregnancy endings, index number (recent to oldest)"
label var preg_i "pregnancies, index number (recent to oldest)"

* total number of birth, term, pregnancy end and pregnancy per person *
bysort caseid: egen preg_n = max(preg_i)
label var preg_n "pregnancies, total number"
bysort caseid: egen preg_end_n = max(preg_end_i)
label var preg_end_n "pregnancy endings, total number"
bysort caseid: egen birth_n = max(birth_i)
label var birth_n "births, total number"
bysort caseid: egen term_n = max(term_i)
label var term_n "terminations, total number"


*******************************************************************************
			*** index and count month of being pregnant ***
*******************************************************************************

*** index and total number of month per pregnancy ***
gen pregmonth_i = .
replace pregmonth_i = 1 if preg == 1 & flag_preg_i != 1
sort caseid cmc
replace pregmonth_i = pregmonth_i[_n-1]+1 if pregmonth_i[_n-1] != . ///
& fert[_n-1] != "B" & fert[_n-1] != "T" & preg == 1
label var pregmonth_i "index number of month of pregnancy"

egen pregmonth_n = max(pregmonth_i), by(caseid preg_i)
label var pregmonth_n "total number of pregnant month per pregnancy"



*******************************************************************************
				*** flag unrealistic pregnancy lengths ***
*******************************************************************************

gen flag_pregmonth_unrealistic_i = 0
label var flag_pregmonth_unrealistic_i "flag pregnancy with unrealistic length"
replace flag_pregmonth_unrealistic_i = 1 if pregmonth_n >= 11 & pregmonth_n != . & preg_end == 1
// pregnancies, no matter the outcome, are extremely unlikely to last longer than 10 month
replace flag_pregmonth_unrealistic_i = 1 if pregmonth_n <= 4 & pregmonth_n != . & birth == 1 & (b7 != . & b7 >= 12 | b5 == 1 & v008 - b3 >= 12)
// babies living for at least a year are extremely unlikely to occur from a pregnancy 4 month or less
// b7 != . & b7 >= 12 | b5 == 1 & v008 - b3 >= 12 means lived for at least 12 month
bysort caseid: egen flag_pregmonth_unrealistic_n = max(flag_pregmonth_unrealistic_i)
label var flag_pregmonth_unrealistic_n "flag caseid with pregnancy with unrealistic length"
replace DROP = 1 if flag_pregmonth_unrealistic_n == 1



*******************************************************************************
					* classify contraception methods *
*******************************************************************************
/*
= 1 for the respective method
= 0 for other methods, no contraception, pregnancy
= . for no information (not interviewed in that month or no answer given)
*/

gen cont_trad = 0
replace cont_trad = 1 if fert == "8" | fert == "9" | fert == "W" | fert == "A" | fert == "L" | fert == "S"
replace cont_trad = . if cmc > v008 | cmc < v017
label var cont_trad "traditional contraceptives"

gen cont_mod = 0
replace cont_mod = 1 if fert == "1" | fert == "2" | fert == "3" | fert == "4" | fert == "5" | fert == "6" | fert == "7" | fert == "N" | fert == "C" | fert == "E"  | fert == "F" | fert == "M"
replace cont_mod = . if cmc > v008 | cmc < v017
label var cont_mod "modern contraceptives"

gen cont_sa = 0
replace cont_sa = 1 if fert == "1" | fert == "3" | fert == "4" | fert == "5" | fert == "C" | fert == "E" | fert == "F" | fert == "M"
replace cont_sa = . if cmc > v008 | cmc < v017
label var cont_sa "short acting contraceptives"

gen cont_larc = 0
replace cont_larc = 1 if fert == "2" | fert == "N"
replace cont_larc = . if cmc > v008 | cmc < v017
label var cont_larc "long-acting reversible contraceptives"

gen cont_lanrc = 0
replace cont_lanrc = 1 if fert == "6" | fert == "7"
replace cont_lanrc = . if cmc > v008 | cmc < v017
label var cont_lanrc "long-acting non-reversible contraceptives"

gen cont_la = 0
replace cont_la = 1 if cont_lanrc == 1 | cont_larc == 1
label var cont_la "long-acting contraceptives"

gen cont_notla = 0
replace cont_notla = 1 if fert == "1" | fert == "3" | fert == "4" | fert == "5" | fert == "C" | fert == "E" | fert == "F" | fert == "M" // modern, short acting
replace cont_notla = 1 if fert == "8" | fert == "9" | fert == "W" | fert == "A" | fert == "L" | fert == "S" // traditional (not long acting in the sense that they have to be specifically chosen at every intercourse (or decide against intercourse altogether) instead of automatically being in place)
replace cont_notla = . if cmc > v008 | cmc < v017
label var cont_notla "non-long-acting contraception"



				* contraception methods when pregnancy possible *
/*
= 1 for the respective method
= 0 for other methods, no contraception
= . for pregnancy (birth, term) or no information (not interviewed in that month or no answer given)
*/

gen cont_trad_pp = 0
replace cont_trad_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_trad_pp = 1 if fert == "8" | fert == "9" | fert == "W" | fert == "A" | fert == "L" | fert == "S"
replace cont_trad_pp = . if cmc > v008 | cmc < v017
label var cont_trad_pp "traditional contraceptives when preg possible (not already preg)"

gen cont_mod_pp = 0
replace cont_mod_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_mod_pp = 1 if fert == "1" | fert == "2" | fert == "3" | fert == "4" | fert == "5" | fert == "6" | fert == "7" | fert == "N" | fert == "C" | fert == "E"  | fert == "F" | fert == "M"
replace cont_mod_pp = . if cmc > v008 | cmc < v017
label var cont_mod_pp "modern contraceptives when preg possible (not already preg)"

gen cont_larc_pp = 0
replace cont_larc_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_larc_pp = 1 if fert == "2" | fert == "N"
replace cont_larc_pp = . if cmc > v008 | cmc < v017
label var cont_larc_pp "long-acting reversible contraceptives when preg possible (not already preg)"

gen cont_sa_pp = 0
replace cont_sa_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_sa_pp = 1 if fert == "1" | fert == "3" | fert == "4" | fert == "5" | fert == "C" | fert == "E" | fert == "F" | fert == "M"
replace cont_sa_pp = . if cmc > v008 | cmc < v017
label var cont_sa_pp "short acting contraceptives when preg possible (not already preg)"

gen cont_lanrc_pp = 0
replace cont_lanrc_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_lanrc_pp = 1 if fert == "6" | fert == "7"
replace cont_lanrc_pp = . if cmc > v008 | cmc < v017
label var cont_lanrc_pp "long-acting non-reversible contraceptives when preg possible (not already preg)"

gen cont_notla_pp = 0
replace cont_notla_pp = . if fert == "B" | fert == "P" | fert == "T"
replace cont_notla_pp = 1 if fert == "1" | fert == "3" | fert == "4" | fert == "5" | fert == "C" | fert == "E" | fert == "F" | fert == "M" // modern, short acting
replace cont_notla_pp = 1 if fert == "8" | fert == "9" | fert == "W" | fert == "A" | fert == "L" | fert == "S" // traditional (not long acting in the sense that they have to be specifically chosen at every intercourse (or decide against intercourse altogether) instead of automatically being in place)
replace cont_notla_pp = . if cmc > v008 | cmc < v017
label var cont_notla_pp "non-long-acting contraception when preg possible (not already preg)"



*******************************************************************************
			*** classify contraception discontinuation reasons ***
*******************************************************************************

gen disc_group = .
replace disc_group = 1 if disc == "1"
replace disc_group = 2 if disc == "2"
replace disc_group = 4 if disc == "4" | disc == "5"
replace disc_group = 6 if disc == "6" | disc == "C"
replace disc_group = 7 if disc == "7" | disc == "8"
replace disc_group = 9 if disc == "9" | disc == "A" | disc == "D"
replace disc_group = 10 if disc == "F" | disc == "W" | disc == "K"

label define disc_group_label 1 "Pregnancy while using" 2 "Pregnancy plans" ///
4 "Health concerns" 6 "Lack of access" 7 "Want other method" ///
9 "Unlikely to get pregnant" 10 "Other reasons"
label val disc_group disc_group_label
label var disc_group "reason for discontinuing contraception use"

gen disc_noaccess = 0
replace disc_noaccess = 1 if disc_group == 6
replace disc_noaccess = . if cmc > v008 | cmc < v017
label var disc_noaccess "discontinuing contraception due to lack of access"

*******************************************************************************
				*** indicate contraception failure ***
	* if pregnancy month directly preceded by contraception use month *
*******************************************************************************

gen c_fail = .
gsort caseid -cmc
replace c_fail = cont[_n+1] if pregmonth_i == 1

sort caseid cmc
replace c_fail = c_fail[_n-1] if c_fail[_n-1] != . & preg == 1
label var c_fail "pregnancy following a contraception use month"

* no contraception fail if contraception discontinued to allow for pregnancy *
gen disc_preg = ""
label var disc_preg "contraception discontinuation to allow for pregnancy"
gsort caseid -cmc
replace disc_preg = disc[_n+1] if disc[_n+1] != "" & pregmonth_i == 1
sort caseid cmc
replace disc_preg = disc_preg[_n-1] if disc_preg[_n-1] != "" & preg == 1
replace c_fail = 0 if c_fail == 1 & disc_preg == "2"

* modern vs traditional contraception at contraception failure *
gen c_fail_mod = .
label var c_fail_mod "modern contraception used while contraception failure"
sort caseid cmc
replace c_fail_mod = 1 if c_fail == 1 & cont_mod[_n-1] == 1
replace c_fail_mod = 0 if c_fail == 1 & cont_trad[_n-1] == 1
replace c_fail_mod = c_fail_mod[_n-1] if c_fail_mod[_n-1] != . & preg == 1

* contraception method at contraception failure *
gen c_fail_method = ""
label var c_fail_method "method used while contraception failure"
sort caseid cmc
replace c_fail_method = fert[_n-1] if c_fail[_n] == 1
replace c_fail_method =  c_fail_method[_n-1] if c_fail_method[_n-1] != "" & preg[_n] == 1

* contraception fail == 1 at preg-end *
gen c_fail_pregend = 0 if preg_end == 1
replace c_fail_pregend = 1 if c_fail == 1 & preg_end == 1
label var c_fail_pregend "pregnancy ends following c-fail relative to pregnancy ends"

gen c_fail_dum = 0
replace c_fail_dum = 1 if c_fail == 1 & preg_end == 1
label var c_fail_dum "pregnancy end following a contraception fail"
*******************************************************************************
				* determinantes of contraceptive use *
*******************************************************************************

merge m:1 caseid using "bld/data/dhs_clean/`country'_constvars.dta", keepusing(v011 v501 v502 v509 v529 v525 v215 v384*) update
drop _merge

gen age = floor((cmc-v011)/12)

*** marriage ***
gen married = .
replace married = 0 if v502 == 0 & cmc <= v008 // never in union
gen v501cmc = v008 if v501 == 1 | v501 == 2
replace married = 0 if cmc < v509 & v509 != .
replace married = 1 if cmc >= v509 & v509 != . & cmc <= v501cmc & v501cmc != .

gen separated = 0 if v501 >= 3 & v501 !=.
replace separated = cmc if birth_i == 1 & separated == 0
bysort caseid: egen maxseparated = max(separated)
replace separated = maxseparated if separated == 0 & maxseparated != .
// assume that separation occurred after last birth or that a birth indicates some form of cohabitation/union
drop maxseparated
replace separated = v008-(v008-v509)/2 if separated == 0
// assume that separation occurred half way between date of marriage and interview
order caseid cmc v008 v017 married v5* separated
replace married = 0 if cmc > separated & cmc <= v008 & separated != .
replace married = 1 if cmc <= separated & cmc >= v017 & separated != .


*** sexual activity / fertility ***
// probably useless, because in B0, 17.5% give cmc of 300 sth, which is way before day of their own birth...
gen last_sex = v008 - v529 if v529 != 97 & v529 != 96
replace last_sex = cmc if preg_end == 1 & preg_end_i == 1 & last_sex == . // check
bysort caseid: egen last_sex_max = max(last_sex)
replace last_sex = last_sex_max if last_sex == . & cmc <= v008
drop last_sex_max
label var last_sex "cmc of last sexual activity"

gen sex_act = .
replace sex_act = 0 if v525 == 0
replace sex_act = 0 if age < v525
replace sex_act = 1 if age >= v525 & v525 != 0
replace sex_act = 0 if cmc > last_sex & sex_act == 1
label var sex_act "sexually active in calendar cmc"

bysort caseid: egen sex_act_cal = max(sex_act)
label var sex_act_cal "sexually active in at least one month during calendar period"

gen last_period = v008 if v215 >= 100 & v215 <= 115 // within 15 days before interview
replace last_period = v008 - 1 if v215 <= 202 & v215 != 100 // within 2 weeks before interview
replace last_period = floor(v008 - (v215-200)/4) if v215 >202 & v215 < 300 // some month ago
replace last_period = v008 - (v215-300) if v215 >300 & v215 <400 // some month ago
replace last_period = v008 - (v215-400)*12 if v215 >400 & v215 <500 // some years ago

replace last_period = . if v215  > 900
// in menopause (presumably for longer than fert cal) or had hysterectomy
// never menstruated, don't know, inconsistencies

replace last_period = cmc if preg_end_i == 1 & v215 // > 900 // use last birth

bysort caseid: egen last_period_max = max(last_period)
replace last_period = last_period_max
drop last_period_max


*** knowledge about family planning***
gen v384 = 0
replace v384 = 1 if v384a == 1 | v384b == 1 | v384c == 1
capture replace v384 = 1 if v384a == 1 | v384b == 1 | v384c == 1 | v384d == 1


*******************************************************************************
					*** detect induced abortions ***
  * termination in DHS can refer to spontaneous (miscarriage or stillbirth) *
					* or induced (intentional) abortion *
*******************************************************************************
gen cmc_b3 = cmc
* merge with data indicating for each live birth whether it was wanted *
merge 1:1 caseid cmc_b3 using "bld/data/child_unwanted/`country'.dta", force
drop if _merge == 2 // births before calendar start!
// _merge == 1: month other than calendar start or births
drop _merge


foreach var in child_i_rev child_des unw_m10 unw_m10_nm {
	gen `var'_fi = `var'
	sort caseid cmc
	replace  `var'_fi = `var'_fi[_n-1] if `var'_fi == . & caseid[_n-1] == caseid[_n]
	label var `var'_fi "`var' extended for calendar cmc"
}

*******************************************************************************
	* extend unwanted indicator from livebirths to all pregnancies *
*******************************************************************************

gen preg_planned = 1 if disc == "2"
label var preg_planned "pregnancy planned if contraception discontinued to allow for pregnancy"
sort caseid cmc
replace preg_planned = preg_planned[_n-1] if cont[_n] == 0 & fert[_n-1] != "B" & caseid[_n] == caseid[_n-1]


* pregnancy unwanted if
	* # desired children exceeds # alive children
	* contraception failure
	* after undesired birth (m10)
* pregnancy wanted if
	* stated as wanted in m10
	* contraception discontinued to allow for pregnancy
gen unw_p= 0
label var unw_p"pregnancy unwanted in cmc - including after m10 no more"
replace unw_p = 1 if child_des_fi <=0
// next preg unwanted if children >= desired children
replace unw_p= 0 if child_des_fi == 0 & birth == 1
// current birth wanted if children = desired children
replace unw_p= 1 if c_fail == 1
// birth unwanted if following contraception fail
replace unw_p= 2 if unw_m10_nm == 1
replace unw_p= 0 if unw_m10_nm == 0
// birth wanted/unwanted if stated as such in m10
sort caseid cmc
replace unw_p= 2 if unw[_n-1] == 2 & caseid[_n] == caseid[_n-1] & unw_m10_nm != 0 & disc != "2"
replace unw_p= 1 if unw_p== 2
// pregnancy unwanted if "no more" stated in m10, until cont disc for preg or m10 == 0
replace unw_p= 0 if preg_planned == 1
// wanted, if stopped cont to get pregnant


replace unw_p= . if cmc >= v008


gen unw_preg_end = .
label var unw_preg_end "pregnancy unwanted, dummy"
replace unw_preg_end = unw_p if preg_end == 1

gen unw_preg = unw_preg_end
label var unw_preg "pregnancy unwanted, dummy"
gsort caseid -cmc
replace unw_preg = unw_preg[_n-1] if caseid[_n] == caseid[_n-1] & fert[_n]== "P"

gen unw_preg_end_dum = 0
replace unw_preg_end_dum = 1 if unw_preg_end == 1

*******************************************************************************
						* indicators for abortion *
*******************************************************************************


*** induced abortion definition ***
*  pregnancy unwanted if exceeding desired number or after unwanted m10 birth
* terminations of <25 and unmarried not classified as abortions if disc for preg and >7pregmonth or wanted birth before and after term or wanted birth in 12 month following term
gen abort_term = .
replace abort_term = 0 if term == 1
replace abort_term = 1 if abort_term == 0 & married == 0 & age < 25
// not abort married and < 25
replace abort_term = 1 if abort_term == 0 & unw_preg_end == 1
// abortion if pregnancy unwanted (based on contraception, number of desired children and question about wanted birhts)
replace abort_term = 0 if abort_term == 1 & preg_planned == 1
// not abort if contraception discontinued to allow for pregnancy
// only relevant for < 25 unmarried, because already integrated in unw_preg_end for others
replace abort_term = 0 if abort_term[_n] == 1 & (unw_preg[_n+5] == 0 | unw_preg[_n+12]== 0) & child_des_fi[_n] >0 & married[_n] == 0 & age[_n] < 25
gen b_hist = cmc if birth == 1
bysort caseid: egen b_hist_min = min(b_hist)
bysort caseid: egen b_hist_max = max(b_hist)
replace abort_term = 0 if abort_term == 1 & married == 0 & age < 25 & cmc > b_hist_min & cmc < b_hist_max
// not abort if wanted pregnancy before and after termination
replace abort_term = 0 if abort_term == 1 & pregmonth_n >= 7
// not abort if pregnancy at least 7 month

drop b_hist*

	label var abort_term "abortions per terminations"

	gen abort = 0 if cmc <= v008 & cmc >= v017
	replace abort = 1 if  abort_term == 1
	label var abort_term "abortion dummy"

	gen abort_pregend = 0 if preg_end == 1
	replace abort_pregend = 1 if preg_end == 1 & abort == 1
	label var abort_pregend "abortions per pregnancy ends"


order caseid cmc v017 v008 fert disc birth birth_i birth_n birth_pregend term term_i term_n term_pregend preg_end preg_end_i preg_end_n preg preg_i preg_n pregmonth_i pregmonth_n cont cont_pregpossible cont_mod cont_trad cont* cont*pp c_fail c_fail_mod c_fail_method c_fail_dum c_fail_pregend married separated sex_act last_sex last_period v384* abort* abort_pregend* abort_term* unw_preg* preg_planned unw unw_next unw_n unw_n_dum unw_m10* child_i_rev* child_des* child_n v613 child_nb child_alive births_i births_n twin* child_id b3 b5 b7 disc* DROP flag* vcal* v00 v000 v001 dhsid dhsclust

sort caseid cmc

save "bld/data/calendar/decoded/`country'.dta", replace

}
