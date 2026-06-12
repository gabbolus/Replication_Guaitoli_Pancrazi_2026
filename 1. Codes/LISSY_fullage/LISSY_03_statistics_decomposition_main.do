use ${mydata}gguait/incomedata_clean_LIS_gguaitoli, clear

*define age brackets. Graphs print 2, 3 and 4 at the moment
drop age_group4
recode age (16/24=1) (25/34=2) (35/44=3) (45/54=4) (55/64=5) (65/74=6), gen(age_group4)

label var age_group4 "Age Group"

label define ages2 1 "16-24" 2 "25-34" 3 "35-44" 4 "45-54" 5 "55-64" 6 "65+"
label values age_group4 ages2

g ones = 1

keep if(year>=2004)
keep if(year<=2018)

drop if(cname=="Switzerland" & year<2006)
keep if(cname=="Australia" | ///
		cname=="Austria" | ///
		cname=="Belgium" | ///
		cname=="Brazil" | ///
		cname=="Canada" | ///
		cname=="Chile" | ///
		cname=="Colombia" | ///
		cname=="Czechia" | ///
		cname=="Denmark" | ///
		cname=="Estonia" | ///
		cname=="Finland" | ///
		cname=="France" | ///
		cname=="Germany" | ///
		cname=="Greece" | ///
		cname=="Ireland" | ///
		cname=="Israel" | ///
		cname=="Italy" | ///
		cname=="Mexico" | ///
		cname=="Netherlands" | ///
		cname=="Norway" | ///
		cname=="Paraguay" | ///
		cname=="Peru" | ///
		cname=="Romania" | ///
		cname=="Poland" | ///
		cname=="Serbia" | ///
		cname=="Slovakia" | ///
		cname=="Slovenia" | ///
		cname=="Spain" | ///
		cname=="Sweden" | ///
		cname=="Switzerland" | ///
		cname=="United Kingdom" | ///
		cname=="United States" | ///
		cname=="Uruguay")

save ${mydata}gguait/incomedata_clean_LIS_gguaitoli, replace

tab cname
		
*flag observations without gross
g flag_gross = 0
replace flag_gross =1 if(grossnet==200)
replace flag_gross =1 if(grossnet>350)
replace flag_gross = 1 if(cname=="Italy") //fix the fact that Italy has two gross years, but the methodology is identical

*fix the fact that some net-income countries report taxes
replace pxitsc = 0 if(grossnet==200)		
		
label var cname "Country"
label var year "Year"

g emp_educ = 0
replace emp_educ = 1 if(emp==1)
replace emp_educ = 1 if(enroll==1)
replace emp_educ = . if(enroll==.)
replace emp_educ = . if(emp==.)

g only_enroll = .
replace only_enroll = 1 if(enroll==1 & emp==0)
replace only_enroll = 0 if(enroll==0)

* comment this to obtain non-conditional results
*drop if(emp==. | emp==0)

* create an income definition that accounts for other benefits, assuming they are not taxed

g child_benefit = .
g general_assistance = hi45/(nhhmem - nhhmem17)
g housing_benefit = hi46/(nhhmem - nhhmem17)

egen sum_child_quotas = sum(nchildren), by(hid)
replace child_benefit = hi412/sum_child_quotas*nchildren

replace child_benefit = 0 if(child_benefit==.)
replace general_assistance = 0 if(general_assistance==.)
replace housing_benefit = 0 if(housing_benefit==.)

* remove for countries which do not have consistent reporting over time
replace child_benefit = 0 if(cname=="Australia")
replace housing_benefit = 0 if(cname=="Australia")

replace child_benefit = 0 if(cname=="Belgium")

replace child_benefit = 0 if(cname=="Denmark")
replace general_assistance = 0 if(cname=="Denmark")

replace general_assistance = 0 if(cname=="France")

replace child_benefit = 0 if(cname=="Greece")
replace general_assistance = 0 if(cname=="Greece")

replace housing_benefit = 0 if(cname=="Israel")

replace general_assistance = 0 if(cname=="Paraguay")

replace child_benefit = 0 if(cname=="Poland")

replace housing_benefit = 0 if(cname=="Slovakia")

replace housing_benefit = 0 if(cname=="Switzerland")

replace general_assistance = 0 if(cname=="Uruguay")

g total_personal_household_income = child_benefit + general_assistance + housing_benefit

g net_income_all = net_income + total_personal_household_income

* for all individuals
global variables " pilabour net_income net_income_all"

label var net_income "Net Income"
label var pilabour "Labour Income"
label var emp "Employment"
label var hourstot "Hours"
label var weeks "Weeks Worked"
label var temp1 "Temporary Job"
label var ptime1 "Part-Time Employment"
label var pi31 "Public Non-Contributory pensions"
label var pi32 "Public Contributory Pensions"
label var pi33 "Private Pensions"

replace net_income = 0 if(net_income<0)
replace pilabour = 0 if(pilabour<0)

g weights = 0
egen rel_flag = max(relation)

*automatic switch according to whether you have dropped or not all non-household heads
replace weights = ppopwgt if(rel_flag!=1000)
replace weights = hpopwgt if(rel_flag==1000)

keep $variables age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet fpimpu pi42 pi411 pi511
 
*to change just the variable name and not all rest
*rename pilabour pilabour

*take as reference the minyear. Determine the max year such that flag_gross is equal to the minyear one.
*if it is <5 years from minyear, use the flag_gross of maxyear instead.
keep if year<2007 | year>=2015
egen mean_gross = mean(flag_gross), by(cname)

drop if(flag_gross == 0 & mean_gross>=0.5)
drop if(flag_gross == 1 & mean_gross<0.5)

egen minyear = min(year), by(cname)
egen maxyear = max(year), by(cname)

drop mean_gross

*now fix the fact that some countries have lot of 120, which does not report taxes, or does it differently from other types

tab cname

*drop obs, in order to keep only the preferred one
drop if year<minyear
drop if year>maxyear

*clean age
keep if(age_group4>=1 & age_group4<=6)

*labour income conditional on employment
g pi_labour_emp = pilabour
replace pi_labour_emp = . if(emp==0 | emp==.)

*put to missing pilabour where it is merely net
g pilabour_gross = pilabour
replace pilabour_gross = . if(flag_gross==1)

*throw away countries which started late or for which we do not have recent obs
drop if minyear>2007
drop if maxyear<2010

*generate file of iso2
preserve
keep if year==maxyear
keep if age_group4==1
keep cname iso2
sort cname
g same_cname = (cname[_n]==cname[_n-1])
drop if same_cname==1
drop same_cname
save ${mydata}iso_file, replace
restore

*set subsidies to zero in countries which do not have each category in both initial and final year
replace pi411 = 0 if(iso2=="au"  | ///
					iso2=="at"  | ///
					iso2=="fi"  | ///
					iso2=="si"  | ///
					iso2=="es"  | ///
					iso2=="ch" | ///
					cname=="Israel" | ///
					cname=="Greece")
					
replace pi42 = 0 if(iso2=="br"  | ///
					iso2=="cl"  | ///
					iso2=="mx" | ///
					cname=="Israel")
					
replace pi511 = 0 if(iso2=="au"  | ///
					iso2=="fi"  | ///
					iso2=="mx"  | ///
					iso2=="es"  | ///
					iso2=="uy" | ///
					cname=="Israel" | ///
					cname=="Greece")
					
*make subsidy variable
replace pi42 = 0 if(pi42==.)
replace pi411 = 0 if(pi411==.)
replace pi511= 0 if(pi511==.)
g subsidy = pi42 + pi411 + pi511
					

replace pilabour = pilabour/cpi*100
replace pilabour_gross = pilabour_gross/cpi*100
replace pi_labour_emp = pi_labour_emp/cpi*100
replace net_income = net_income/cpi*100 
replace pipension = pipension/cpi*100 
replace pxitsc = pxitsc/cpi*100
replace subsidy = subsidy/cpi*100

*transfers
g transfer = subsidy + pipension
replace pipension = transfer

*make pensions conditional on receiving one
g pension_indicator = (pipension>0)

g pipension_cond = pipension
replace pipension_cond = . if(pipension<=0)


g min_nett = flag_gross if(year==minyear)
egen min_net = max(min_nett), by(cname)

*make tables for observations
* 1_LISSY_All_statistics, sheet 10.observations, "clean_obs" column
* START clean_obs table
tab cname
* END clean_obs table
* 1_LISSY_All_statistics, sheet 10.observations, "grd_obs" column
* START grd_obs table
tab cname if(year==minyear | year==maxyear)
* END grd_obs table

*make tables of min and max year

* START minyear table
table cname age_group4, stat(mean minyear) 
* END minyear table
* START maxyear table
table cname age_group4, stat(mean maxyear) 
* END maxyear table

keep if(year==minyear | year==maxyear)

* for each individual, redistribute taxes across income sources
g tot_income = 0
replace tot_income = tot_income + pi_labour_emp if(pi_labour_emp!=.)
replace tot_income = tot_income + pipension_cond if(pipension_cond!=.)
replace pi_labour_emp = pi_labour_emp - pxitsc*pi_labour_emp/tot_income if(pi_labour_emp!=. & pi_labour_emp!=0 & pxitsc!=.)
replace pipension_cond = pipension_cond - pxitsc*pipension_cond/tot_income if(pipension_cond!=. & pipension_cond!=0 & pxitsc!=.)
replace pxitsc = 0

***********************
**** collapse here ****
***********************
collapse (mean) pilabour pilabour_gross pi_labour_emp net_income emp emp_educ enroll only_enroll pipension pension_indicator pipension_cond pxitsc (semean) net_income_semean = net_income (max) minyear maxyear flag_gross min_net (sum) ones [aw=weights], by(cname year age_group4)

*what countries are net/gross?
table cname age_group4, stat(mean min_net) 

merge m:1 cname using "${mydata}iso_file.dta"


g min_pitotalt = pilabour if(year==minyear)
egen min_pitotal = max(min_pitotalt), by(cname age_group4)

g min_net_incomet = net_income if(year==minyear)
egen min_net_income = max(min_net_incomet), by(cname age_group4)

g min_net_income_semeant = net_income_semean if(year==minyear)
egen min_net_income_semean = max(min_net_income_semeant), by(cname age_group4)

g min_empt = emp if(year==minyear)
egen min_emp = max(min_empt), by(cname age_group4)

g min_pi_labour_empt = pi_labour_emp if(year==minyear)
egen min_pi_labour_emp = max(min_pi_labour_empt), by(cname age_group4)

g min_pensiont = pipension if(year==minyear)
egen min_pension = max(min_pensiont), by(cname age_group4)

g min_pipension_condt = pipension_cond if(year==minyear)
egen min_pipension_cond = max(min_pipension_condt), by(cname age_group4)

g min_pension_indicatort = pension_indicator if(year==minyear)
egen min_pension_indicator = max(min_pension_indicatort), by(cname age_group4)

g min_taxt = pxitsc if(year==minyear)
egen min_tax = max(min_taxt), by(cname age_group4)

g min_onest = ones if(year==minyear)
egen min_ones = max(min_onest), by(cname age_group4)

g min_enrollt = enroll if(year==minyear)
egen min_enroll = max(min_enrollt), by(cname age_group4)

g min_only_enrollt = only_enroll if(year==minyear)
egen min_only_enroll = max(min_only_enrollt), by(cname age_group4)

g min_emp_educt = emp_educ if(year==minyear)
egen min_emp_educ = max(min_emp_educt), by(cname age_group4)

keep if(year==maxyear)

*growth of income of age group j 
g gj = (1/(maxyear-minyear))*(pilabour/min_pitotal -1) 
g yj_labour_emp = (1/(maxyear-minyear))*(pi_labour_emp/min_pi_labour_emp -1) 

*yj (growth of income of age group j) and standard error
g yj = (1/(maxyear-minyear))*(net_income/min_net_income -1) 
g yj_se = (1/(maxyear-minyear))*sqrt(((net_income/min_net_income)^2)*( (net_income_semean/net_income)^2 + (min_net_income_semean/min_net_income)^2 ))
*growth in the country as a whole, adjusted by shares 
 
g income_diff = (1/(maxyear-minyear))*min_ones*(pilabour - min_pitotal) 
 
g income_w = min_ones*min_pitotal 
 
egen sum_income_diff = sum(income_diff), by(cname) 
egen sum_income_w = sum(income_w), by(cname) 
 
g gj_fixed = sum_income_diff/sum_income_w 
 
*now compute Gtilde 
 
g Qtilde_labour= (gj - gj_fixed)
 
drop income_diff income_w sum_income_w sum_income_diff 
 
*now calculate the standard growth rate 
egen sum_w_min = sum(min_ones), by(cname) 
egen sum_w_max = sum(ones), by(cname) 
 
 
g income_w = ones*net_income 
egen income_w_sum = sum(income_w), by(cname) 
replace income_w_sum = income_w_sum/sum_w_max 

g income_w_f = min_ones*net_income 
egen income_w_sum_f = sum(income_w_f), by(cname) 
replace income_w_sum_f = income_w_sum_f/sum_w_min 
 
g income_w_min = min_ones*min_net_income 
egen income_w_min_sum = sum(income_w_min), by(cname) 
replace income_w_min_sum = income_w_min_sum/sum_w_min 
 
g mean_nofixed = (1/(maxyear-minyear))*(income_w_sum/income_w_min_sum - 1) 
g mean_fixed = (1/(maxyear-minyear))*(income_w_sum_f/income_w_min_sum - 1) 
 
 
*now compute Stilde 
 
g Qtilde_net = (yj - mean_fixed)
g Q_net = (yj - mean_nofixed)
 
drop income_w income_w_sum income_w_min income_w_min_sum 
 
*growth, unadjusted by shares 
g income_w = ones*pilabour 
egen income_w_sum = sum(income_w), by(cname) 
replace income_w_sum = income_w_sum/sum_w_max 
 
g income_w_min = min_ones*min_pitotal 
egen income_w_min_sum = sum(income_w_min), by(cname) 
replace income_w_min_sum = income_w_min_sum/sum_w_min 
 
g growth = (1/(maxyear-minyear))*(income_w_sum/income_w_min_sum - 1) 
 
 
g Q_labour = (gj - growth)
 
g diff_growth = gj_fixed - growth 
 
drop income_w income_w_sum income_w_min income_w_min_sum 
 
*shares of income 
*here we compute the share of income of each generation and how it changed over 
*time, keeping the share of pop fixed, to show in relative terms how much is the 
*actual gain/loss in labour income 
*since labour income = emp*wage(given employment), this allows to capture if 
*there are any distortions in the scale due to small denominators 
 
g income_w = ones*pilabour 
egen income_w_sum = sum(income_w), by(cname) 
g income_w_min = min_ones*min_pitotal 
egen income_w_min_sum = sum(income_w_min), by(cname) 
 
g income_share_max = income_w/income_w_sum 
g income_share_min = income_w_min/income_w_min_sum 
 
g S_labour = (1/(maxyear-minyear))*(income_share_max - income_share_min)
label var S_labour "Difference in Gross Labour Income Shares" 
 
g income_w_fixed = min_ones*pilabour 
egen income_w_sum_fixed = sum(income_w_fixed), by(cname) 
g income_share_max_fixed = income_w_fixed/income_w_sum_fixed 
 
g S_labour_fixed = (1/(maxyear-minyear))*(income_share_max_fixed - income_share_min) 
label var S_labour "Difference in Gross Labour Income Shares, with Fixed Population Shares" 

*put labour = . for countries where it is a net share
g S_labour_gross = S_labour
g S_labour_gross_fixed = S_labour_fixed
replace S_labour_gross = . if(min_net==1)
replace S_labour_gross_fixed = . if(min_net==1)
 
drop income_w income_w_sum income_w_min income_w_min_sum income_share_max income_share_min  income_w_sum_fixed income_w_fixed income_share_max_fixed 
 
*shares of net income 
 
g income_w = ones*net_income 
egen income_w_sum = sum(income_w), by(cname) 
g income_w_min = min_ones*min_net_income 
egen income_w_min_sum = sum(income_w_min), by(cname) 
 
g income_share_max = income_w/income_w_sum 
g income_share_min = income_w_min/income_w_min_sum 
 
g S_net = (1/(maxyear-minyear))*(income_share_max - income_share_min)
label var S_labour "Difference in Gross Labour Income Shares" 
 
g income_w_fixed = min_ones*net_income 
egen income_w_sum_fixed = sum(income_w_fixed), by(cname) 
g income_share_max_fixed = income_w_fixed/income_w_sum_fixed 
 
g S_net_fixed = (1/(maxyear-minyear))*(income_share_max_fixed - income_share_min)
 
 
*shares of generation 
replace sum_w_min = min_ones/sum_w_min 
replace sum_w_max = ones/sum_w_max 
 
******************************************************************************** 
* PLOTS AND TABLES ************************************************************* 
******************************************************************************** 
 
label var sum_w_min "Share (Min Year)" 
label var sum_w_max "Share (Max Year)" 
 
label var Qtilde_labour "Gross Income, fixed shares" 
label var Qtilde_net "Net Income" 
label var Q_labour "Gross Income, non-fixed shares" 
label var diff_growth "Difference of Gross Income Growth, fixed - non-fixed shares" 

label var S_labour "Difference in Labour Income Shares"
label var S_labour_fixed "Difference in Labour Income Shares, Fixed Demographics"
label var S_labour_gross "Difference in Gross Labour Income Shares"
label var S_labour_gross_fixed "Difference in Gross Labour Income Shares, Fixed Demographics"

* START yj table
table cname age_group4, stat(mean yj) 
* END yj table

* START yj_se table
table cname age_group4, stat(mean yj_se) 
* END yj_se table

**********************************
* DECOMPOSITION OF INCOME GROWTH *
**********************************

*make the averages using the initial weights, so that we take out the growth due to changes in the demographics and the associated shares
preserve

collapse (mean) mean_max_net_income = net_income emp_max = emp labour_max = pi_labour_emp pension_max = pipension_cond pension_i_max = pension_indicator tax_max = pxitsc (semean) mean_max_net_income_semean = net_income emp_max_semean = emp labour_max_semean = pi_labour_emp pension_max_semean = pipension_cond pension_i_max_semean = pension_indicator tax_max_semean = pxitsc [aw=min_ones], by(cname)
save ${mydata}max_files, replace

restore

preserve

collapse (mean) mean_net_income_min = min_net_income emp_min = min_emp labour_min = min_pi_labour_emp pension_min = min_pipension_cond pension_i_min = min_pension_indicator tax_min = min_tax (semean) mean_net_income_min_semean = min_net_income emp_min_semean = min_emp labour_min_semean = min_pi_labour_emp pension_min_semean = min_pipension_cond pension_i_min_semean = min_pension_indicator tax_min_semean = min_tax [aw=min_ones], by(cname)
save ${mydata}min_files, replace

restore

capture drop _merge

merge m:1 cname using "${mydata}max_files.dta"
drop _merge
merge m:1 cname using "${mydata}min_files.dta"
drop _merge

g enroll_diff = (enroll - min_enroll)*(1/(maxyear-minyear))*100
g only_enroll_diff = (only_enroll - min_only_enroll)*(1/(maxyear-minyear))*100

g emp_diff = (emp - min_emp)*(1/(maxyear-minyear))*100

display "table of enrolled people that are not employed"
*1_All_statistics, only_enroll sheet
* START only_enroll_diff table
table cname age_group4, stat(mean only_enroll_diff)
* END only_enroll_diff table
*1_All_statistics, only_emp sheet
display "table of employed difference, not scaled by other variables"
* START emp_diff table
table cname age_group4, stat(mean emp_diff)
* END emp_diff table

****************
*wage growth
g t1a = emp*(pi_labour_emp - min_pi_labour_emp)/min_net_income 

*employment growth
g t2a = min_pi_labour_emp*(emp - min_emp)/min_net_income 

*pension growth
g t3a = pension_indicator*(pipension_cond - min_pipension_cond)/min_net_income

*pension participation growth
g t31a = min_pipension_cond*(pension_indicator - min_pension_indicator)/min_net_income

*tax growth
g t4a = (pxitsc - min_tax)/min_net_income

replace t1a = t1a*(1/(maxyear-minyear))
replace t2a = t2a*(1/(maxyear-minyear))
replace t3a = t3a*(1/(maxyear-minyear))
replace t31a = t31a*(1/(maxyear-minyear))
replace t4a = -t4a*(1/(maxyear-minyear))

g total_growth_a = t1a+t2a+t3a+t31a+t4a
*g total_growth_a = (net_income/min_net_income - 1)*(1/(maxyear-minyear))

*2_STAT_Decomposition_components, t1a sheet
* START t1a table
table cname age_group4, stat(mean t1a)
* END t1a table
*2_STAT_Decomposition_components, t2a sheet
* START t2a table
table cname age_group4, stat(mean t2a)
* END t2a table
*2_STAT_Decomposition_components, t3a sheet
* START t3a table
table cname age_group4, stat(mean t3a)
* END t3a table
*2_STAT_Decomposition_components, t31a sheet
* START t31a table
table cname age_group4, stat(mean t31a)
* END t31a table
*2_STAT_Decomposition_components, t4a sheet
* START t4a table
table cname age_group4, stat(mean t4a)
* END t4a table

*employment growth
*2_STAT_Decomposition_components, TOTALa sheet
* START total_growth_a table
table cname age_group4, stat(mean total_growth_a)
* END total_growth_a table

*INCOME GROWTH BY COUNTRY, ADJUSTED
*2_STAT_Decomposition_components, Mean_growth sheet
g net_income_growth = (mean_max_net_income/mean_net_income_min - 1)*(1/(maxyear-minyear))
* START net_income_growth table
table cname age_group4, stat(mean net_income_growth)
* END net_income_growth table

*INCOME GROWTH BY AGE
*2_STAT_Decomposition_components, Actual_total_a sheet
g net_income_growth_age = (net_income/min_net_income - 1)*(1/(maxyear-minyear))
* START net_income_growth_age table
table cname age_group4, stat(mean net_income_growth_age)
* END net_income_growth_age table