set linesize 8000

use ${mydata}gguait/incomedata_clean_LIS_gguaitoli_historical, clear

*define age brackets. Graphs print 2, 3 and 4 at the moment
*drop age_group4
drop age_group4
recode age (16/24=1) (25/34=2) (35/44=3) (45/54=4) (55/64=5) (65/74=6), gen(age_group4)
label var age_group4 "Age Group"

label define ages2 1 "16-24" 2 "25-34" 3 "35-44" 4 "45-54" 5 "55-64" 6 "65+"
label values age_group4 ages2

g ones = 1

keep if(year<2004)

keep if(cname=="Australia" | ///
		cname=="Austria" | ///
		cname=="Belgium" | ///
		cname=="Brazil" | ///
		cname=="Canada" | ///
		cname=="Chile" | ///
		cname=="Colombia" | ///
		cname=="Czech Republic" | ///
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

*save ${mydata}/gguait/incomedata_clean_LIS_gguaitoli_historical, replace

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

keep $variables age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet

*take as reference the minyear. Determine the max year such that flag_gross is equal to the minyear one.
*if it is <5 years from minyear, use the flag_gross of maxyear instead.

egen mean_gross = mean(flag_gross), by(cname)

drop if(flag_gross == 0 & mean_gross>=0.5)
drop if(flag_gross == 1 & mean_gross<0.5)

egen minyear = min(year), by(cname)
egen maxyear = max(year), by(cname)

drop mean_gross

*drop obs, in order to keep only the preferred one
drop if year<minyear
drop if year>maxyear

*clean age
keep if(age_group4>=1 & age_group4<=5)

*labour income conditional on employment
g pi_labour_emp = pilabour
replace pi_labour_emp = . if(emp==0 | emp==.)

*put to missing pilabour where it is merely net
g pilabour_gross = pilabour
replace pilabour_gross = . if(flag_gross==1)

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


replace pilabour = pilabour/cpi*100
replace pilabour_gross = pilabour_gross/cpi*100
replace pi_labour_emp = pi_labour_emp/cpi*100
replace net_income = net_income/cpi*100 
replace pipension = pipension/cpi*100 
replace pxitsc = pxitsc/cpi*100

/*
replace pilabour = pilabour/lisppp
replace pilabour_gross = pilabour_gross/lisppp
replace pi_labour_emp = pi_labour_emp/lisppp
replace net_income = net_income/lisppp 
replace net_income_all = net_income_all/lisppp
replace pipension = pipension/lisppp 
replace pxitsc = pxitsc/lisppp
*/

*START obs table
tab cname
*END obs table

preserve

collapse (mean) net_income = net_income [aw=weights], by(cname year age_group4)

reshape wide net_income, i(cname year) j(age_group4)
g income_ratio = net_income4/net_income2

********************************************************************************
*get income ratios

*START income_ratio table
table cname year, stat(mean income_ratio) 
*END income_ratio table

restore

********************************************************************************
*get the mean net income by year and country, and its SE

*START net_income2 table
table cname year if(age_group4==2) [aw=weights], stat(mean net_income)
*END net_income2 table
*START net_income2_semean table
table cname year if(age_group4==2) [aw=weights], stat(semean net_income)
*END net_income2_semean table
*START net_income2_se table
table cname year if(age_group4==2) [aw=weights], stat(sd net_income)
*END net_income2_se table

*START net_income4 table
table cname year if(age_group4==5) [aw=weights], stat(mean net_income)
*END net_income4 table
*START net_income4_semean table
table cname year if(age_group4==5) [aw=weights], stat(semean net_income)
*END net_income4_semean table
*START net_income4_se table
table cname year if(age_group4==5) [aw=weights], stat(sd net_income)
*END net_income4_se table

********************************************************************************
*now take into account that some countries have more observations. Produce a
*pooled table by 3-years windows

recode year (2004/2006=1) (2007/2009=2) (2010/2012=3) (2013/2015=4) (2016/2018=5), gen(wave)
label var wave "Wave"

*START net_income2_wave table
table cname wave if(age_group4==2) [aw=weights], stat(mean net_income)
*END net_income2_wave table
*START net_income2_semean_wave table
table cname wave if(age_group4==2) [aw=weights], stat(semean net_income)
*END net_income2_semean_wave table
*START net_income2_se_wave table
table cname wave if(age_group4==2) [aw=weights], stat(sd net_income)
*END net_income2_se_wave table

*START net_income4_wave table
table cname wave if(age_group4==5) [aw=weights], stat(mean net_income)
*END net_income4_wave table
*START net_income4_semean_wave table
table cname wave if(age_group4==5) [aw=weights], stat(semean net_income)
*END net_income4_semean_wave table
*START net_income4_se_wave table
table cname wave if(age_group4==5) [aw=weights], stat(sd net_income)
*END net_income4_se_wave table

**********************************************************************************
** NET INCOME RATIOS WITH ALL INCOME COMPONENTS **
**********************************************************************************
preserve

collapse (mean) net_income_all = net_income_all [aw=weights], by(cname year age_group4)

reshape wide net_income_all, i(cname year) j(age_group4)
g income_ratio = net_income_all4/net_income_all2

********************************************************************************
*get income ratios

*START income_ratio_all table
table cname year, stat(mean income_ratio) 
*END income_ratio_all table

restore

********************************************************************************
*get the mean net income by year and country, and its SE

*START net_income_all2 table
table cname year if(age_group4==2) [aw=weights], stat(mean net_income_all)
*END net_income_all2 table
*START net_income_all2_semean table
table cname year if(age_group4==2) [aw=weights], stat(semean net_income_all)
*END net_income_all2_semean table
*START net_income_all2_se table
table cname year if(age_group4==2) [aw=weights], stat(sd net_income_all)
*END net_income_all2_se table

*START net_income_all4 table
table cname year if(age_group4==5) [aw=weights], stat(mean net_income_all)
*END net_income_all4 table
*START net_income_all4_semean table
table cname year if(age_group4==5) [aw=weights], stat(semean net_income_all)
*END net_income_all4_semean table
*START net_income_all4_se table
table cname year if(age_group4==5) [aw=weights], stat(sd net_income_all)
*END net_income_all4_se table

********************************************************************************
*now take into account that some countries have more observations. Produce a
*pooled table by 3-years windows

recode year (2004/2006=1) (2007/2009=2) (2010/2012=3) (2013/2015=4) (2016/2018=5), gen(wave)
label var wave "Wave"

*START net_income_all2_wave table
table cname wave if(age_group4==2) [aw=weights], stat(mean net_income_all)
*END net_income_all2_wave table
*START net_income_all2_semean_wave table
table cname wave if(age_group4==2) [aw=weights], stat(semean net_income_all)
*END net_income_all2_semean_wave table
*START net_income_all2_se_wave table
table cname wave if(age_group4==2) [aw=weights], stat(sd net_income_all)
*END net_income_all2_se_wave table

*START net_income_all4_wave table
table cname wave if(age_group4==5) [aw=weights], stat(mean net_income_all)
*END net_income_all4_wave table
*START net_income_all4_semean_wave table
table cname wave if(age_group4==5) [aw=weights], stat(semean net_income_all)
*END net_income_all4_semean_wave table
*START net_income_all4_se_wave table
table cname wave if(age_group4==5) [aw=weights], stat(sd net_income_all)
*END net_income_all4_se_wave table

