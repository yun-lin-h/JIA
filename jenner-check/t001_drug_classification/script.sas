/* Adapted from 00_JIA_drug list.sas (yun-lin-h/JIA)
   Original reads drug. druglist_1110930 from an external NHIRD claims
   libname; here that libname is replaced by a small inline druglist
   sample with the same columns (DRUG_NO, ATC_CODE, DOSAGE_FORM) so the
   ATC-code classification logic below runs unmodified. */

data druglist_1110930;
  length DRUG_NO $9. ATC_CODE $8. DOSAGE_FORM $10.;
  input DRUG_NO $ ATC_CODE $ DOSAGE_FORM $;
  datalines;
A00000001 M01AB01 錠劑
A00000002 M01AB01 外用
A00000003 H02AB07 錠劑
A00000004 M01BA03 錠劑
A00000005 A07EC01 錠劑
A00000006 L01BA01 錠劑
A00000007 L04AX03 注射劑
A00000008 L04AA06 錠劑
A00000009 L04AA13 錠劑
A00000010 L04AD01 注射劑
A00000011 L04AD01 錠劑
A00000012 P01BA02 錠劑
A00000013 L04AX01 注射劑
A00000014 L04AX01 錠劑
A00000015 L04AB01 注射劑
A00000016 L04AB04 注射劑
A00000017 L04AC07 注射劑
A00000018 L04AA24 注射劑
;
run;

/*systemic NSAID*/
data NSAID_jia;
set druglist_1110930;
if atc_code in: ("M01A") then output;
run;
data NSAID_jia;
set NSAID_jia;
if dosage_form in: ("外用")  then delete;
run;
/*steroid*/
data steroid_jia;
set druglist_1110930;
if atc_code in: ("H02", "M01BA") then output;
run;
/*csDMARD*/
data csDMARD_jia;
set druglist_1110930;
if atc_code in: ("A07EC01", "L01BA01", "L04AX03", "L04AA06", "L04AA13", "L04AD01", "P01BA02", "L04AX01") then output;
run;

data sulfasalazine;
set csDMARD_jia;
if atc_code in: ("A07EC01") then output;
run;

data mtx;
set csDMARD_jia;
if atc_code in: ("L04AX03") then output;
run;

data mmf;
set csDMARD_jia;
if atc_code in: ("L04AA06") then output;
run;

data cyclosporine;
set csDMARD_jia;
if atc_code in: ("L04AD01") then output;
run;
data cyclosporine_po;
set cyclosporine;
if dosage_form in: ("注射劑")  then delete;
run;

data hydroxychloroquine;
set csDMARD_jia;
if atc_code in: ("P01BA02") then output;
run;

data azathioprine;
set csDMARD_jia;
if atc_code in: ("L04AX01") then output;
run;
data azathioprine_po;
set azathioprine;
if dosage_form in: ("注射劑", "­凍晶注射劑")  then delete;
run;

data csDMARD_jia;
set sulfasalazine mtx mmf cyclosporine_po hydroxychloroquine azathioprine_po;
run;

/*Biologics*/
data biologics_jia;
set druglist_1110930;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24") then output;
run;

/*JIA drug list*/
data druglist_jia;
set NSAID_jia (keep= DRUG_NO ATC_CODE) steroid_jia (keep= DRUG_NO ATC_CODE) csDMARD_jia (keep= DRUG_NO ATC_CODE) biologics_jia (keep= DRUG_NO ATC_CODE);
run;

proc print data=druglist_jia;
run;

proc freq data=druglist_jia;
tables atc_code;
run;
