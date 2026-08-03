
foreach per in BO OT {
	local per OT
use ${mcp_data_path}/Analysis_prep/Cal_`per'_analysisprepped.dta, clear
drop if cmc < 1381 | cmc > 1430
drop if v000 == "SN7" | v000 == "ML7"
*keep caseid v017 v008 iso3 v000 dependency  period v005 v025 v115 v13*  v19*  post treat* did age* cc caseidc /*shock lta ltsd dev normdev */ year gdp country population mcp presperiod  int* rmh_* ncd_* dom* hiv* dhsclust dhsid cmc

collapse (mean) gdp population rmh_* ncd_* dom* hiv* v025 v191 age (min) v017 (max) v008 (sum) interv*, by(dhsclust dhsid cmc)

save ${mcp_data_path}/Analysis_prep/Cal_OT_analysisprepped_cal_clust.dta

}
