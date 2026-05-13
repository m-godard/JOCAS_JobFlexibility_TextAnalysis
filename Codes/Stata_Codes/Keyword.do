******************************************************************* JOCAS DATA : KEYWORD SEARCH *************************************************************

* Clear memory and set parameters
	clear all
	*set more off
	*set trace on
	
	global input = "C:/Users/arthu/Desktop/JOCAS"		

* Set directory path, where "$input" refers to the path of the main folder 
	cd "$input/Stata"	

* Change directory to the directory holding your dta files
cd "$input/Stata/Data/Train_data/Train_data_label"

* We define globals
global inpdata "$input/Stata/Data/Input_data"
global tempdata "$input/Stata/Data/Temp_data"

******************************************************************* KEYWORD SEARCH ALGORITHM ****************************************************************

ssc install strdist, replace

forvalues f = 1/9 {
	
** NEW ALGORITHM

* Loading the data and initializing the flag and string idenfier variables

import excel "sampled_train_`f'_notes.xlsx", firstrow clear
gen original_index = _n
order description_full flex, last
gen new_desc = lower(subinstr(description_full, " ", "", .)), after(description_full)
gen no_flex = 0, after(flex)
replace no_flex = 1 if flex == "no_flex"
gen flag_new = 0, after(no_flex)
gen string_new = "", after(flag_new)
replace new_desc = subinstr(new_desc, "¿", "-", .)

* Setting the keyword search patterns and the exclusion restrictions

local patterns "[0-9][h][0-9][0-9]+à+[0-9] [2-3][x][8] [2-3][*][8] [0-9][h][/][0-9] [h][0-9][0-9][/][0-9] [0-9][/][0-9][0-9][:] [0-9][0-9]+à+[0-9][0-9][:] [0-9][h][-][0-9] [h][0-9][0-9][-][0-9] [0-9][h]+à+[0-9] àpartirde[0-9]+[h] [0-9]+à+midi planningtournant enjourné assurerletransportdel'enfantdelacrècheaudomicile assurerlestrajetsentrelesécolesetledomicilefamilial avantouverture"

local fuzzy "(fermeture[a-z]{0,14}) (midi[\Wa-z]{0,4}soir) (horaire[\Wa-z]{0,4}nuit) (travail[\Wa-z]{0,3}jour) (levé[\Wa-z]{0,7}couché) (fin[\Wa-z]{0,4}journé) (samedi[\Wa-z]{0,4}matin) (uniquement[\Wa-z]{0,4}matin) (encoupure[\Wa-z]{0,2}) (astreint[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}jour) (opération[\Wa-z]{0,4}jour) (accueil[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}équipe) (horaire[\Wa-z]{0,4}bureau) (horaire[\Wa-z]{0,4}variable) (horaire[\Wa-z]{0,4}coupé) (d'après[\Wa-z]{0,3}midi) (service[\Wa-z]{0,4}midi) (prévoir[\Wa-z]{0,4}astreint) (astreinte[\Wa-z]{0,3}présence) (astreinte[\Wa-z]{0,6}àprévoir) (rotation[\Wa-z]{0,8}équipe) (permanence[\Wa-z]{0,4}soin[\Wa-z]{0,4}nuit) (roulement[\Wa-z]{0,4}planning) (rotation[\Wa-z]{0,3}planning) (horaire[\Wa-z]{0,4}décalé)" 	

local keywords "fermeturedespointsdevente midietsoir horairedenuit travaildejour levésetauxcouché findejourné samedimatin uniquementmatin encoupure astreintnuit horairesdejour opérationsdejour accueildenuit horaired'équipe horairedebureau horairesvariable horairescoupé d'après-midi servicedumidi prévoirdesastreint astreinte:présence astreintessontàprévoir rotationavecleséquipe permamencedesoinsdenuit roulementsdeplanning rotationdeplanning horairesdécalés"

local exclusion "vosdisponibilités jobdating rendez-vous inscription"
local idx = 1

foreach keyword of local keywords {
    gen flag_new_`idx' = 0
    gen string_new_`idx' = ""
	local ++idx
}

* Doing the keyword search loop for strict and fuzzy matches

qui {
    forval i = 1/`=_N' {
		
        foreach pattern of local patterns {
            if regexm(new_desc[`i'], "`pattern'") {
                replace flag_new = 1 in `i'
                replace string_new = regexs(0) in `i'
                capture continue, break
            }
        }

        local idx = 1
        foreach fuzz of local fuzzy {
            if regexm(new_desc[`i'], "`fuzz'") {
                replace flag_new_`idx' = 1 in `i'
                replace string_new_`idx' = regexs(0) in `i'
				capture continue, break
            }
	        local ++idx
        }
    }
}

* Filtering if the fuzzy keywords fall within the levenshtein distance threshold

local idx = 1

foreach keyword of local keywords {
    ustrdist string_new_`idx' "`keyword'", generate(lev_dist_new_`idx')
    replace flag_new = 1 if lev_dist_new_`idx' < 5
    replace string_new = string_new_`idx' if lev_dist_new_`idx' < 5
	drop flag_new_`idx' string_new_`idx' lev_dist_new_`idx'
	local ++idx
}

* Applying proximity-based exclusion restriction

gen exclude_flag_new = 0
gen exclude_string_new = ""
gen proximity_distance_new = .

foreach exc of local exclusion {
    forval i = 1/`=_N' {
        if regexm(new_desc[`i'], "`exc'") & !missing(string_new[`i']) {
            local start_string_new = ustrpos(new_desc[`i'], string_new[`i'])
			local string_new_end = `start_string_new' + ustrlen(string_new[`i']) - 1
            local min_distance = .
            local start_exc = 0
            
            * Loop through all occurrences of `exc` in `new_desc`
            while (1) {
                local start_exc = ustrpos(new_desc[`i'], "`exc'", `start_exc' + 1)
                if `start_exc' == 0 {
                    capture continue, break
                }

                * Compute end positions
                local exc_end = `start_exc' + ustrlen("`exc'") - 1

                * Compute proximity distance
                local distance = .
                if `string_new_end' < `start_exc' {
                    local distance = `start_exc' - `string_new_end'
                } 
				else if `exc_end' < `start_string_new' {
                    local distance = `start_string_new' - `exc_end'
                }

                * Update minimum distance
                if missing(`min_distance') | `distance' < `min_distance' {
                    local min_distance = `distance'
                }

                * Display debugging information
                display "Obs `i', Match at start_exc=`start_exc', Distance=`distance'"
            }

            * Update proximity_distance_new with the minimum distance
            replace proximity_distance_new = `min_distance' in `i'
			
			* Display the final proximity_distance_new
            display "Obs `i', Final proximity_distance_new=`min_distance'"

            * Apply the exclusion logic if the minimum distance meets the condition
            if proximity_distance_new[`i'] != . & proximity_distance_new[`i'] <= 30 {
                replace exclude_flag_new = 1 in `i'
                replace exclude_string_new = "`exc'" in `i'
                replace flag_new = 0 in `i'
                replace string_new = "" in `i'
				capture continue, break
            }
        }
    }
}

* Comparing the accuracy of the flagged observations with the correct flag 

gen correct_new = 0, after(string_new)
replace correct_new = 1 if no_flex == flag_new
tab correct_new
tempfile day_`f'_new
save `day_`f'_new'

** OLD ALGORITHM

* Loading the data and initializing the flag and string idenfier variables

import excel "sampled_train_`f'_notes.xlsx", firstrow clear
order description_full flex, last
gen new_desc = lower(subinstr(description_full, " ", "", .)), after(description_full)
gen no_flex = 0, after(flex)
replace no_flex = 1 if flex == "no_flex"
gen flag_old = 0, after(no_flex)
gen string_old = "", after(flag_old)
replace new_desc = subinstr(new_desc, "¿", "-", .)

* Setting the keyword search patterns and the exclusion restrictions

local patterns "[0-9][h][0-9][0-9]+à+[0-9] [2-3][x][8] [2-3][*][8] [0-9][h][/][0-9] [h][0-9][0-9][/][0-9] [0-9][/][0-9][0-9][:] [0-9][0-9]+à+[0-9][0-9][:] [0-9][h][-][0-9] [h][0-9][0-9][-][0-9] [0-9][h]+à+[0-9] àpartirde[0-9]+[h] [0-9]+à+midi planningtournant enjourné assurerletransportdel'enfantdelacrècheaudomicile assurerlestrajetsentrelesécolesetledomicilefamilial avantouverture"

local fuzzy "(fermeture[a-z]{0,14}) (midi[\Wa-z]{0,4}soir) (horaire[\Wa-z]{0,4}nuit) (travail[\Wa-z]{0,3}jour) (levé[\Wa-z]{0,7}couché) (fin[\Wa-z]{0,4}journé) (samedi[\Wa-z]{0,4}matin) (uniquement[\Wa-z]{0,4}matin) (encoupure[\Wa-z]{0,2}) (astreint[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}jour) (opération[\Wa-z]{0,4}jour) (accueil[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}équipe) (horaire[\Wa-z]{0,4}bureau) (horaire[\Wa-z]{0,4}variable) (horaire[\Wa-z]{0,4}coupé) (d'après[\Wa-z]{0,3}midi) (service[\Wa-z]{0,4}midi) (prévoir[\Wa-z]{0,4}astreint) (astreinte[\Wa-z]{0,3}présence) (astreinte[\Wa-z]{0,6}àprévoir) (rotation[\Wa-z]{0,8}équipe) (permanence[\Wa-z]{0,4}soin[\Wa-z]{0,4}nuit) (roulement[\Wa-z]{0,4}planning) (rotation[\Wa-z]{0,3}planning) (horaire[\Wa-z]{0,4}décalé)" 	

local keywords "fermeturedespointsdevente midietsoir horairedenuit travaildejour levésetauxcouché findejourné samedimatin uniquementmatin encoupure astreintnuit horairesdejour opérationsdejour accueildenuit horaired'équipe horairedebureau horairesvariable horairescoupé d'après-midi servicedumidi prévoirdesastreint astreinte:présence astreintessontàprévoir rotationavecleséquipe permamencedesoinsdenuit roulementsdeplanning rotationdeplanning horairesdécalés"

local exclusion "vosdisponibilités jobdating rendez-vous inscription"
local idx = 1

foreach keyword of local keywords {
    gen flag_old_`idx' = 0
    gen string_old_`idx' = ""
	local ++idx
}

* Doing the keyword search loop for strict and fuzzy matches

qui {
    forval i = 1/`=_N' {
        foreach pattern of local patterns {
            if regexm(new_desc[`i'], "`pattern'") {
                replace flag_old = 1 in `i'
                replace string_old = regexs(0) in `i'
                capture continue, break
            }
        }

        local idx = 1
        foreach fuzz of local fuzzy {
            if regexm(new_desc[`i'], "`fuzz'") {
                replace flag_old_`idx' = 1 in `i'
                replace string_old_`idx' = regexs(0) in `i'
			    capture continue, break
            }
	        local ++idx
        }
    }
}

* Filtering if the fuzzy keywords fall within the levenshtein distance threshold

local idx = 1

foreach keyword of local keywords {
    ustrdist string_old_`idx' "`keyword'", generate(lev_dist_old_`idx')
    replace flag_old = 1 if lev_dist_old_`idx' < 5
    replace string_old = string_old_`idx' if lev_dist_old_`idx' < 5
	drop flag_old_`idx' string_old_`idx' lev_dist_old_`idx'
	local ++idx
}

* Applying proximity-based exclusion restriction

gen exclude_flag_old = 0
gen exclude_string_old = ""
gen proximity_distance_old = .

foreach exc of local exclusion {
    forval i = 1/`=_N' {
        if regexm(new_desc[`i'], "`exc'") & !missing(string_old[`i']) {
            local start_string_old = ustrpos(new_desc[`i'], string_old[`i'])
			local string_old_end = `start_string_old' + ustrlen(string_old[`i']) - 1
            local min_distance = .
            local start_exc = 0
            
            * Loop through all occurrences of `exc` in `new_desc`
            while (1) {
                local start_exc = ustrpos(new_desc[`i'], "`exc'", `start_exc' + 1)
                if `start_exc' == 0 {
                    capture continue, break
                }

                * Compute end positions
                local exc_end = `start_exc' + ustrlen("`exc'") - 1

                * Compute proximity distance
                local distance = .
                if `string_old_end' < `start_exc' {
                    local distance = `start_exc' - `string_old_end'
                } 
				else if `exc_end' < `start_string_old' {
                    local distance = `start_string_old' - `exc_end'
                }

                * Update minimum distance
                if missing(`min_distance') | `distance' < `min_distance' {
                    local min_distance = `distance'
                }

                * Display debugging information
                display "Obs `i', Match at start_exc=`start_exc', Distance=`distance'"
            }

            * Update proximity_distance_old with the minimum distance
            replace proximity_distance_old = `min_distance' in `i'
			
			* Display the final proximity_distance_old
            display "Obs `i', Final proximity_distance_old=`min_distance'"

            * Apply the exclusion logic if the minimum distance meets the condition
            if proximity_distance_old[`i'] != . & proximity_distance_old[`i'] <= 30 {
                replace exclude_flag_old = 1 in `i'
                replace exclude_string_old = "`exc'" in `i'
                replace flag_old = 0 in `i'
                replace string_old = "" in `i'
				capture continue, break
            }
        }
    }
}

* Comparing the accuracy of the flagged observations with the correct flag 

gen correct_old = 0, after(string_old)
replace correct_old = 1 if no_flex == flag_old
tab correct_old

* Merging the two datasets to find the differences 

merge 1:1 ID_JOCAS using `day_`f'_new'
order flag_new, after(flag_old)
order string_new, after(string_old)
order correct_new, after(correct_old)
gen compare = 0, after(correct_new)
replace compare = 1 if correct_old != correct_new
sort original_index
drop original_index
export excel using "$tempdata/Train/sample_train_`f'_stata.xlsx", firstrow(variables) replace
}

******************************************************************* FREQUENCY KEYWORD DATASET ***************************************************************

* Setting the keyword search patterns and their respective counters

local patterns "[0-9][h][0-9][0-9]+à+[0-9] [2-3][x][8] [2-3][*][8] [0-9][h][/][0-9] [h][0-9][0-9][/][0-9] [0-9][/][0-9][0-9][:] [0-9][0-9]+à+[0-9][0-9][:] [0-9][h][-][0-9] [h][0-9][0-9][-][0-9] [0-9][h]+à+[0-9] àpartirde[0-9]+[h] [0-9]+à+midi planningtournant enjourné assurerletransportdel'enfantdelacrècheaudomicile assurerlestrajetsentrelesécolesetledomicilefamilial avantouverture"

local fuzzy "(fermeture[a-z]{0,14}) (midi[\Wa-z]{0,4}soir) (horaire[\Wa-z]{0,4}nuit) (travail[\Wa-z]{0,3}jour) (levé[\Wa-z]{0,7}couché) (fin[\Wa-z]{0,4}journé) (samedi[\Wa-z]{0,4}matin) (uniquement[\Wa-z]{0,4}matin) (encoupure[\Wa-z]{0,2}) (astreint[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}jour) (opération[\Wa-z]{0,4}jour) (accueil[\Wa-z]{0,4}nuit) (horaire[\Wa-z]{0,4}équipe) (horaire[\Wa-z]{0,4}bureau) (horaire[\Wa-z]{0,4}variable) (horaire[\Wa-z]{0,4}coupé) (d'après[\Wa-z]{0,3}midi) (service[\Wa-z]{0,4}midi) (prévoir[\Wa-z]{0,4}astreint) (astreinte[\Wa-z]{0,3}présence) (astreinte[\Wa-z]{0,6}àprévoir) (rotation[\Wa-z]{0,8}équipe) (permanence[\Wa-z]{0,4}soin[\Wa-z]{0,4}nuit) (roulement[\Wa-z]{0,4}planning) (rotation[\Wa-z]{0,3}planning) (horaire[\Wa-z]{0,4}décalé)" 	

local keywords "fermeturedespointsdevente midietsoir horairedenuit travaildejour levésetauxcouché findejourné samedimatin uniquementmatin encoupure astreintnuit horairesdejour opérationsdejour accueildenuit horaired'équipe horairedebureau horairesvariable horairescoupé d'après-midi servicedumidi prévoirdesastreint astreinte:présence astreintessontàprévoir rotationavecleséquipe permamencedesoinsdenuit roulementsdeplanning rotationdeplanning horairesdécalés"

local exclusion "vosdisponibilités jobdating rendez-vous inscription"

local counters count_h_à count_2x8 count_2star8 count_h_slash count_h_2digit_slash count_slash_2digit_colon count_h_2digit_à count_h_dash count_h_2digit_dash count_h_à_no_digits count_àpartirde count_àmidi count_planningtournant count_enjourné count_assurerletransport count_assurerlestrajets count_avantouverture

local fuzzy_counters count_fermeture count_midisoir count_horairedenuit count_travaildejour count_levécouché count_finjournée count_samedimatin count_uniquementmatin count_encoupure count_astreintnuit count_horairejour count_opérationsjour count_accueildenuit count_horaireéquipe count_horairebureau count_horairesvariable count_horairescoupé count_daprèsmidi count_servicemidi count_prévoirastreint count_astreintprésence count_astreintprévoir count_rotationéquipe count_soinsdenuit count_roulementplanning count_rotationplanning count_horairedécalé

forvalues f = 1/3 {

* Loading the data and initializing the flag and string idenfier variables

import excel "$inpdata/day`f'.xlsx", firstrow clear
order description_full, last
gen new_desc = lower(subinstr(description_full, " ", "", .)), after(description_full)
replace new_desc = subinstr(new_desc, "É", "é", .)
gen flag_new = 0, after(new_desc)
gen string_new = "", after(flag_new)
replace new_desc = subinstr(new_desc, "¿", "-", .)
replace new_desc = subinstr(subinstr(subinstr(new_desc, char(10), "", .), char(13), "", .), " ", "", .)

local idx = 1

foreach keyword of local keywords {
    gen flag_new_`idx' = 0
    gen string_new_`idx' = ""
	local ++idx
}

* Initializing the counter and fuzzy counter variables
  
foreach counter of local counters {
   gen `counter' = 0
}

foreach fuzzy_counter of local fuzzy_counters {
   gen `fuzzy_counter' = 0
}

* Doing the keyword search loop for strict and fuzzy matches

qui {
    forval i = 1/`=_N' {
        foreach pattern of local patterns {
            if regexm(new_desc[`i'], "`pattern'") {
                replace flag_new = 1 in `i'
                replace string_new = regexs(0) in `i'
                capture continue, break
            }
        }

        local idx = 1
        foreach fuzz of local fuzzy {
            if regexm(new_desc[`i'], "`fuzz'") {
                replace flag_new_`idx' = 1 in `i'
                replace string_new_`idx' = regexs(0) in `i'
			    capture continue, break
            }
	        local ++idx
        }
    }
}

local idx = 1

* Filtering if the fuzzy keywords fall within the levenshtein distance threshold

foreach keyword of local keywords {
    ustrdist string_new_`idx' "`keyword'", generate(lev_dist_new_`idx')
	gen flag_lev_dist_`idx' = lev_dist_new_`idx' < 5
    replace flag_new = 1 if flag_lev_dist_`idx' == 1
    replace string_new = string_new_`idx' if flag_lev_dist_`idx' == 1 
	local ++idx
}

* Applying proximity-based exclusion restriction

gen exclude_flag_new = 0
gen exclude_string_new = ""
gen proximity_distance_new = .

foreach exc of local exclusion {
    forval i = 1/`=_N' {
        if regexm(new_desc[`i'], "`exc'") & !missing(string_new[`i']) {
            local start_string_new = ustrpos(new_desc[`i'], string_new[`i'])
			local string_new_end = `start_string_new' + ustrlen(string_new[`i']) - 1
            local min_distance = .
            local start_exc = 0
            
            * Loop through all occurrences of `exc` in `new_desc`
            while (1) {
                local start_exc = ustrpos(new_desc[`i'], "`exc'", `start_exc' + 1)
                if `start_exc' == 0 {
                    capture continue, break
                }

                * Compute end positions
                local exc_end = `start_exc' + ustrlen("`exc'") - 1

                * Compute proximity distance
                local distance = .
                if `string_new_end' < `start_exc' {
                    local distance = `start_exc' - `string_new_end'
                } 
				else if `exc_end' < `start_string_new' {
                    local distance = `start_string_new' - `exc_end'
                }

                * Update minimum distance
                if missing(`min_distance') | `distance' < `min_distance' {
                    local min_distance = `distance'
                }

                * Display debugging information
                display "Obs `i', Match at start_exc=`start_exc', Distance=`distance'"
            }

            * Update proximity_distance_new with the minimum distance
            replace proximity_distance_new = `min_distance' in `i'
			
			* Display the final proximity_distance_new
            display "Obs `i', Final proximity_distance_new=`min_distance'"

            * Apply the exclusion logic if the minimum distance meets the condition
            if proximity_distance_new[`i'] != . & proximity_distance_new[`i'] <= 30 {
                replace exclude_flag_new = 1 in `i'
                replace exclude_string_new = "`exc'" in `i'
                replace flag_new = 0 in `i'
                replace string_new = "" in `i'
				capture continue, break
            }
        }
    }
}

* Reassess counters after exclusions

local idx = 1
foreach pattern of local patterns {
    local counter : word `idx' of `counters'
    quietly count if regexm(string_new, "`pattern'")
    replace `counter' = r(N)
    local ++idx
}

local idx = 1
foreach fuzz of local fuzzy {
    local fuzzy_counter : word `idx' of `fuzzy_counters'
    quietly count if flag_new_`idx' == 1 & flag_new == 1
    replace `fuzzy_counter' = r(N)
	drop flag_new_`idx' string_new_`idx' lev_dist_new_`idx' flag_lev_dist_`idx'
    local ++idx
}

foreach counter of local counters {
    display "Count for `counter': "  `counter'
}

foreach fuzzy_counter of local fuzzy_counters {
    display "Count for `fuzzy_counter': "  `fuzzy_counter'
}

drop count_*

export excel using "$tempdata/Train/day_`f'_keyword_stata.xlsx", firstrow(variables) replace
save "$tempdata/Train/day_`f'_keyword_stata.dta", replace
}