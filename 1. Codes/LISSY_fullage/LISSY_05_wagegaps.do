global name "gguaitoli"
*global name "rpancrazi"

use ${mydata}gguait/incomedata_clean_LIS_gguaitoli, clear

keep if year>=2004 & year<=2018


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

* for all individuals
global variables " pilabour net_income pxitsc"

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
replace pilabour = . if(emp!=1)

g weights = 0
egen rel_flag = max(relation)

*automatic switch according to whether you have dropped or not all non-household heads
replace weights = ppopwgt if(rel_flag!=1000)
replace weights = hpopwgt if(rel_flag==1000)

keep $variables age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet fpimpu pi42 pi411 pi511 educlev pi11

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

*put to missing pilabour where it is merely net
g pilabour_gross = pilabour
replace pilabour_gross = . if(flag_gross==1)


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
					

/*
replace pilabour = pilabour/cpi*100
replace pilabour_gross = pilabour_gross/cpi*100
replace pi_labour_emp = pi_labour_emp/cpi*100
replace net_income = net_income/cpi*100 
replace pipension = pipension/cpi*100 
replace pxitsc = pxitsc/cpi*100
*/

replace pilabour = pilabour/lisppp
replace pilabour_gross = pilabour_gross/lisppp
replace pi_labour_emp = pi_labour_emp/lisppp
replace net_income = net_income/lisppp 
replace pipension = pipension/lisppp 
replace pxitsc = pxitsc/lisppp

*transfers
g transfer = subsidy + pipension
replace pipension = transfer

*make pensions conditional on receiving one
g pension_indicator = (pipension>0)

g pipension_cond = pipension
replace pipension_cond = . if(pipension<=0)

* add taxes back

* for each individual, redistribute taxes across income sources
g tot_income = 0
g wage_labour_ratio = pi11/pilabour
replace tot_income = tot_income + pilabour if(pilabour!=.)
replace tot_income = tot_income + pipension_cond if(pipension_cond!=.)
replace pilabour = pilabour - pxitsc*pilabour/tot_income if(pilabour!=. & pilabour!=0 & pxitsc!=.)
replace pi11 = pi11 - pxitsc*pi11*wage_labour_ratio/tot_income if(pi11!=. & pi11!=0 & pxitsc!=.)
replace pipension_cond = pipension_cond - pxitsc*pipension_cond/tot_income if(pipension_cond!=. & pipension_cond!=. & pxitsc!=.)
replace pxitsc = 0

*labour income conditional on employment
g pi_labour_emp = pilabour
replace pi_labour_emp = . if(emp==0 | emp==.)

********************************************************************************
* education part
g educ =.

replace educ = 0 if(educlev>=300)
replace educ = 1 if(educlev<300)
replace educ = 2 if(educlev<200)
replace educ = . if(educlev ==.)

keep if educ !=.

egen labour_cap = median(pi_labour_emp), by(cname year age_group4 educ)
replace pi_labour_emp = 7*labour_cap if(pi_labour_emp>7*labour_cap)
replace pi_labour_emp = . if(emp==0 | emp==.)
replace pilabour = pi_labour_emp if(pi_labour_emp!=.)

g tot_income_employed = tot_income
replace tot_income_employed = . if(emp==0 | emp==.)

g tot_income_nonemployed = tot_income
replace tot_income_nonemployed = . if(emp==1)
********************************************************************************
*get the mean net income by year and country, and its SE

*START net_income2 table
table cname year if(age_group4==2) [aw=weights], stat(mean pilabour)
*END net_income2 table
*START net_income2_semean table
table cname year if(age_group4==2) [aw=weights], stat(semean pilabour)
*END net_income2_semean table
*START net_income2_se table
table cname year if(age_group4==2) [aw=weights], stat(sd pilabour)
*END net_income2_se table

*START net_income4 table
table cname year if(age_group4==5) [aw=weights], stat(mean pilabour)
*END net_income4 table
*START net_income4_semean table
table cname year if(age_group4==5) [aw=weights], stat(semean pilabour)
*END net_income4_semean table
*START net_income4_se table
table cname year if(age_group4==5) [aw=weights], stat(sd pilabour)
*END net_income4_se table

********************************************************************************
*now take into account that some countries have more observations. Produce a
*pooled table by 3-years windows

recode year (2004/2006=1) (2007/2009=2) (2010/2012=3) (2013/2015=4) (2016/2018=5), gen(year_group)
label var year_group "Wave"

*START net_income2_year_group table
table cname year_group if(age_group4==2) [aw=weights], stat(mean pilabour)
*END net_income2_year_group table
*START net_income2_semean_year_group table
table cname year_group if(age_group4==2) [aw=weights], stat(semean pilabour)
*END net_income2_semean_year_group table
*START net_income2_se_year_group table
table cname year_group if(age_group4==2) [aw=weights], stat(sd pilabour)
*END net_income2_se_year_group table

*START net_income4_year_group table
table cname year_group if(age_group4==5) [aw=weights], stat(mean pilabour)
*END net_income4_year_group table
*START net_income4_semean_year_group table
table cname year_group if(age_group4==5) [aw=weights], stat(semean pilabour)
*END net_income4_semean_year_group table
*START net_income4_se_year_group table
table cname year_group if(age_group4==5) [aw=weights], stat(sd pilabour)
*END net_income4_se_year_group table

