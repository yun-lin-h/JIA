/*systemic NSAID*/
data drug. NSAID_jia;
set drug. druglist_1110930;
if atc_code in: ("M01A") then output;
run;
data drug. NSAID_jia;
set drug. NSAID_jia;
if dosage_form in: ("¥~¥Î")  then delete;
run;
/*steroid*/
data drug. steroid_jia;
set drug. druglist_1110930;
if atc_code in: ("H02", "M01BA") then output;
run;
/*csDMARD*/
data drug. csDMARD_jia;
set drug. druglist_1110930;
if atc_code in: ("A07EC01", "L01BA01", "L04AX03", "L04AA06", "L04AA13", "L04AD01", "P01BA02", "L04AX01") then output;
run;

data sulfasalazine;
set drug. csDMARD_jia;
if atc_code in: ("A07EC01") then output;
run;

data mtx;
set drug. csDMARD_jia;
if atc_code in: ("L04AX03") then output;
run;

data mmf;
set drug. csDMARD_jia;
if atc_code in: ("L04AA06") then output;
run;

data cyclosporine;
set drug. csDMARD_jia;
if atc_code in: ("L04AD01") then output;
run;
data cyclosporine_po;
set cyclosporine;
if dosage_form in: ("ª`®g¾¯")  then delete;
run; 

data hydroxychloroquine;
set drug. csDMARD_jia;
if atc_code in: ("P01BA02") then output;
run;

data azathioprine;
set drug. csDMARD_jia;
if atc_code in: ("L04AX01") then output;
run;
data azathioprine_po;
set azathioprine;
if dosage_form in: ("ª`®g¾¯", "­á´¹ª`®g¾¯")  then delete;
run;

data drug. csDMARD_jia;
set sulfasalazine mtx mmf cyclosporine_po hydroxychloroquine azathioprine_po;
run;

/*Biologics*/
data drug. biologics_jia;
set drug. druglist_1110930;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24") then output;
run;

/*JIA drug list*/
data drug. druglist_jia;
set drug. NSAID_jia (keep= DRUG_NO ATC_CODE) drug. steroid_jia (keep= DRUG_NO ATC_CODE) drug. csDMARD_jia (keep= DRUG_NO ATC_CODE) drug. biologics_jia (keep= DRUG_NO ATC_CODE);
run;
