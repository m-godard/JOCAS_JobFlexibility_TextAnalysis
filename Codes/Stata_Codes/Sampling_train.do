******************************************************************* JOCAS DATA : RANDOM SAMPLING ************************************************************

* Clear memory and set parameters
	clear all
	*set more off
	*set trace on
	
	global input = "C:/Users/arthu/Desktop/JOCAS"		

* Set directory path, where "$input" refers to the path of the main folder 
	cd "$input/Stata"	

* Change directory to the directory holding your dta files
cd "$input/Stata/Data/Input_data"

* We define globals
global raw "$input/Stata/Data/Train_data/Train_data_raw"

************************************************************** OPEN AND MANAGE THE DATABASE ***************************************************************

* Drawing 100 random job offers and setting the seed : day 1

import excel "day1.xlsx", sheet("20200101_offers") firstrow clear

set seed 270924
sample 100, count
gen sampled_before = 1
tempfile sampled1
save `sampled1'
export excel using "$raw/sampled_train_1.xlsx", firstrow(variables) replace

* Drawing another 100 observations from the first file, excluding previous samples

import excel "day1.xlsx", sheet("20200101_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled1', nogen
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 161024
sample 100, count
replace sampled_before = 1
tempfile sampled4
save `sampled4'
export excel using "$raw/sampled_train_4.xlsx", firstrow(variables) replace

* Drawing a third set of 100 observations, excluding previous samples

use `sampled1', clear
append using `sampled4'
tempfile sampled1_4
save `sampled1_4', replace

import excel "day1.xlsx", sheet("20200101_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled1_4', nogen
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 071124
sample 100, count
replace sampled_before = 1
tempfile sampled7
save `sampled7'
export excel using "$raw/sampled_train_7.xlsx", firstrow(variables) replace

* Doing the same for the other days : day 2

import excel "day2.xlsx", sheet("20200102_offers") firstrow clear

set seed 300924
sample 100, count
gen sampled_before = 1
tempfile sampled2
save `sampled2'
export excel using "$raw/sampled_train_2.xlsx", firstrow(variables) replace

* Drawing another 100 observations from the second file, excluding previous samples

import excel "day2.xlsx", sheet("20200102_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled2', nogen
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 171024
sample 100, count
replace sampled_before = 1
tempfile sampled5
save `sampled5'
export excel using "$raw/sampled_train_5.xlsx", firstrow(variables) replace

* Drawing a third set of 100 observations, excluding previous samples

use `sampled2', clear
append using `sampled5'
tempfile sampled2_5
save `sampled2_5', replace

import excel "day2.xlsx", sheet("20200102_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled2_5', nogen force
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 101124
sample 100, count
replace sampled_before = 1
tempfile sampled8
save `sampled8'
export excel using "$raw/sampled_train_8.xlsx", firstrow(variables) replace

* Doing the same for the other days : day 3

import excel "day3.xlsx", sheet("20200103_offers") firstrow clear

set seed 310924
sample 100, count
gen sampled_before = 1
tempfile sampled3
save `sampled3'
export excel using "$raw/sampled_train_3.xlsx", firstrow(variables) replace

* Drawing another 100 observations from the third file, excluding previous samples

import excel "day3.xlsx", sheet("20200103_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled3', nogen
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 181024
sample 100, count
replace sampled_before = 1
tempfile sampled6
save `sampled6'
export excel using "$raw/sampled_train_6.xlsx", firstrow(variables) replace

* Drawing a third set of 100 observations, excluding previous samples

use `sampled3', clear
append using `sampled6'
tempfile sampled3_6
save `sampled3_6', replace

import excel "day3.xlsx", sheet("20200103_offers") firstrow clear
merge 1:1 ID_JOCAS using `sampled3_6', nogen force
replace sampled_before = 0 if missing(sampled_before)
keep if sampled_before == 0

set seed 111124
sample 100, count
replace sampled_before = 1
tempfile sampled9
save `sampled9'
export excel using "$raw/sampled_train_9.xlsx", firstrow(variables) replace
