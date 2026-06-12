global name "gguaitoli"
*global name "rpancrazi"

use ${mydata}/gguait/incomedata_clean_LIS_gguaitoli, clear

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

keep $variables age_group4 cname year cpi weights ones flag_gross iso2 emp pipension pxitsc emp_educ only_enroll enroll grossnet fpimpu pi42 pi411 pi511 educlev age sex

egen mean_gross = mean(flag_gross), by(cname)

drop if(flag_gross == 0 & mean_gross>=0.5)
drop if(flag_gross == 1 & mean_gross<0.5)

egen minyear = min(year), by(cname)
egen maxyear = max(year), by(cname)

drop mean_gross

*drop obs, in order to keep only the preferred one
drop if year<minyear
drop if year>maxyear

* recode age
recode age (16/24=1) (25/34=2) (35/44=3) (45/54=4) (55/64=5) (65/74=6), gen(age_group6)

*clean age
keep if(age_group6>=1 & age_group6<=6)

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

egen labour_cap = median(pi_labour_emp), by(cname year age_group6 educ)
*replace pi_labour_emp = 7*labour_cap if(pi_labour_emp>7*labour_cap)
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
table cname year if(age_group6==2) [aw=weights], stat(mean educ_hs)
*END educ_hs2 table

*START educ_hs3 table
table cname year if(age_group6==3) [aw=weights], stat(mean educ_hs)
*END educ_hs3 table

*START educ_hs4 table
table cname year if(age_group6==4) [aw=weights], stat(mean educ_hs)
*END educ_hs4 table

*START educ_hs5 table
table cname year if(age_group6==5) [aw=weights], stat(mean educ_hs)
*END educ_hs5 table

*START educ_hs6 table
table cname year if(age_group6==6) [aw=weights], stat(mean educ_hs)
*END educ_hs6 table

*START educ_college2 table
table cname year if(age_group6==2) [aw=weights], stat(mean educ_college)
*END educ_college2 table

*START educ_college3 table
table cname year if(age_group6==3) [aw=weights], stat(mean educ_college)
*END educ_college3 table

*START educ_college4 table
table cname year if(age_group6==4) [aw=weights], stat(mean educ_college)
*END educ_college4 table

*START educ_college5 table
table cname year if(age_group6==5) [aw=weights], stat(mean educ_college)
*END educ_college5 table

*START educ_college6 table
table cname year if(age_group6==6) [aw=weights], stat(mean educ_college)
*END educ_college6 table

*START educ_lh2 table
table cname year if(age_group6==2) [aw=weights], stat(mean educ_lh)
*END educ_lh2 table

*START educ_lh3 table
table cname year if(age_group6==3) [aw=weights], stat(mean educ_lh)
*END educ_lh3 table

*START educ_lh4 table
table cname year if(age_group6==4) [aw=weights], stat(mean educ_lh)
*END educ_lh4 table

*START educ_lh5 table
table cname year if(age_group6==5) [aw=weights], stat(mean educ_lh)
*END educ_lh5 table

*START educ_lh6 table
table cname year if(age_group6==6) [aw=weights], stat(mean educ_lh)
*END educ_lh6 table

********************************************************************************
*keep if(emp!=0 & emp!=.)
replace pilabour = 0 if(emp==0)

collapse (mean) net_income pi_labour_emp emp tot_income_employed tot_income_nonemployed (sum) ones weights [aw=weights], by(cname year age_group6 educ)

keep if(age_group6>=2)

* income
g yj2t = net_income if(age_group6 == 2)
egen yj2 = max(yj2t), by(cname year age_group6 educ)
g yj3t = net_income if(age_group6 == 3)
egen yj3 = max(yj3t), by(cname year age_group6 educ)
g yj4t = net_income if(age_group6 == 4)
egen yj4 = max(yj4t), by(cname year age_group6 educ)
g yj5t = net_income if(age_group6 == 5)
egen yj5 = max(yj5t), by(cname year age_group6 educ)
g yj6t = net_income if(age_group6 == 6)
egen yj6 = max(yj6t), by(cname year age_group6 educ)

* labour income of the employed
g lj2t = pi_labour_emp if(age_group6 == 2)
egen lj2 = max(lj2t), by(cname year age_group6 educ)
g lj3t = pi_labour_emp if(age_group6 == 3)
egen lj3 = max(lj3t), by(cname year age_group6 educ)
g lj4t = pi_labour_emp if(age_group6 == 4)
egen lj4 = max(lj4t), by(cname year age_group6 educ)
g lj5t = pi_labour_emp if(age_group6 == 5)
egen lj5 = max(lj5t), by(cname year age_group6 educ)
g lj6t = pi_labour_emp if(age_group6 == 6)
egen lj6 = max(lj6t), by(cname year age_group6 educ)

* employment satus
g ej2t = emp if(age_group6 == 2)
egen ej2 = max(ej2t), by(cname year age_group6 educ)
g ej3t = emp if(age_group6 == 3)
egen ej3 = max(ej3t), by(cname year age_group6 educ)
g ej4t = emp if(age_group6 == 4)
egen ej4 = max(ej4t), by(cname year age_group6 educ)
g ej5t = emp if(age_group6 == 5)
egen ej5 = max(ej5t), by(cname year age_group6 educ)
g ej6t = emp if(age_group6 == 6)
egen ej6 = max(ej6t), by(cname year age_group6 educ)

* total income of the employed
g yej2t = tot_income_employed if(age_group6 == 2)
egen yej2 = max(yej2t), by(cname year age_group6 educ)
g yej3t = tot_income_employed if(age_group6 == 3)
egen yej3 = max(yej3t), by(cname year age_group6 educ)
g yej4t = tot_income_employed if(age_group6 == 4)
egen yej4 = max(yej4t), by(cname year age_group6 educ)
g yej5t = tot_income_employed if(age_group6 == 5)
egen yej5 = max(yej5t), by(cname year age_group6 educ)
g yej6t = tot_income_employed if(age_group6 == 6)
egen yej6 = max(yej6t), by(cname year age_group6 educ)

* total income of the non-employed
g ypj2t = tot_income_nonemployed if(age_group6 == 2)
egen ypj2 = max(ypj2t), by(cname year age_group6 educ)
g ypj3t = tot_income_nonemployed if(age_group6 == 3)
egen ypj3 = max(ypj3t), by(cname year age_group6 educ)
g ypj4t = tot_income_nonemployed if(age_group6 == 4)
egen ypj4 = max(ypj4t), by(cname year age_group6 educ)
g ypj5t = tot_income_nonemployed if(age_group6 == 5)
egen ypj5 = max(ypj5t), by(cname year age_group6 educ)
g ypj6t = tot_income_nonemployed if(age_group6 == 6)
egen ypj6 = max(ypj6t), by(cname year age_group6 educ)

* weights
g wj2t = weights if(age_group6 == 2)
egen wj2 = sum(wj2t), by(cname year age_group6)
g wj3t = weights if(age_group6 == 3)
egen wj3 = sum(wj3t), by(cname year age_group6)
g wj4t = weights if(age_group6 == 4)
egen wj4 = sum(wj4t), by(cname year age_group6)
g wj5t = weights if(age_group6 == 5)
egen wj5 = sum(wj5t), by(cname year age_group6)
g wj6t = weights if(age_group6 == 6)
egen wj6 = sum(wj6t), by(cname year age_group6)

egen w_4 = mean(wj4), by(cname year)
egen w_3 = mean(wj3), by(cname year)
egen w_2 = mean(wj2), by(cname year)
egen w_5 = mean(wj5), by(cname year)
egen w_6 = mean(wj6), by(cname year)
g wtot = w_4 + w_3 + w_2 + w_5 + w_6
* g wtot = w_4 + w_3 + w_2 + w_5

replace wj2 = wj2/wtot
replace wj3 = wj3/wtot
replace wj4 = wj4/wtot
replace wj5 = wj5/wtot
*replace wj6 = wj6/wtot
*push out the tables

*START y22 table
table cname year if(educ==2 & age_group6 == 2), stat(mean yj2)
*END y22 table
*START y12 table
table cname year if(educ==1 & age_group6 == 2), stat(mean yj2)
*END y12 table
*START y02 table
table cname year if(educ==0 & age_group6 == 2), stat(mean yj2)
*END y02 table

*START y23 table
table cname year if(educ==2 & age_group6 == 3), stat(mean yj3)
*END y23 table
*START y13 table
table cname year if(educ==1 & age_group6 == 3), stat(mean yj3)
*END y13 table
*START y03 table
table cname year if(educ==0 & age_group6 == 3), stat(mean yj3)
*END y03 table

*START y24 table
table cname year if(educ==2 & age_group6 == 4), stat(mean yj4)
*END y24 table
*START y14 table
table cname year if(educ==1 & age_group6 == 4), stat(mean yj4)
*END y14 table
*START y04 table
table cname year if(educ==0 & age_group6 == 4), stat(mean yj4)
*END y04 table

*START y25 table
table cname year if(educ==2 & age_group6 == 5), stat(mean yj5)
*END y25 table
*START y15 table
table cname year if(educ==1 & age_group6 == 5), stat(mean yj5)
*END y15 table
*START y05 table
table cname year if(educ==0 & age_group6 == 5), stat(mean yj5)
*END y05 table

*START y26 table
table cname year if(educ==2 & age_group6 == 6), stat(mean yj6)
*END y26 table
*START y16 table
table cname year if(educ==1 & age_group6 == 6), stat(mean yj6)
*END y16 table
*START y06 table
table cname year if(educ==0 & age_group6 == 6), stat(mean yj6)
*END y06 table

*START N_2 table
table cname year if(age_group6 == 2), stat(mean wj2)
*END N_2 table

*START N_3 table
table cname year if(age_group6 == 3), stat(mean wj3)
*END N_3 table

*START N_4 table
table cname year if(age_group6 == 4), stat(mean wj4)
*END N_4 table

*START N_5 table
table cname year if(age_group6 == 5), stat(mean wj5)
*END N_5 table

*START N_6 table
table cname year if(age_group6 == 6), stat(mean wj6)
*END N_6 table

*************************************************************

*START l22 table
table cname year if(educ==2 & age_group6 == 2), stat(mean lj2)
*END l22 table
*START l12 table
table cname year if(educ==1 & age_group6 == 2), stat(mean lj2)
*END l12 table
*START l02 table
table cname year if(educ==0 & age_group6 == 2), stat(mean lj2)
*END l02 table


*START l23 table
table cname year if(educ==2 & age_group6 == 3), stat(mean lj3)
*END l23 table
*START l13 table
table cname year if(educ==1 & age_group6 == 3), stat(mean lj3)
*END l13 table
*START l03 table
table cname year if(educ==0 & age_group6 == 3), stat(mean lj3)
*END l03 table

*START l24 table
table cname year if(educ==2 & age_group6 == 4), stat(mean lj4)
*END l24 table
*START l14 table
table cname year if(educ==1 & age_group6 == 4), stat(mean lj4)
*END l14 table
*START l04 table
table cname year if(educ==0 & age_group6 == 4), stat(mean lj4)
*END l04 table

*START l25 table
table cname year if(educ==2 & age_group6 == 5), stat(mean lj5)
*END l25 table
*START l15 table
table cname year if(educ==1 & age_group6 == 5), stat(mean lj5)
*END l15 table
*START l05 table
table cname year if(educ==0 & age_group6 == 5), stat(mean lj5)
*END l05 table

*START l26 table
table cname year if(educ==2 & age_group6 == 6), stat(mean lj6)
*END l26 table
*START l16 table
table cname year if(educ==1 & age_group6 == 6), stat(mean lj6)
*END l16 table
*START l06 table
table cname year if(educ==0 & age_group6 == 6), stat(mean lj6)
*END l06 table

*START e22 table
table cname year if(educ==2 & age_group6 == 2), stat(mean ej2)
*END e22 table
*START e12 table
table cname year if(educ==1 & age_group6 == 2), stat(mean ej2)
*END e12 table
*START e02 table
table cname year if(educ==0 & age_group6 == 2), stat(mean ej2)
*END e02 table

*START e23 table
table cname year if(educ==2 & age_group6 == 3), stat(mean ej3)
*END e23 table
*START e13 table
table cname year if(educ==1 & age_group6 == 3), stat(mean ej3)
*END e13 table
*START e03 table
table cname year if(educ==0 & age_group6 == 3), stat(mean ej3)
*END e03 table

*START e24 table
table cname year if(educ==2 & age_group6 == 4), stat(mean ej4)
*END e24 table
*START e14 table
table cname year if(educ==1 & age_group6 == 4), stat(mean ej4)
*END e14 table
*START e04 table
table cname year if(educ==0 & age_group6 == 4), stat(mean ej4)
*END e04 table

*START e25 table
table cname year if(educ==2 & age_group6 == 5), stat(mean ej5)
*END e25 table
*START e15 table
table cname year if(educ==1 & age_group6 == 5), stat(mean ej5)
*END e15 table
*START e05 table
table cname year if(educ==0 & age_group6 == 5), stat(mean ej5)
*END e05 table

*START e26 table
table cname year if(educ==2 & age_group6 == 6), stat(mean ej6)
*END e26 table
*START e16 table
table cname year if(educ==1 & age_group6 == 6), stat(mean ej6)
*END e16 table
*START e06 table
table cname year if(educ==0 & age_group6 == 6), stat(mean ej6)
*END e06 table

*START ye22 table
table cname year if(educ==2 & age_group6 == 2), stat(mean yej2)
*END ye22 table
*START ye12 table
table cname year if(educ==1 & age_group6 == 2), stat(mean yej2)
*END ye12 table
*START ye02 table
table cname year if(educ==0 & age_group6 == 2), stat(mean yej2)
*END ye02 table

*START ye23 table
table cname year if(educ==2 & age_group6 == 3), stat(mean yej3)
*END ye23 table
*START ye13 table
table cname year if(educ==1 & age_group6 == 3), stat(mean yej3)
*END ye13 table
*START ye03 table
table cname year if(educ==0 & age_group6 == 3), stat(mean yej3)
*END ye03 table

*START ye24 table
table cname year if(educ==2 & age_group6 == 4), stat(mean yej4)
*END ye24 table
*START ye14 table
table cname year if(educ==1 & age_group6 == 4), stat(mean yej4)
*END ye14 table
*START ye04 table
table cname year if(educ==0 & age_group6 == 4), stat(mean yej4)
*END ye04 table

*START ye25 table
table cname year if(educ==2 & age_group6 == 5), stat(mean yej5)
*END ye25 table
*START ye15 table
table cname year if(educ==1 & age_group6 == 5), stat(mean yej5)
*END ye15 table
*START ye05 table
table cname year if(educ==0 & age_group6 == 5), stat(mean yej5)
*END ye05 table

*START ye26 table
table cname year if(educ==2 & age_group6 == 6), stat(mean yej6)
*END ye26 table
*START ye16 table
table cname year if(educ==1 & age_group6 == 6), stat(mean yej6)
*END ye16 table
*START ye06 table
table cname year if(educ==0 & age_group6 == 6), stat(mean yej6)
*END ye06 table

*START yp22 table
table cname year if(educ==2 & age_group6 == 2), stat(mean ypj2)
*END yp22 table
*START yp12 table
table cname year if(educ==1 & age_group6 == 2), stat(mean ypj2)
*END yp12 table
*START yp02 table
table cname year if(educ==0 & age_group6 == 2), stat(mean ypj2)
*END yp02 table

*START yp23 table
table cname year if(educ==2 & age_group6 == 3), stat(mean ypj3)
*END yp23 table
*START yp13 table
table cname year if(educ==1 & age_group6 == 3), stat(mean ypj3)
*END yp13 table
*START yp03 table
table cname year if(educ==0 & age_group6 == 3), stat(mean ypj3)
*END yp03 table

*START yp24 table
table cname year if(educ==2 & age_group6 == 4), stat(mean ypj4)
*END yp24 table
*START yp14 table
table cname year if(educ==1 & age_group6 == 4), stat(mean ypj4)
*END yp14 table
*START yp04 table
table cname year if(educ==0 & age_group6 == 4), stat(mean ypj4)
*END yp04 table

*START yp25 table
table cname year if(educ==2 & age_group6 == 5), stat(mean ypj5)
*END yp25 table
*START yp15 table
table cname year if(educ==1 & age_group6 == 5), stat(mean ypj5)
*END yp15 table
*START yp05 table
table cname year if(educ==0 & age_group6 == 5), stat(mean ypj5)
*END yp05 table

*START yp26 table
table cname year if(educ==2 & age_group6 == 6), stat(mean ypj6)
*END yp26 table
*START yp16 table
table cname year if(educ==1 & age_group6 == 6), stat(mean ypj6)
*END yp16 table
*START yp06 table
table cname year if(educ==0 & age_group6 == 6), stat(mean ypj6)
*END yp06 table