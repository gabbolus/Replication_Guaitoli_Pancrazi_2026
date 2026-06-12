global name "gguaitoli"
*global name "rpancrazi"

use ${mydata}gguait/incomedata_clean_LIS_gguaitoli, replace
*flag observations without gross
g flag_gross = 0
replace flag_gross = 1 if(grossnet==200)
replace flag_gross = 1 if(grossnet>350)
replace flag_gross = 1 if(cname=="Italy") //fix the fact that Italy has two gross years, but the methodology is identical

*fix the fact that some net-income countries report taxes
replace pxitsc = 0 if(grossnet==200)	

tab cname
		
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
global variables " pilabour net_income"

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

drop if (flag_income==1 & cname!="Paraguay")

g weights = 0
egen rel_flag = max(relation)

*automatic switch according to whether you have dropped or not all non-household heads
replace weights = ppopwgt if(rel_flag!=1000)
replace weights = hpopwgt if(rel_flag==1000)

keep $variables age age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet fpimpu pi42 pi411 pi511 sex
 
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

tab cname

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

keep if(year==minyear | year==maxyear)

* for each individual, redistribute taxes across income sources
g tot_income = 0
replace tot_income = tot_income + pi_labour_emp if(pi_labour_emp!=.)
replace tot_income = tot_income + pipension_cond if(pipension_cond!=.)
replace pi_labour_emp = pi_labour_emp - pxitsc*pi_labour_emp/tot_income if(pi_labour_emp!=. & pi_labour_emp!=0 & pxitsc!=.)
replace pipension_cond = pipension_cond - pxitsc*pipension_cond/tot_income if(pipension_cond!=. & pipension_cond!=0 & pxitsc!=.)
replace pxitsc = 0

* drop individuals who are above the minimum pension age of each cname
g min_pension_age = .
replace min_pension_age = 55 if(cname=="Australia")
replace min_pension_age = 65 if(cname=="Austria" & sex==1)
replace min_pension_age = 60 if(cname=="Austria" & sex==2)
replace min_pension_age = 60 if(cname=="Belgium")
replace min_pension_age = 60 if(cname=="Canada")
replace min_pension_age = 60 if(cname=="Czech Republic" & sex==1)
replace min_pension_age = 58 if(cname=="Czech Republic" & sex==2)
replace min_pension_age = 67 if(cname=="Denmark")
replace min_pension_age = 60 if(cname=="Finland")
replace min_pension_age = 60 if(cname=="France")
replace min_pension_age = 63 if(cname=="Germany")
replace min_pension_age = 57 if(cname=="Greece")
replace min_pension_age = 65 if(cname=="Ireland")
replace min_pension_age = 55 if(cname=="Italy")
replace min_pension_age = 65 if(cname=="Mexico" & sex==1)
replace min_pension_age = 60 if(cname=="Mexico" & sex==2)
replace min_pension_age = 60 if(cname=="Netherlands")
replace min_pension_age = 67 if(cname=="Norway")
replace min_pension_age = 65 if(cname=="Poland" & sex==1)
replace min_pension_age = 60 if(cname=="Poland" & sex==2)
replace min_pension_age = 65 if(cname=="Portugal")
replace min_pension_age = 60 if(cname=="Slovakia")
replace min_pension_age = 60 if(cname=="Spain")
replace min_pension_age = 61 if(cname=="Sweden")
replace min_pension_age = 63 if(cname=="Switzerland" & sex==1)
replace min_pension_age = 62 if(cname=="Switzerland" & sex==2)
replace min_pension_age = 65 if(cname=="United Kingdom")
replace min_pension_age = 62 if(cname=="United States")
replace min_pension_age = 65 if(cname=="Israel" & sex==1)
replace min_pension_age = 60 if(cname=="Israel" & sex==2)

replace min_pension_age = 62 if(cname=="Colombia" & sex==1)
replace min_pension_age = 57 if(cname=="Colombia" & sex==2)
replace min_pension_age = 55 if(cname=="Brazil" & sex==1)
replace min_pension_age = 53 if(cname=="Brazil" & sex==2)
replace min_pension_age = 65 if(cname=="Chile" & sex==1)
replace min_pension_age = 60 if(cname=="Chile" & sex==2)
replace min_pension_age = 63 if(cname=="Estonia" & sex==1)
replace min_pension_age = 59 if(cname=="Estonia" & sex==2)
replace min_pension_age = 55 if(cname=="Paraguay")
replace min_pension_age = 55 if(cname=="Romania")
replace min_pension_age = 53 if(cname=="Serbia" & sex==1)
replace min_pension_age = 53 if(cname=="Serbia" & sex==2)
replace min_pension_age = 63 if(cname=="Slovenia" & sex==1)
replace min_pension_age = 60 if(cname=="Slovenia" & sex==2)
replace min_pension_age = 55 if(cname=="Peru" & sex==1)
replace min_pension_age = 53 if(cname=="Peru" & sex==2)
replace min_pension_age = 60 if(cname=="Uruguay")

drop if age>=min_pension_age

***********************
**** collapse here ****
***********************
collapse (mean) pilabour pilabour_gross pi_labour_emp net_income emp emp_educ enroll only_enroll pipension pension_indicator pipension_cond pxitsc (semean) net_income_semean = net_income (max) minyear maxyear flag_gross min_net (sum) ones [aw=weights], by(cname year age_group4 sex)

*what countries are net/gross?
table cname age_group4, stat(mean min_net) 

merge m:1 cname using "${mydata}iso_file.dta"


g min_pitotalt = pilabour if(year==minyear)
egen min_pitotal = max(min_pitotalt), by(cname age_group4 sex)

g min_net_incomet = net_income if(year==minyear)
egen min_net_income = max(min_net_incomet), by(cname age_group4 sex)

g min_net_income_semeant = net_income_semean if(year==minyear)
egen min_net_income_semean = max(min_net_income_semeant), by(cname age_group4 sex)

g min_empt = emp if(year==minyear)
egen min_emp = max(min_empt), by(cname age_group4 sex)

g min_pi_labour_empt = pi_labour_emp if(year==minyear)
egen min_pi_labour_emp = max(min_pi_labour_empt), by(cname age_group4 sex)

g min_pensiont = pipension if(year==minyear)
egen min_pension = max(min_pensiont), by(cname age_group4 sex)

g min_pipension_condt = pipension_cond if(year==minyear)
egen min_pipension_cond = max(min_pipension_condt), by(cname age_group4 sex)

g min_pension_indicatort = pension_indicator if(year==minyear)
egen min_pension_indicator = max(min_pension_indicatort), by(cname age_group4 sex)

g min_taxt = pxitsc if(year==minyear)
egen min_tax = max(min_taxt), by(cname age_group4 sex)

g min_onest = ones if(year==minyear)
egen min_ones = max(min_onest), by(cname age_group4 sex)

keep if(year==maxyear)
keep if(sex==1 | sex==2)
 
**********************************
* DECOMPOSITION OF INCOME GROWTH *
**********************************

*make the averages using the initial weights, so that we take out the growth due to changes in the demographics and the associated shares
preserve

collapse (mean) mean_max_net_income = net_income emp_max = emp labour_max = pi_labour_emp pension_max = pipension_cond pension_i_max = pension_indicator tax_max = pxitsc (semean) mean_max_net_income_semean = net_income emp_max_semean = emp labour_max_semean = pi_labour_emp pension_max_semean = pipension_cond pension_i_max_semean = pension_indicator tax_max_semean = pxitsc [aw=min_ones], by(cname sex)
save ${mydata}max_files, replace

restore

preserve

collapse (mean) mean_net_income_min = min_net_income emp_min = min_emp labour_min = min_pi_labour_emp pension_min = min_pipension_cond pension_i_min = min_pension_indicator tax_min = min_tax (semean) mean_net_income_min_semean = min_net_income emp_min_semean = min_emp labour_min_semean = min_pi_labour_emp pension_min_semean = min_pipension_cond pension_i_min_semean = min_pension_indicator tax_min_semean = min_tax [aw=min_ones], by(cname sex)
save ${mydata}min_files, replace

restore

capture drop _merge

merge m:1 cname sex using "${mydata}max_files.dta"
drop _merge
merge m:1 cname sex using "${mydata}min_files.dta"
drop _merge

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

** MALE **

* START t1a_male_pension table
table cname age_group4 if(sex==1), stat(mean t1a)
* END t1a_male_pension table

* START t2a_male_pension table
table cname age_group4 if(sex==1), stat(mean t2a)
* END t2a_male_pension table

* START t3a_male_pension table
table cname age_group4 if(sex==1), stat(mean t3a)
* END t3a_male_pension table

* START t31a_male_pension table
table cname age_group4 if(sex==1), stat(mean t31a)
* END t31a_male_pension table

* START t4a_male_pension table
table cname age_group4 if(sex==1), stat(mean t4a)
* END t4a_male_pension table

** FEMALE **

* START t1a_female_pension table
table cname age_group4 if(sex==2), stat(mean t1a)
* END t1a_female_pension table

* START t2a_female_pension table
table cname age_group4 if(sex==2), stat(mean t2a)
* END t2a_female_pension table

* START t3a_female_pension table
table cname age_group4 if(sex==2), stat(mean t3a)
* END t3a_female_pension table

* START t31a_female_pension table
table cname age_group4 if(sex==2), stat(mean t31a)
* END t31a_female_pension table

* START t4a_female_pension table
table cname age_group4 if(sex==2), stat(mean t4a)
* END t4a_female_pension table