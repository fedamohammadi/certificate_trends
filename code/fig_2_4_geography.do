*===============================================================
* FIGURE 8B: Under-1-year cert-to-associate ratio by locale,
*            all institutions  (= paper Figure A3)
* Paste this at the bottom of fig_2_4_geography.do.
* It can also run on its own, since geo_base.dta is already saved.
*===============================================================

cd "C:\Users\mohammadif\Documents\certificate_trends"
capture mkdir "output/editable_figs"

import delimited "data/raw/ipeds/hd2022_data_stata.csv", ///
    clear stringcols(_all) case(lower) varnames(1)

keep unitid locale
destring unitid locale, replace force
tempfile locale_map
save `locale_map'

use "data/clean/geo_base.dta", clear
merge m:1 unitid using `locale_map', keep(master match) nogen

gen certs_u1 = ctotalt * inlist(awlevel, 1, 20, 21)

gen locale_bkt = .
replace locale_bkt = 1 if inrange(locale, 11, 13)
replace locale_bkt = 2 if inrange(locale, 21, 23)
replace locale_bkt = 3 if inrange(locale, 31, 33)
replace locale_bkt = 4 if inrange(locale, 41, 43)
drop if missing(locale_bkt)

collapse (sum) certs_u1 assocs, by(year locale_bkt)
gen ratio = certs_u1 / assocs

keep year locale_bkt ratio
reshape wide ratio, i(year) j(locale_bkt)
rename ratio1 city
rename ratio2 suburb
rename ratio3 town
rename ratio4 rural

* Check against the paper's A3 labels (0.71, 0.68, 0.66, 0.71)
list year city suburb town rural if year == 2024, noobs

gen lbl_city   = string(city,   "%3.2f") if year == 2024
gen lbl_suburb = string(suburb, "%3.2f") if year == 2024
gen lbl_town   = string(town,   "%3.2f") if year == 2024
gen lbl_rural  = string(rural,  "%3.2f") if year == 2024

twoway (line city   year, lwidth(medthick) lcolor("31 119 180")) ///
       (line suburb year, lwidth(medthick) lcolor("214 39 40")) ///
       (line town   year, lwidth(medthick) lcolor("44 160 44")) ///
       (line rural  year, lwidth(medthick) lcolor("255 127 14")) ///
       (scatter city   year, msymbol(none) mlabel(lbl_city)   mlabposition(1) mlabsize(vsmall) mlabcolor("31 119 180")) ///
       (scatter suburb year, msymbol(none) mlabel(lbl_suburb) mlabposition(3) mlabsize(vsmall) mlabcolor("214 39 40")) ///
       (scatter town   year, msymbol(none) mlabel(lbl_town)   mlabposition(4) mlabsize(vsmall) mlabcolor("44 160 44")) ///
       (scatter rural  year, msymbol(none) mlabel(lbl_rural)  mlabposition(2) mlabsize(vsmall) mlabcolor("255 127 14")), ///
       ytitle("Under-1-year certificates / associate degrees", size(small)) ///
       xtitle("Year", size(small)) ///
       xlabel(2000(4)2024, labsize(small)) ///
       xscale(range(2000 2027)) ///
       ylabel(, angle(horizontal) labsize(small)) ///
       legend(order(1 "City" 2 "Suburb" 3 "Town" 4 "Rural") ///
              rows(1) position(6) size(small) region(lstyle(none))) ///
       graphregion(color(white)) plotregion(color(white)) ///
       xsize(7) ysize(4.2)

graph export "output/figures/fig_8B_ratio_by_locale_all_u1.png", ///
    replace width(2100)
graph export "output/editable_figs/Figure_A3_NEW_ratio_by_locale_u1.emf", replace
graph export "output/editable_figs/Figure_A3_NEW_ratio_by_locale_u1.pdf", replace




