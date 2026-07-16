/* Adapted from 04_JIA_1st time_diagnosed_biologics.sas (yun-lin-h/JIA),
   the biologics ATC-code -> drug_name mapping used to identify each
   patient's first biologic. The original loop reads
   temp. jia_opdto_drug_&ym. (a per-month outpatient-drug extract joined
   from Taiwan NHIRD claims to the JIA druglist earlier in the pipeline)
   for %do year=100 %to 109, filters to the four biologic ATC codes, and
   assigns a readable drug_name. Here the per-month libname extract is
   replaced by a single inline sample with the same ATC_CODE / FEE_YM
   columns, so the filter + IF/ELSE IF drug-name assignment macro below
   runs unmodified against mock claims data. */

data jia_opdto_drug_all;
  length ID $10. ATC_CODE $8. FEE_YM $6.;
  input ID $ FEE_YM $ ATC_CODE $;
  datalines;
P001 10103 L04AB01
P001 10108 L04AB01
P002 10201 L04AB04
P003 10305 L04AC07
P003 10402 L04AC07
P004 10501 L04AA24
P005 10601 M01AB01
P006 10702 H02AB07
;
run;

/*jia biologics from opdto*/
%macro jia_opdto_bio;
data jia_opdto_bio;
length drug_name $20.;
set jia_opdto_drug_all;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
run;
%mend;
%jia_opdto_bio;

proc sort data= jia_opdto_bio out= jia_opdto_bio_first nodupkey;
by ID FEE_YM;
run;

proc sort data= jia_opdto_bio_first out= jia_first_bio (keep= ID drug_name FEE_YM) nodupkey;
by ID;
run;

proc print data= jia_opdto_bio;
run;

proc freq data= jia_first_bio;
tables drug_name;
run;
