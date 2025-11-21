/***Prevalent cohort***/
/*OPD*/
/*JIA prevalent cohort, opdte*/
proc sql;
create table temp1. jia_pre_opdte as
select a. *, b. index_date
from jia. jia_opdte_all as a
inner join jia. jia_nsaid_duration_id as b
on a. ID= b. ID;
quit;

/*find JIA druglist from opdto*/
%macro jia_opdto_drug;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_opdto_drug_&ym. as
select a. *, b. ATC_CODE
from opdto. H_nhi_opdto&ym._10 as a
inner join drug. druglist_jia as b
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%end;
%mend;
%jia_opdto_drug;

%macro jia_opdto_drug;
%do ym=10901 %to 10912;
proc sql;
create table temp. jia_opdto_drug_&ym. as
select a. *, b. ATC_CODE
from opdto109. H_nhi_opdto&ym._10 as a
inner join drug. druglist_jia as b
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%mend;
%jia_opdto_drug;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdto_drug_&ym.;
set temp. jia_opdto_drug_&ym. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
length FEE_YM $6. SEQ_NO $8.;
FEE_YM= left(put(FEE_YM_1, best32.));
SEQ_NO= left(put(SEQ_NO_1, best32.));
run;
%end;
%end;
%mend var_type;
%var_type;
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdto_drug_&ym.;
set temp. jia_opdto_drug_&ym.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%end;
%mend var_type;
%var_type;

/*opdte, opdto*/
%macro jia_opdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_pre_opdteto_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. FUNC_DATE, b. TREAT_END_DATE, b. BIRTH_YM, b. CITY, b. ICD9CM_1, b. ICD9CM_2, b. ICD9CM_3
from temp. jia_opdto_drug_&ym. as a
inner join temp1. jia_pre_opdte as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdteto;

/*define func_date*/
%macro jia_pre_opdteto_func;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_pre_opdteto_&ym.;
set temp. jia_pre_opdteto_&ym.;
if CASE_TYPE in ("08", "E3") and TREAT_END_DATE^=. then func_date_n=mdy(substr(treat_end_date, 5, 2), substr(treat_end_date, 7, 2), substr(treat_end_date, 1, 4));
else func_date_n=mdy(substr(func_date, 5, 2), substr(func_date, 7, 2), substr(func_date, 1, 4));
format func_date_n yymmdd10.;
run;
%end;
%end;
%mend;
%jia_pre_opdteto_func;

/*DRUG_DAY*/
%macro jia_opdteto_drugday;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_pre_opdteto_&ym.;
set temp. jia_pre_opdteto_&ym.;
if DRUG_DAY=0 then end_sas= func_date_n + DRUG_DAY;
else if DRUG_DAY^=0 then end_sas= func_date_n + DRUG_DAY - 1;
format end_sas yymmdd10.;
run;
%end;
%end;
%mend;
%jia_opdteto_drugday;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_pre_opdteto_&year.;
set temp. jia_pre_opdteto_&year.01 - temp. jia_pre_opdteto_&year.12;
drop DRUG_USE DRUG_PATH CURE_PATH;
run;
%end;
%mend;
%jia_opdteto_year;

/*opdteto*/
data temp. jia_pre_opdteto_drug;
set jia_pre_opdteto_109 jia_pre_opdteto_108 jia_pre_opdteto_107 jia_pre_opdteto_106 jia_pre_opdteto_105 jia_pre_opdteto_104 jia_pre_opdteto_103 jia_pre_opdteto_102 jia_pre_opdteto_101 jia_pre_opdteto_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE ID index_date ID_S FUNC_DATE DRUG_DAY end_sas BIRTH_YM func_date_n;
run;

/*opdte, druge*/
%macro jia_opdte_druge;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp3. jia_opdtege_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from temp1. jia_pre_opdte as a
inner join druge. H_nhi_druge&ym. as b
on a. ID= b. ID and a. FUNC_DATE= b. FUNC_DATE and a. HOSP_ID= b. R_HOSP_ID and a. PRSN_ID= b. PRSN_ID;
quit;
%end;
%end;
%mend;
%jia_opdte_druge;

%macro jia_opdte_druge;
%do ym=10901 %to 10912;
proc sql;
create table temp3. jia_opdtege_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from temp1. jia_pre_opdte as a
inner join druge109. H_nhi_druge&ym. as b
on a. ID= b. ID and a. FUNC_DATE= b. FUNC_DATE and a. HOSP_ID= b. R_HOSP_ID and a. PRSN_ID= b. PRSN_ID;
quit;
%end;
%mend;
%jia_opdte_druge;

/*adjust date*/
%macro jia_opdte_druge;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_opdtege_&ym.;
set temp3. jia_opdtege_&ym.;
FUNC_DATE_N=mdy(substr(FUNC_DATE, 5, 2),substr(FUNC_DATE, 7, 2),substr(FUNC_DATE, 1, 4));
DRUG_DATE_n=mdy(substr(drug_date, 5, 2),substr(drug_date, 7, 2),substr(drug_date, 1, 4));
FORMAT func_date_n drug_date_n yymmdd10.;
run;
%end;
%end;
%mend;
%jia_opdte_druge;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_opdtege_&ym.;
set temp3. jia_opdtege_&ym. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
length FEE_YM $6. SEQ_NO $8.;
FEE_YM= left(put(FEE_YM_1, best32.));
SEQ_NO= left(put(SEQ_NO_1, best32.));
run;
%end;
%end;
%mend var_type;
%var_type;
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_opdtege_&ym.;
set temp3. jia_opdtege_&ym.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%end;
%mend var_type;
%var_type;

/*find JIA drug from drugo*/
%macro jia_drugo_drug;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp3. jia_drugo_drug_&ym. as
select a. *, b. ATC_CODE
from drugo. H_nhi_drugo&ym. as a
inner join drug. druglist_jia as b
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%end;
%mend;
%jia_drugo_drug;

%macro jia_drugo_drug;
%do ym= 10901 %to 10912;
proc sql;
create table temp3. jia_drugo_drug_&ym. as
select a. *, b. ATC_CODE
from drugo109. H_nhi_drugo&ym. as a
inner join drug. druglist_jia as b
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%mend;
%jia_drugo_drug;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_drugo_drug_&ym.;
set temp3. jia_drugo_drug_&ym. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
length FEE_YM $6. SEQ_NO $8.;
FEE_YM= left(put(FEE_YM_1, best32.));
SEQ_NO= left(put(SEQ_NO_1, best32.));
run;
%end;
%end;
%mend var_type;
%var_type;
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_drugo_drug_&ym.;
set temp3. jia_drugo_drug_&ym.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%end;
%mend var_type;
%var_type;

/*druge, drugo*/
%macro jia_drugego;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp3. jia_pre_drugego_&ym. as
select a. ID, a. BIRTH_YM, a. DRUG_DAY, a. R_HOSP_ID, a. index_date, a. TREAT_END_DATE, a. CASE_TYPE_opdte,
									  a. FUNC_DATE_n, a. DRUG_DATE_n,
									  b.*
from temp3. jia_opdtege_&ym. as a
inner join temp3. jia_drugo_drug_&ym. as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_drugego;

/*year*/
%macro jia_drugego;
%do year= 100 %to 109;
data jia_pre_drugego_&year.;
set temp3. jia_pre_drugego_&year.01 - temp3. jia_pre_drugego_&year.12;
drug_use_n=drug_use*1;
drop drug_use CASE_TYPE DRUG_PATH SEQ_NO;
run;
%end;
%mend;
%jia_drugego;

/*year*/
data temp3. jia_pre_drugego_drug;
set jia_pre_drugego_109 jia_pre_drugego_108 jia_pre_drugego_107 jia_pre_drugego_106 jia_pre_drugego_105 jia_pre_drugego_104 jia_pre_drugego_103 jia_pre_drugego_102 jia_pre_drugego_101 jia_pre_drugego_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE DRUG_NO ATC_CODE ID index_date DRUG_DAY BIRTH_YM func_date_n R_HOSP_ID drug_date_n CASE_TYPE_opdte DRUG_FRE drug_use_n;
run; 

/*opdteto, drugego*/
data temp3. jia_pre_opd_drug;
set temp3. jia_pre_drugego_drug (keep= ID BIRTH_YM DRUG_DAY index_date func_date_n drug_date_n DRUG_NO DRUG_FRE ATC_code drug_use_n) 
temp. jia_pre_opdteto_drug (keep= DRUG_NO DRUG_DAY ATC_code ID index_date BIRTH_YM func_date_n end_sas);
run;

/*drugego*/
data temp3. jia_pre_opd_drug;
set temp3. jia_pre_opd_drug;
if end_sas^=. then drug_end=end_sas;
else if end_sas=. and DRUG_DAY=0 then drug_end= DRUG_DATE_N + DRUG_DAY;
else if DRUG_DAY=0 then drug_end= DRUG_DATE_N + DRUG_DAY;
else if end_sas=. then drug_end= DRUG_DATE_N + DRUG_DAY -1;
format drug_end yymmdd10.;
run;

data temp3. jia_pre_opd_drug;
set temp3. jia_pre_opd_drug;
if DRUG_DATE_n^=. then drug_start= DRUG_DATE_n;
else if DRUG_DATE_n=. then drug_start= FUNC_DATE_N;
format drug_start yymmdd10.;
run;

/*delete same data*/
proc sort data= temp3. jia_pre_opd_drug out= temp3. jia_pre_opd_drug nodupkey;
by ID BIRTH_YM index_date drug_start DRUG_NO drug_end;
run;

/*IPD*/
/*JIA prevalent cohort, ipdte*/
proc sql;
create table temp1. jia_pre_ipdte as
select a. *, b. index_date
from jia. jia_ipdte_all as a
inner join jia. jia_nsaid_duration_id as b
on a. ID= b. ID;
quit;

/*find JIA drug from ipdto*/
%macro jia_ipdto_drug;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_ipdto_drug_&ym. as
select a. *, b. ATC_CODE
from ipdto. H_nhi_ipdto&ym. as a
inner join drug. druglist_jia as b
on a. ORDER_CODE= b. DRUG_NO;
quit;
%end;
%end;
%mend;
%jia_ipdto_drug;

%macro jia_ipdto_drug;
%do ym= 10901 %to 10912;
proc sql;
create table temp. jia_ipdto_drug_&ym. as
select a. *, b. ATC_CODE
from ipdto109. H_nhi_ipdto&ym as a
inner join drug. druglist_jia as b
on a. ORDER_CODE= b. DRUG_NO;
quit;
%end;
%mend;
%jia_ipdto_drug;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_ipdto_drug_&ym.;
set temp. jia_ipdto_drug_&ym.  (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
length FEE_YM $6. SEQ_NO $8.;
FEE_YM= left(put(FEE_YM_1, best32.));
SEQ_NO= left(put(SEQ_NO_1, best32.));
run;
%end;
%end;
%mend var_type;
%var_type;
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_ipdto_drug_&ym.;
set temp. jia_ipdto_drug_&ym.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%end;
%mend var_type;
%var_type;

/*ipdte, ipdto*/
%macro jia_ipdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_pre_ipdteto_drug_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. R_IN_SAS_DATE, b. BIRTH_YM
from temp. jia_ipdto_drug_&ym. as a
inner join temp1. jia_pre_ipdte as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_ipdteto;

/*drug day*/
%macro jia_ipdteto_days;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_pre_ipdteto_drug_&ym.;
set temp. jia_pre_ipdteto_drug_&ym.;
if drug_use in(0 1) then drug_day=order_q;
else if 0<drug_use<1 then drug_day=int(order_q/drug_use);

if substr(drug_fre,1,2) in ('QD' 'QN') or substr(drug_fre,1,3) in ('Q1D') or substr(drug_fre,1,4) in ('Q01D') then drug_day=(order_q/drug_use);
else if substr(drug_fre,1,3) in ('QAM' 'QPM') then drug_day=(order_q/drug_use);
else if substr(drug_fre,1,2) in ('QW') or substr(drug_fre,1,3) in ('Q1W' 'Q7D') or substr(drug_fre,1,4) in ('Q07D') then drug_day=(order_q/drug_use)*7;
else if substr(drug_fre,1,3) in ('Q2W') or substr(drug_fre,1,4) in ('Q02W') then drug_day=(order_q/drug_use)*14;
else if substr(drug_fre,1,3) in ('Q3W') or substr(drug_fre,1,4) in ('Q03W') then drug_day=(order_q/drug_use)*21;

else if substr(drug_fre,1,3) in ('QOD' 'Q2D') or substr(drug_fre,1,4) in ('Q02D') then drug_day=(order_q/drug_use)*2;
else if substr(drug_fre,1,3) in ('Q3D') or substr(drug_fre,1,4) in ('Q03D') then drug_day=(order_q/drug_use)*3;
else if substr(drug_fre,1,3) in ('Q4D') or substr(drug_fre,1,4) in ('Q04D') then drug_day=(order_q/drug_use)*4;
else if substr(drug_fre,1,3) in ('Q5D') or substr(drug_fre,1,4) in ('Q05D') then drug_day=(order_q/drug_use)*5;
else if substr(drug_fre,1,3) in ('Q6D') or substr(drug_fre,1,4) in ('Q06D') then drug_day=(order_q/drug_use)*6;

else if substr(drug_fre,1,4) in ('Q02H') or substr(drug_fre,1,3) in ('Q2H') then drug_day=order_q/(drug_use*12);
else if substr(drug_fre,1,4) in ('Q04H') or substr(drug_fre,1,3) in ('Q4H') then drug_day=order_q/(drug_use*8);
else if substr(drug_fre,1,4) in ('Q06H') or substr(drug_fre,1,3) in ('Q6H') then drug_day=order_q/(drug_use*4);
else if substr(drug_fre,1,4) in ('Q08H') or substr(drug_fre,1,3) in ('Q8H') then drug_day=order_q/(drug_use*3);
else if substr(drug_fre,1,4) in ('Q12H') then drug_day=order_q/(drug_use*2);

else if drug_fre in ('QID') then drug_day=order_q/(drug_use*4);
else if drug_fre in ('BIW') then drug_day=int(order_q/(drug_use*2))*7;
else if drug_fre in ('TIW') then drug_day=int(order_q/(drug_use*3))*7;
else if substr(drug_fre,1,3) in ('TID') then drug_day=order_q/(drug_use*3);
else if substr(drug_fre,1,3) in ('BID') then drug_day=order_q/(drug_use*2);
else if substr(drug_fre,1,2) in ('HS') then drug_day=(order_q/drug_use);

else if substr(drug_fre,1,4) in ('STAT') then drug_day=1;

if drug_use=0.1 or drug_day>90 then drug_day=(order_q);

run;
%end;
%end;
%mend;
%jia_ipdteto_days;

/*delete drug day missing*/
%macro jia_ipdteto_days;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_pre_ipdteto_drug_&ym.;
set jia_pre_ipdteto_drug_&ym.;
if drug_day=. then delete;
run;
%end;
%end;
%mend;
%jia_ipdteto_days;

/*drug day*/
%macro jia_ipdteto_days;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_pre_ipdteto_drug_&ym.;
set jia_pre_ipdteto_drug_&ym.;
drug_day_int= int(drug_day);
if drug_day_int=0 then drug_end= R_IN_SAS_DATE + drug_day_int;
else if drug_day_int>0 then drug_end= R_IN_SAS_DATE + drug_day_int - 1;
format drug_end yymmdd10.;
run;
%end;
%end;
%mend;
%jia_ipdteto_days;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_pre_ipdteto_drug_&year.;
set jia_pre_ipdteto_drug_&year.01 - jia_pre_ipdteto_drug_&year.12;
drop DRUG_PATH CON_FUNC_TYPE;
run;
%end;
%mend;
%jia_opdteto_year;

/*ipdteto*/
data temp. jia_pre_ipdteto_drug;
length DRUG_FRE $36.;
set jia_pre_ipdteto_drug_109 jia_pre_ipdteto_drug_108 jia_pre_ipdteto_drug_107 jia_pre_ipdteto_drug_106 jia_pre_ipdteto_drug_105 
jia_pre_ipdteto_drug_104 jia_pre_ipdteto_drug_103 jia_pre_ipdteto_drug_102 jia_pre_ipdteto_drug_101 jia_pre_ipdteto_drug_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO ORDER_CODE DRUG_FRE ORDER_Q ATC_CODE ID index_date ID_S R_IN_SAS_DATE drug_day_int drug_end BIRTH_YM;
run;

/*opdteto*/
data jia_pre_opdteto_drug;
set temp3. jia_pre_opd_drug;
keep ID index_date func_date_n drug_day drug_end BIRTH_YM atc_code drug_start;
run;

/*ipdteto*/
data jia_pre_ipdteto_drug;
set temp. jia_pre_ipdteto_drug;
keep ID index_date R_IN_SAS_DATE drug_day_int drug_end BIRTH_YM atc_code;
rename R_IN_SAS_DATE= drug_start;
run;

data jia_pre_ipdteto_drug;
set jia_pre_ipdteto_drug;
drug_day=drug_day_int;
drop drug_day_int;
run;

/*incorporate OPD and IPD*/
data jia_pre_opd_ipd_drug;
length BIRTH_YM $6.;
set jia_pre_opdteto_drug jia_pre_ipdteto_drug;
run;

/*exclude same data*/
proc sort data= jia_pre_opd_ipd_drug nodupkey;
by ID BIRTH_YM index_date drug_start drug_day drug_end atc_code;
run;

/*ATC code*/
data jia_pre_opd_ipd_drug;
length drug_name $20.;
set jia_pre_opd_ipd_drug;
/*NSAID*/
if atc_code in: ("M01A") then drug_name="NSAID";
/*Steroid*/
else if atc_code in: ("H02", "M01BA") then drug_name="Steroids";
/*csDMARDs*/
else if atc_code in: ("A07EC01") then drug_name="Sulfasalazine";
else if atc_code in: ("L04AX03") then drug_name="Methotrexate";
else if atc_code in: ("L04AA06") then drug_name="MMF";
else if atc_code in: ("L04AD01") then drug_name="Cyclosporine";
else if atc_code in: ("P01BA02") then drug_name="Hydroxychloroquine";
else if atc_code in: ("L04AX01") then drug_name="Azathioprine";
/*Biologics*/
else if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
run;

/*drug after index date*/
data jia_pre_drug;
set jia_pre_opd_ipd_drug;
if index_date<=drug_start;
run;

proc sort data= jia_pre_drug out= jia_pre_drug_id nodupkey;
by ID BIRTH_YM;
run;

/*drug*/
%macro drug(drug, name);
data jia_pre_drug_&drug.;
set jia_pre_drug;
if drug_name="&name";
run;
%mend;
%drug(nsaid, NSAID);
%drug(ster, Steroids);
%drug(sulfa, Sulfasalazine);
%drug(mtx, Methotrexate);
%drug(mmf, MMF);
%drug(cyclo, Cyclosporine);
%drug(hydrocho, Hydroxychloroquine);
%drug(aza, Azathioprine);
%drug(etan, Etanercept);
%drug(ada, Adalimumab);
%drug(tocil, Tocilizumab);
%drug(abata, Abatacept);

/*biologics drug day*/
%macro drug(drug);
data jia_pre_drug_day_&drug.;
set jia_pre_drug_&drug.;
if drug_day<7 then day_gp=1;
else if drug_day=7 then day_gp=2;
else if 7<drug_day<14 then day_gp=3;
else if drug_day=14 then day_gp=4;
else if 14<drug_day<28 then day_gp=5;
else if drug_day=28 then day_gp=6;
else if drug_day>28 then day_gp=7;
run;

proc freq data= jia_pre_drug_day_&drug.;
tables day_gp/list missprint;
run;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);

/*adjust drug supply day*/
/*Etanercept: 7 days*/
data jia_pre_drug_etan;
set jia_pre_drug_etan;
if DRUG_DAY<7 then drug_day_n=7;
else if DRUG_DAY>=7 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;

/*Adalimumab¡BTocilizumab: 14 days*/
%macro drug(drug);
data jia_pre_drug_&drug.;
set jia_pre_drug_&drug.;
if DRUG_DAY<14 then drug_day_n=14;
else if DRUG_DAY>=14 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;
%mend;
%drug(ada);
%drug(tocil);

/*Abatacept: 28 days*/
data jia_pre_drug_abata;
set jia_pre_drug_abata;
if DRUG_DAY<28 then drug_day_n=28;
else if DRUG_DAY>=28 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;

/*drug start and end day*/
%macro del_short(drug, no);
data jia_pre_drug_&drug.; 
set jia_pre_drug_&drug.;
drug_start_lag&no.=lag(drug_start); 
format drug_start_lag&no. yymmdd10.;
drug_end_lag&no.=lag(drug_end); 
format drug_end_lag&no. yymmdd10.;
by ID;
if first. ID then do; 
drug_start_lag&no.=.; 
drug_end_lag&no.=.; 
end;
run;

data jia_pre_drug_&drug.; 
set jia_pre_drug_&drug.;
if (drug_start_lag&no.=<drug_start<=drug_end_lag&no.) and (drug_start_lag&no.=<drug_end<=drug_end_lag&no.) then delete;
drop drug_start_lag&no. drug_end_lag&no.;
run;
%mend;
%del_short(nsaid, 1);
%del_short(nsaid, 2);
%del_short(nsaid, 3);
%del_short(nsaid, 4);
%del_short(nsaid, 5);
%del_short(nsaid, 6);
%del_short(nsaid, 7);
%del_short(nsaid, 8);

%del_short(ster, 1);
%del_short(ster, 2);
%del_short(ster, 3);
%del_short(ster, 4);
%del_short(ster, 5);
%del_short(ster, 6);

%del_short(sulfa, 1);
%del_short(sulfa, 2);
%del_short(sulfa, 3);
%del_short(sulfa, 4);

%del_short(mtx, 1);
%del_short(mtx, 2);
%del_short(mtx, 3);
%del_short(mtx, 4);

%del_short(mmf, 1);
%del_short(mmf, 2);

%del_short(cyclo, 1);
%del_short(cyclo, 2);

%del_short(hydrocho, 1);
%del_short(hydrocho, 2);
%del_short(hydrocho, 3);
%del_short(hydrocho, 4);
%del_short(hydrocho, 5);
%del_short(hydrocho, 6);

%del_short(aza, 1);
%del_short(aza, 2);
%del_short(aza, 3);

%del_short(etan, 1);
%del_short(etan, 2);

%del_short(ada, 1);
%del_short(ada, 2);

%del_short(tocil, 1);
%del_short(tocil, 2);

%del_short(abata, 1);
%del_short(abata, 2);

%macro drug(drug);
data jia_pre_drug_&drug._lag; 
set jia_pre_drug_&drug.;
&drug._drug_start_lag=lag(drug_start); 
format &drug._drug_start_lag yymmdd10.;
&drug._drug_end_lag=lag(drug_end); 
format &drug._drug_end_lag yymmdd10.;
by ID;
if first. ID then do; 
&drug._drug_start_lag=.;
&drug._drug_end_lag=.;
end;
run;

data jia_pre_drug_&drug._lag2; 
set jia_pre_drug_&drug._lag;
if drug_start<=&drug._drug_start_lag then drug_start= &drug._drug_start_lag;
keep ID index_date drug_start drug_end;
run;

/*grace period*/
data jia_pre_drug_&drug._lag3; 
set jia_pre_drug_&drug._lag2;
&drug._drug_start_lag=lag(drug_start); 
format &drug._drug_start_lag yymmdd10.;
&drug._drug_end_lag=lag(drug_end); 
format &drug._drug_end_lag yymmdd10.;
by ID;
if first. ID then do; 
&drug._drug_start_lag=.; 
&drug._drug_end_lag=.; 
end;
run;

data jia_pre_drug_&drug._lag_diff; 
set jia_pre_drug_&drug._lag3;
diff=drug_start - &drug._drug_end_lag;
drop &drug._drug_start_lag &drug._drug_end_lag;
run;

/*grace period: 14 or 60 days*/
data jia_pre_&drug._retain;
set jia_pre_drug_&drug._lag_diff;
retain n; 
by ID drug_start drug_end;
if first. ID then n=1;
if diff<=/*60*/ 14 then n=n;
if diff>/*60*/ 14 then n=n+1;
run;

proc sql;
create table temp. jia_pre_&drug._duration as
select ID, n, MIN(drug_start) as start format= yymmdd10., MAX(drug_end) as end format= yymmdd10.
from jia_pre_&drug._retain
group by ID, n 
order by ID, n;
quit;
%mend;
%drug(nsaid);
%drug(ster);
%drug(sulfa);
%drug(mtx);
%drug(mmf);
%drug(cyclo);
%drug(hydrocho);
%drug(aza);
%drug(etan);
%drug(ada);
%drug(tocil);
%drug(abata);

/*duration*/
%macro drug(drug);
data temp. jia_pre_&drug._duration;
set temp. jia_pre_&drug._duration;
interval= end - start;
run;

data temp. jia_pre_&drug._contin;
set temp. jia_pre_&drug._duration;
if interval>=90;
run;

proc sort data= temp. jia_pre_&drug._contin;
by ID start end;
run;
proc sort data= temp. jia_pre_&drug._contin out= temp. jia_pre_&drug._contin_id nodupkey;
by ID;
run;
%mend;
%drug(nsaid);
%drug(ster);
%drug(sulfa);
%drug(mtx);
%drug(mmf);
%drug(cyclo);
%drug(hydrocho);
%drug(aza);
%drug(etan);
%drug(ada);
%drug(tocil);
%drug(abata);

/*at least 1 JIA drug >=90 days*/
data jia_drug;
set temp. jia_pre_nsaid_contin_id temp. jia_pre_ster_contin_id temp. jia_pre_sulfa_contin_id temp. jia_pre_mtx_contin_id temp. jia_pre_mmf_contin_id temp. jia_pre_cyclo_contin_id
temp. jia_pre_hydrocho_contin_id temp. jia_pre_aza_contin_id temp. jia_pre_etan_contin_id temp. jia_pre_ada_contin_id temp. jia_pre_tocil_contin_id  temp. jia_pre_abata_contin_id;
run;

proc sort data= jia_drug;
by ID start;
run;

proc sort data= jia_drug out= jia_drug_id nodupkey;
by ID;
run;
