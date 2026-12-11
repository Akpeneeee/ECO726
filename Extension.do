***Extension of "Expected Returns to Crime and Crime Location"
***By Nils Braakman, Arnaud Chevalier and Tanya Wilson
***Comparing outcomes for neighbourhoods that have a high social grade ranking
***For ECO 726

capture cd "C:\Users\yanks\OneDrive\Desktop\Akpene\MA Work\Policy and Program Evaluation\Replication Project"
capture cd "your directory here"

cls
clear all

*installing relevant packages:
require ftools,   install
require reghdfe,  install
require ppmlhdfe, install

use LSOAfinal, clear

describe
summarize

*Generating an indicator for these neighbourhoods:
replace ABshare = ABshare/100 //AB represents higher level managerial and professionals under the Social Grade classification

*calculating the 90th percentiles:
egen ABdecileEW = pctile(ABshare), p(90) //90th percentile in the UK and Wales
bys pfaid: egen ABdecilePFA = pctile(ABshare), p(90) //90th percentile in the Police Force Authority
bys laid: egen ABdecileLA = pctile(ABshare), p(90) //90th percentile in the Local Authority

*calculating the interquartile range:
egen ABiqrEW = iqr(ABshare)
egen ABuqEW = pctile(ABshare), p(75)
bys pfaid: egen ABiqrPFA = iqr(ABshare)
 bys pfaid: egen ABuqPFA = pctile(ABshare), p(75)
 bys laid: egen ABiqrLA = iqr(ABshare)
 bys laid: egen ABuqLA = pctile(ABshare), p(75)

*indicators for outliers using the outlier rule:
gen ABtreat1= (ABshare>=ABdecileLA)
gen ABtreat2 = (ABshare>=(ABuqLA+(1.5*ABiqrLA)))
 
* Interaction terms 
 foreach v in AB {			
	foreach p in hypgoldprice hypoilprice hypuncert hypunemp{

		capture drop `v'`p'*
		gen `v'`p'EW=(`v'share>=`v'decileEW)*`p'	
		gen `v'`p'PFA=(`v'share>=`v'decilePFA)*`p'
		gen `v'`p'LA=(`v'share>=`v'decileLA)*`p'
		gen `v'`p'OUTEW=(`v'share>=(`v'uqEW+(1.5*`v'iqrEW)))*`p'
		gen `v'`p'OUTPFA=(`v'share>=(`v'uqPFA+(1.5*`v'iqrPFA)))*`p'	
		gen `v'`p'OUTLA=(`v'share>=(`v'uqLA+(1.5*`v'iqrLA)))*`p'
	}
 }

*Generating interaction terms for DiD 
generate interaction = ABhypgoldpriceOUTLA 
generate ABarea = interaction > 0

*Table 2, Panel A, Column 1(local authority fixed trends, lsoa quadratic time trend)
reghdfe hypburg hypgoldprice ABarea interaction i.month, absorb(i.laid lsoaid#c.time lsoaid#c.time2) cluster(lsoaid)
eststo extension1

*Table 2, Panel A, Column 2(lsoa fixed trends, lsoa quadratic time trend)
reghdfe hypburg hypgoldprice ABarea interaction i.month, absorb(i.lsoaid lsoaid#c.time lsoaid#c.time2) cluster(lsoaid)
eststo extension2

*Table 2, Panel A, Column 3(local authority fixed trends, local authority by month and year fixed effects)
reghdfe hypburg hypgoldprice ABarea interaction, absorb(i.laid laid##i.time) cluster(lsoaid)
eststo extension3

*Table 2, Panel A, Column 4(poisson regression, local authority fixed effects, lsoa quadratic time trend)
ppmlhdfe burglary hypgoldprice ABarea interaction i.month, absorb(i.laid lsoaid#c.time lsoaid#c.time2) cluster(lsoaid) sep(fe)
eststo extension4

*Table 2, Panel A, Column 5(local authority fixed effects, lsoa quadratic time trends, regressor is binary variable indicating burglary)
generate anyburg = burglary > 0
reghdfe anyburg hypgoldprice ABarea interaction i.month, absorb(i.laid lsoaid#c.time lsoaid#c.time2) cluster(lsoaid)
eststo extension5


*Designing table
esttab extension1 extension2 extension3 extension4 extension5, ///
b(%9.3fc) se(%9.3fc) noconstant nodepvars indicate("Month Effects = *month") nostar ///
coeflabels(hypgoldprice "Gold Price" interaction "Treated neighbourhood*Gold price" ABarea "Treated neighbourhood") ///
varwidth(33) nomtitles

*Latex table
esttab extension1 extension2 extension3 extension4 extension5 using Table3.tex, replace booktabs ///
b(%9.3f) se(%9.3f) nodepvars nostar stats(N, fmt(%9.0fc) labels("\$N\$")) ///
obslast noconstant alignment(D{.}{.}{-1}) varwidth(33) ///
coeflabels(hypgoldprice "Gold Price" interaction "Treated neighbourhood*Gold price" ABarea "Treated neighbourhood")  ///
indicate("Month Effects = *month") nomtitles
 