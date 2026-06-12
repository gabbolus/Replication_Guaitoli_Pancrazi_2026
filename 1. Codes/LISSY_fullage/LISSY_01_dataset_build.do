sleep 200000

global datasets "au03 au04 au08 au10 au14 au16 au18 at03 at04 at05 at06 at07 at08 at09 at10 at11 at12 at13 at14 at15 at16 at17 at18 at19 be03 be04 be05 be06 be07 be08 be09 be10 be11 be12 be13 be14 be15 be16 be17 be18 be19 br03 br04 br05 br06 br07 br08 br09 br11 br12 br13 br14 br15 br16 br17 br18 br19 ca02 ca03 ca04 ca05 ca06 ca07 ca08 ca09 ca10 ca11 ca12 ca13 ca14 ca15 ca16 ca17 ca18 ca19 cl03 cl06 cl09 cl11 cl13 cl15 cl17 co03 co04 co05 co06 co07 co08 co09 co10 co11 co12 co13 co14 co15 co16 co17 co18 cz04 cz05 cz06 cz07 cz08 cz09 cz10 cz11 cz12 cz13 cz14 cz15 cz16 cz17 cz18 dk04 dk07 dk10 dk13 dk15 dk16 dk17 dk18 dk19 ee04 ee07 ee10 ee13 ee16 es04 es05 es06 es07 es08 es09 es10 es11 es12 es13 es14 es15 es16 es17 es18 es19 fi04 fi07 fi10 fi13 fi16 fr04 fr05 fr06 fr07 fr08 fr09 fr10 fr11 fr12 fr13 fr14 fr15 fr16 fr17 fr18 de03 de04 de05 de06 de07 de08 de09 de10 de11 de12 de13 de14 de15 de16 de17 de18 de19 gr04 gr07 gr10 gr13 gr16 gt06 gt11 gt14 hu91 hu94 hu99 hu05 hu07 hu09 hu12 hu15 ie87 ie94 ie95 ie96 ie00 ie02 ie03 ie04 ie05 ie06 ie07 ie08 ie09 ie10 ie11 ie12 ie13 ie14 ie15 ie16 ie17 ie18 ie19 il92 il97 il01 il02 il03 il04 il05 il06 il07 il08 il09 il10 il11 il12 il13 il14 il15 il16 il17 il18 il19 it91 it93 it95  it04 it06 it08 it10 it12 it14 it16 mx92 mx04 mx05 mx06 mx08 mx10 mx12 mx14 mx16 mx18 nl04 nl05 nl06 nl07 nl08 nl09 nl10 nl11 nl12 nl13 nl14 nl15 nl16 nl17 nl18 nl19 no04 no07 no10 no13 no16 no19 py03 py04 py05 py06 py07 py08 py09 py10 py11 py12 py13 py14 py15 py16 py17 py18 py19 pe04 pe05 pe06 pe07 pe08 pe09 pe10 pe11 pe12 pe13 pe14 pe15 pe16 pe17 pe18 pe19 pl04 pl05 pl06 pl07 pl08 pl09 pl10 pl11 pl12 pl13 pl14 pl15 pl16 pl17 pl18 pl19 ro06 ro07 ro08 ro09 ro10 ro11 ro12 ro13 ro14 ro15 ro16 ro17 ro18 ro19 rs06 rs07 rs08 rs09 rs10 rs11 rs12 rs13 rs14 rs15 rs16 rs17 rs18 sk04 sk07 sk10 sk13 sk14 sk15 sk16 sk17 sk18 si04 si07 si10 si12 si15 se03 se04 se05 se06 se07 se08 se09 se10 se11 se12 se13 se14 se15 se16 se17 se18 se19 ch02 ch04 ch06 ch07 ch08 ch09 ch10 ch11 ch12 ch13 ch14 ch15 ch16 ch17 ch18 ch19 uk03 uk04 uk05 uk06 uk07 uk08 uk09 uk10 uk11 uk12 uk13 uk14 uk15 uk16 uk17 uk18 uk19 us03 us04 us05 us06 us07 us08 us09 us10 us11 us12 us13 us14 us15 us16 us17 us18 us19 uy04 uy05 uy06 uy07 uy08 uy09 uy10 uy11 uy12 uy13 uy14 uy15 uy16 uy17 uy18 uy19"

* define the variables to load, across different datasets
global fundamental "cname year wave iso2 hid pid age educlev grossnet ppopwgt parents pwgt relation sex enroll edyrs nchildren"
global individual "pitotal pxitsc pxitax pilabour pipension emp lfs fyft hourstot wexptl occa1 occb1 occ1_c temp1 ptime1 hours1 pi11 pi12 pi31 pi32 pi33 pi42 pi43 pi44 pi411 pi511"
global household "hitotal hicapital hitransfer hipension hpopwgt hwgt nhhmem nhhmem17 hi412 hi45 hi46"

lissyuse, lis cc($datasets) pvars($fundamental $individual) hvars($household) select(age>=16)

* calculate net income, depending on whether income is reported gross or net
g net_income = pitotal - pxitsc if(grossnet>=100 & grossnet<=199)
replace net_income = pitotal if(grossnet==200)
replace net_income = pitotal - pxitsc if(grossnet>=300 & grossnet<=400)

* flag that income is problematic if net/gross reporting is mixed or its nature is missing
g flag_income = ((grossnet>=300 & grossnet<=400) | grossnet==.)

* merge PPP data to the dataset
merge m:1 cname year using $myincl/ppp_2017.dta
keep if _merge==3

tab cname

save ${mydata}gguait/incomedata_clean_LIS_gguaitoli, replace
