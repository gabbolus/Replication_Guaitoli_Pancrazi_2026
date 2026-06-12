sleep 200000

global datasets "au81 au85 au89 au95 au01 at94 at95 at96 at97 at98 at99 at00 be85 be88 be92 be95 be97 be00 br81 br82 br83 br84 br85 br86 br87 br88 br89 br90 br92 br93 br95 br96 br97 br98 br99 br01 br02 ca71 ca73 ca75 ca77 ca79 ca81 ca82 ca84 ca86 ca87 ca88 ca89 ca90 ca91 ca92 ca93 ca94 ca95 ca96 ca97 ca98 ca99 ca00 ca01 ca02 cl90 cl92 cl94 cl96 cl98 cl00 cz92 cz96 cz02 dk87 dk92 dk95 dk00 fi87 fi91 fi95 fr70 fr75 fr79 fr84 fr90 fr96 fr97 de73 de78 de83 de84 de85 de86 de87 de88 de89 de90 de91 de92 de93 de94 de95 de96 de97 de98 de99 de00 de01 de02 ie87 ie94 ie95 ie96 il79 il86 il92 il97 il01 il02 it77 it78 it79 it80 it81 it82 it83 it84 it86 it87 it89 it91 it93 it95 it98 it00 it02 mx84 mx89 mx92 mx98 mx00 mx02 nl83 nl87 nl90 nl93 nl99 no79 no86 no91 no95 no00 pl86 pl92 pl95 pl99 ro95 ro97 sk92 sk96 es80 es85 es90 es93 es94 es95 es96 es97 es98 es99 es00 se75 se81 se87 se92 se95 se00 se01 se02 ch82 ch92 ch00 ch02 uk68 uk69 uk79 uk71 uk72 uk73 uk74 uk75 uk76 uk77 uk78 uk80 uk81 uk82 uk83 uk84 uk85 uk86 uk87 uk88 uk89 uk90 uk91 uk92 uk93 uk94 uk95 uk96 uk97 uk98 uk99 uk00 uk01 us63 us64 us65 us66 us67 us68 us69 us70 us71 us72 us73 us74 us75 us76 us77 us78 us79 us80 us81 us82 us83 us84 us85 us86 us87 us88 us89 us90 us91 us92 us93 us94 us95 us96 us97 us98 us99 us00 us01 us02"



*global varspp "age educlev pxitsc grossnet ppopwgt cname year cname emp pitotal"
*global varspp "age educlev pxitsc grossnet ppopwgt cname year iso2 emp pitotal parents fpimpu"

*global fundamental "cname year wave iso2 hid pid age educlev grossnet ppopwgt parents hpopwgt hwgt pwgt fhimpu fpimpu own nearn relation nhhmem sex immigr enroll edyrs edmom_c eddad_c ethnic_c yrsresid parleave edyrs nchildren partner"
global fundamental "cname year wave iso2 hid pid age educlev grossnet ppopwgt parents pwgt relation sex enroll edyrs nchildren"
global individual "pitotal pxitsc pxitax pilabour pipension emp lfs fyft hourstot wexptl occa1 occb1 occ1_c temp1 ptime1 hours1 gross1 net1 pi11 pi12 pi31 pi32 pi33 pi42 pi43 pi44 pi411 pi511"
*global household "hitotal hilabour hifactor hicapital hi21 hi22 hi11 hitransfer hipension hi31 hi32 hi33 hipubsoc hiprivate hxitsc hxitax hxptax hxmort hxintm heinherit hxintl hrenti hcexp hc4 hc41 own dhi dhci hhouscost"
global household "hitotal hicapital hitransfer hipension hpopwgt hwgt nhhmem nhhmem17 hi412 hi45 hi46"

lissyuse, lis cc($datasets) pvars($fundamental $individual) hvars($household) select(age>=16)

g net_income = pitotal - pxitsc if(grossnet>=100 & grossnet<=199)
replace net_income = pitotal if(grossnet==200)
replace net_income = pitotal - pxitsc if(grossnet>=300 & grossnet<=400)

g flag_income = ((grossnet>=300 & grossnet<=400) | grossnet==.)

merge m:1 cname year using $myincl/ppp_2017.dta
keep if _merge==3

tab cname

save ${mydata}/gguait/incomedata_clean_LIS_gguaitoli_historical, replace
