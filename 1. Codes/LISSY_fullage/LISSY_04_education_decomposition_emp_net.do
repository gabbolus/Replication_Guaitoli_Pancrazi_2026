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

keep $variables age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet fpimpu pi42 pi411 pi511 educlev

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
					

replace pilabour = pilabour/cpi*100
replace pilabour_gross = pilabour_gross/cpi*100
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

* add taxes back

* for each individual, redistribute taxes across income sources
g tot_income = 0
replace tot_income = tot_income + pilabour if(pilabour!=.)
replace tot_income = tot_income + pipension_cond if(pipension_cond!=.)
replace pilabour = pilabour - pxitsc*pilabour/tot_income if(pilabour!=. & pilabour!=0 & pxitsc!=.)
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
* Shares of education

g educ_college = .
replace educ_college = 1 if(educ==0)
replace educ_college = 0 if (educ!=0 & educ!=.)

g educ_hs = .
replace educ_hs = 1 if(educ==1)
replace educ_hs = 0 if (educ!=1 & educ!=.)

g educ_lh = .
replace educ_lh = 1 if(educ==2)
replace educ_lh = 0 if (educ!=2 & educ!=.)

*START educ_hs2 table
table cname year if(age_group4==2) [aw=weights], stat(mean educ_hs)
*END educ_hs2 table

*START educ_hs4 table
table cname year if(age_group4==5) [aw=weights], stat(mean educ_hs)
*END educ_hs4 table

*START educ_college2 table
table cname year if(age_group4==2) [aw=weights], stat(mean educ_college)
*END educ_college2 table

*START educ_college4 table
table cname year if(age_group4==5) [aw=weights], stat(mean educ_college)
*END educ_college4 table

*START educ_lh2 table
table cname year if(age_group4==2) [aw=weights], stat(mean educ_lh)
*END educ_lh2 table

*START educ_lh4 table
table cname year if(age_group4==5) [aw=weights], stat(mean educ_lh)
*END educ_lh4 table

********************************************************************************
*keep if(emp!=0 & emp!=.)
replace pilabour = 0 if(emp==0)

collapse (mean) net_income pi_labour_emp emp tot_income_employed tot_income_nonemployed (sum) ones [aw=weights], by(cname year age_group4 educ)

keep if(age_group4==2 | age_group4==5)

g yjyt = net_income if(age_group4 == 2)
egen yjy = max(yjyt), by(cname year age_group4 educ)
g yjot = net_income if(age_group4==5)
egen yjo = max(yjot), by(cname year age_group4 educ)

g ljyt = pi_labour_emp if(age_group4 == 2)
egen ljy = max(ljyt), by(cname year age_group4 educ)
g ljot = pi_labour_emp if(age_group4==5)
egen ljo = max(ljot), by(cname year age_group4 educ)

g ejyt = emp if(age_group4 == 2)
egen ejy = max(ejyt), by(cname year age_group4 educ)
g ejot = emp if(age_group4==5)
egen ejo = max(ejot), by(cname year age_group4 educ)

g yejyt = tot_income_employed if(age_group4 == 2)
egen yejy = max(yejyt), by(cname year age_group4 educ)
g yejot = tot_income_employed if(age_group4==5)
egen yejo = max(yejot), by(cname year age_group4 educ)

g ypjyt = tot_income_nonemployed if(age_group4 == 2)
egen ypjy = max(ypjyt), by(cname year age_group4 educ)
g ypjot = tot_income_nonemployed if(age_group4==5)
egen ypjo = max(ypjot), by(cname year age_group4 educ)

g wjyt = ones if(age_group4 == 2)
egen wjy = sum(wjyt), by(cname year age_group4 educ)
egen totjy = sum(wjy), by(cname year age_group4)
replace wjy = wjy/totjy

g wjot = ones if(age_group4==5)
egen wjo = sum(wjot), by(cname year age_group4 educ)
egen totjo = sum(wjo), by(cname year age_group4)
replace wjo = wjo/totjo

*push out the tables

*START y2y table
table cname year if(educ==2 & age_group4 == 2), stat(mean yjy)
*END y2y table
*START y1y table
table cname year if(educ==1 & age_group4 == 2), stat(mean yjy)
*END y1y table
*START y0y table
table cname year if(educ==0 & age_group4 == 2), stat(mean yjy)
*END y0y table

*START y2o table
table cname year if(educ==2 & age_group4==5), stat(mean yjo)
*END y2o table
*START y1o table
table cname year if(educ==1 & age_group4==5), stat(mean yjo)
*END y1o table
*START y0o table
table cname year if(educ==0 & age_group4==5), stat(mean yjo)
*END y0o table

*START w2y table
table cname year if(educ==2 & age_group4 == 2), stat(sum wjy)
*END w2y table
*START w1y table
table cname year if(educ==1 & age_group4 == 2), stat(sum wjy)
*END w1y table
*START w0y table
table cname year if(educ==0 & age_group4 == 2), stat(sum wjy)
*END w0y table

*START w2o table
table cname year if(educ==2 & age_group4==5), stat(sum wjo)
*END w2o table
*START w1o table
table cname year if(educ==1 & age_group4==5), stat(sum wjo)
*END w1o table
*START w0o table
table cname year if(educ==0 & age_group4==5), stat(sum wjo)
*END w0o table



*************************************************************

*START l2y table
table cname year if(educ==2 & age_group4 == 2), stat(mean ljy)
*END l2y table
*START l1y table
table cname year if(educ==1 & age_group4 == 2), stat(mean ljy)
*END l1y table
*START l0y table
table cname year if(educ==0 & age_group4 == 2), stat(mean ljy)
*END l0y table

*START l2o table
table cname year if(educ==2 & age_group4==5), stat(mean ljo)
*END l2o table
*START l1o table
table cname year if(educ==1 & age_group4==5), stat(mean ljo)
*END l1o table
*START l0o table
table cname year if(educ==0 & age_group4==5), stat(mean ljo)
*END l0o table


*START e2y table
table cname year if(educ==2 & age_group4 == 2), stat(mean ejy)
*END e2y table
*START e1y table
table cname year if(educ==1 & age_group4 == 2), stat(mean ejy)
*END e1y table
*START e0y table
table cname year if(educ==0 & age_group4 == 2), stat(mean ejy)
*END e0y table

*START e2o table
table cname year if(educ==2 & age_group4==5), stat(mean ejo)
*END e2o table
*START e1o table
table cname year if(educ==1 & age_group4==5), stat(mean ejo)
*END e1o table
*START e0o table
table cname year if(educ==0 & age_group4==5), stat(mean ejo)
*END e0o table

*START ye2y table
table cname year if(educ==2 & age_group4 == 2), stat(mean yejy)
*END ye2y table
*START ye1y table
table cname year if(educ==1 & age_group4 == 2), stat(mean yejy)
*END ye1y table
*START ye0y table
table cname year if(educ==0 & age_group4 == 2), stat(mean yejy)
*END ye0y table

*START ye2o table
table cname year if(educ==2 & age_group4==5), stat(mean yejo)
*END ye2o table
*START ye1o table
table cname year if(educ==1 & age_group4==5), stat(mean yejo)
*END ye1o table
*START ye0o table
table cname year if(educ==0 & age_group4==5), stat(mean yejo)
*END ye0o table


*START yp2y table
table cname year if(educ==2 & age_group4 == 2), stat(mean ypjy)
*END yp2y table
*START yp1y table
table cname year if(educ==1 & age_group4 == 2), stat(mean ypjy)
*END yp1y table
*START yp0y table
table cname year if(educ==0 & age_group4 == 2), stat(mean ypjy)
*END yp0y table

*START yp2o table
table cname year if(educ==2 & age_group4==5), stat(mean ypjo)
*END yp2o table
*START yp1o table
table cname year if(educ==1 & age_group4==5), stat(mean ypjo)
*END yp1o table
*START yp0o table
table cname year if(educ==0 & age_group4==5), stat(mean ypjo)
*END yp0o table