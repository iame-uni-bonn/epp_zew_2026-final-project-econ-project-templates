use "bld/data/aid_dependency.dta", clear
levelsof v000, local(countries)


foreach country of local countries {
	use "src/mcp_project/data/DHS/`country'.dta"



gen within_c_id = caseid
drop caseid*
order _all, alphabetic
egen caseid = concat (v000 within_c_id)
label var caseid "distinct individual women ID"
order v000 caseid within_c_id
sort v000 caseid


gen v00 = substr(v000,1,2)
label var v00 "dhs country code"

order caseid v00
sort caseid

capture drop bidx_* bord_* b1_* b2_* b6_* b10_* b11_* b12_* b15_* b16_* ///
  hw5* hw15_* hw16_* hw17_* ///
  mm12_* mm15_* mmidx* ///
  mm10_* mm11_* mm5_* v762a* v762b* v3a00* v458 v467a v467k v467l v467m
capture drop b17_* mm9w_* //  some do not have these vars*

gen year = v007
label var year "year of interview"

* variable coded like indicator in DHS spatial data *
bysort v000: egen dhsyear = min(year)
label var dhsyear "Year of (start of) DHSwave interview"
sort caseid
gen dhsclust = string(v001)
label var dhsclust "DHS cluster"
replace dhsclust = string(real(dhsclust),"%08.0f")
egen dhsid = concat(v00 dhsyear dhsclust)
label var dhsid "ID of DHS cluster in wave and country"
order dhsid dhsclust dhsyear

drop if v012 > 50


recode v133 (98 = .)
recode v025 (2 = 0)
label define lab_v025 0 "rural" 1 "urban"
label val v025 lab_v025
recode v190 (1 2 = 1) (3 4 5 = 0)
replace v613 = . if v613 > 90

save "bld/data/dhs_clean/`country'.dta", replace

keep dhs* v* *id mm*
drop vcal* vcol*
order _all, alphabetic

save "bld/data/dhs_clean/`country'_constvars.dta", replace

}
