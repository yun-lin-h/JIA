/***Prevalent cohort***/

/*Prevalent-1: at least 1 IPD diagnosis or 3 OPD diagnosis in a year*/

/*OPD*/
/*100-108*/
%macro jia_opdte;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
data temp. jia_opdte_&ym._10 (keep= FEE_YM SEQ_NO APPL_TYPE APPL_DATE CASE_TYPE HOSP_ID ICD9CM_1-ICD9CM_3 FUNC_DATE FUNC_TYPE DRUG_DAY CITY ID BIRTH_YM ID_S); 
set opdte. H_nhi_opdte&ym._10;
array diag {3} ICD9CM_1 ICD9CM_2 ICD9CM_3;
do i=1 to 3;
if diag {i} in: ("7140", "7142", "7143", "7200", "7209", "72089", "7202", "6960", "M08", "M05", "M06", "M45", "M461", "M468", "M469", "L4050") then JIA=1;
end;
if JIA=. then delete;
drop JIA;
run;
%end;
%end;
%mend;
%jia_opdte;
/*109*/
%macro jia_opdte;
%do ym=10901 %to 10912;
data temp. jia_opdte_&ym._10 (keep= FEE_YM SEQ_NO APPL_TYPE APPL_DATE CASE_TYPE HOSP_ID ICD9CM_1-ICD9CM_3 FUNC_DATE FUNC_TYPE DRUG_DAY CITY ID BIRTH_YM ID_S); 
set raw_new. H_nhi_opdte&ym;
array diag {3} ICD9CM_1 ICD9CM_2 ICD9CM_3;
do i=1 to 3;
if diag {i} in: ("7140", "7142", "7143", "7200", "7209", "72089", "7202", "6960", "M08", "M05", "M06", "M45", "M461", "M468", "M469", "L4050") then JIA=1;
end;
if JIA=. then delete;
drop JIA;
run;
%end;
%mend;
%jia_opdte;

/*add treat end date*/
%macro jia_opdte_year;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_opdte_&ym._10 as
select a. *, b. TREAT_END_DATE
from temp. jia_opdte_&ym._10 as a
inner join opdte. H_nhi_opdte&ym._10 as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdte_year;

%macro jia_opdte_year;
%do ym=10901 %to 10912;
proc sql;
create table temp. jia_opdte_&ym._10 as
select a. *, b. TREAT_END_DATE
from temp. jia_opdte_&ym._10 as a
inner join opdte109. H_nhi_opdte&ym._10 as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%mend;
%jia_opdte_year;

/*year*/
%macro jia_opdte_year;
%do year= 100 %to 109;
data temp. jia_opdte_&year.;
set temp. jia_opdte_&year.01_10 temp. jia_opdte_&year.02_10 temp. jia_opdte_&year.03_10 temp. jia_opdte_&year.04_10 temp. jia_opdte_&year.05_10 temp. jia_opdte_&year.06_10 
temp. jia_opdte_&year.07_10 temp. jia_opdte_&year.08_10 temp. jia_opdte_&year.09_10 temp. jia_opdte_&year.10_10 temp. jia_opdte_&year.11_10 temp. jia_opdte_&year.12_10; 
run;
%end;
%mend;
%jia_opdte_year;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
data temp. jia_opdte_&year.;
set temp. jia_opdte_&year. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
length FEE_YM $6. SEQ_NO $8.;
FEE_YM= left(put(FEE_YM_1, best32.));
SEQ_NO= left(put(SEQ_NO_1, best32.));
run;
%end;
%mend var_type;
%var_type;
%macro var_type(year);
%do year= 107 %to 109;
data temp. jia_opdte_&year.;
set temp. jia_opdte_&year.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%mend var_type;
%var_type;

/*opdte_all*/  
data jia. jia_opdte_all;
length ICD9CM_1-ICD9CM_3 $7. BIRTH_YM $6.;
set temp. jia_opdte_109 temp. jia_opdte_108 temp. jia_opdte_107 temp. jia_opdte_106 temp. jia_opdte_105 temp. jia_opdte_104 temp. jia_opdte_103 temp. jia_opdte_102 temp. jia_opdte_101 temp. jia_opdte_100;
run;

/*exclude same diagnosis*/
proc sort data= jia. jia_opdte_all out= jia_opdte_all nodupkey; 
by ID BIRTH_YM FUNC_DATE ICD9CM_1 ICD9CM_2 ICD9CM_3;
run;

/*use lag2*/
/*order: ID FUNC_DATE*/
proc sort data= jia_opdte_all;
by ID BIRTH_YM FUNC_DATE;
run;

/*change func_date to func_sas*/
data jia_opdte_all;
set jia_opdte_all;
func_sas= mdy(substr(FUNC_DATE, 5, 2), substr(FUNC_DATE, 7, 2), substr(FUNC_DATE, 1, 4));
format func_sas yymmdd10.;
run;

/*lag2*/
data jia_opdte_all;
set jia_opdte_all;
by ID BIRTH_YM;
func_sas_lag2= lag2(func_sas);
format func_sas_lag2 yymmdd10.;
if first. ID then no= 1;
if 0<no<=2 then func_sas_lag2=.;
no= no+1;
retain no;
drop no;
run;

/*calculate interval*/
data jia_opdte_all;
set jia_opdte_all;
interval= func_sas - func_sas_lag2;
if interval > 365 or interval=. then delete;
if interval<= 365 then index_opdte= func_sas_lag2;
format index_opdte yymmdd10.;
run;

/*index date*/
data jia_opdte_all_index;
set jia_opdte_all;
if '01jan2012'd<=index_opdte<='31dec2019'd then output;
run;

/*keep first index date*/
proc sort data= jia_opdte_all_index out= jia. jia_opdte_all_index_id (keep= ID BIRTH_YM index_opdte);
by ID BIRTH_YM index_opdte;
run;

proc sort data= jia. jia_opdte_all_index_id nodupkey;
by ID BIRTH_YM;
run;

/*opdte*/
proc sql;
create table temp. jia_opdte_all_3times as
select a. *, b. index_opdte
from  jia. jia_opdte_all as a
inner join jia. jia_opdte_all_index_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*IPD*/
data jia. jia_ipdte_all;
set raw_new. All_IPDTE_final_s;
array diag {5} ICD9CM_1 - ICD9CM_5;
do i=1 to 5;
if diag {i} in: ("7140", "7142", "7143", "7200", "7209", "72089", "7202", "6960", "M08", "M05", "M06", "M45", "M461", "M468", "M469", "L4050") then JIA=1;
end;
if JIA=. then delete;
drop JIA;
run;

/*exclude same diagnosis*/
proc sort data= jia. jia_ipdte_all out= jia_ipdte_all nodupkey; 
by ID BIRTH_YM R_IN_SAS_DATE R_OUT_SAS_DATE ICD9CM_1- ICD9CM_5;
run;

/*R_IN_SAS_DATE*/
data jia_ipdte_all;
set jia_ipdte_all;
index_ipdte= R_IN_SAS_DATE;
format index_ipdte yymmdd10.;
run;

/*index date*/
data jia_ipdte_all_index;
set jia_ipdte_all;
index_ipdte= R_IN_SAS_DATE;
if '01jan2012'd<=index_ipdte<='31dec2019'd then output;
format index_ipdte yymmdd10.;
run;

/*first index date*/
proc sort data= jia_ipdte_all_index out= jia. jia_ipdte_all_index_id (keep= ID BIRTH_YM index_ipdte);
by ID BIRTH_YM index_ipdte;
run;

proc sort data= jia. jia_ipdte_all_index_id nodupkey;
by ID BIRTH_YM;
run;

/*ipdte*/
proc sql;
create table temp. jia_ipdte_all_1time as
select a. *, b. index_ipdte
from jia. jia_ipdte_all as a 
inner join jia. jia_ipdte_all_index_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*incorporate opdte and ipdte*/
data jia_opdte_ipdte_all;
length BIRTH_YM $6.;
set temp. jia_opdte_all_3times (keep= ID ID_S BIRTH_YM index_opdte) temp. jia_ipdte_all_1time (keep= ID ID_S BIRTH_YM index_ipdte);
if index_opdte^=" " then index_date= index_opdte;
else if index_ipdte^=" " then index_date= index_ipdte;
format index_date yymmdd10.;
run;
proc sort data= jia_opdte_ipdte_all;
by ID BIRTH_YM index_date; 
run;
proc sort data= jia_opdte_ipdte_all out= jia. jia_opdte_ipdte_all_id nodupkey;
by ID BIRTH_YM;
run;

/*Prevalent1-1: exclude data w/o enrollment records during 2012-2019*/
proc sql;
create table jia. jia_opdte_ipdte_all_id as
select a. *, b. ID_BIRTHDAY
from jia. jia_opdte_ipdte_all_id as a
inner join temp. enrol101_108_all_first as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*Prevalent-2: <16 y/o on index date*/
/*exclude data w/o ID_BIRTHDAY*/
data jia_opdte_ipdte_all_birth;
set jia. jia_opdte_ipdte_all_id;
if ID_BIRTHDAY=" " then delete;
run;

/*keep <16 y/o*/
data jia. jia_opdte_ipdte_all_age;
set jia_opdte_ipdte_all_birth;
birth= mdy(substr(ID_BIRTHDAY, 5, 2), substr(ID_BIRTHDAY, 7, 2), substr(ID_BIRTHDAY, 1, 4));
format birth yymmdd10.;
a= (index_date-birth)/365.25;
age= int(a);
drop a;
if age>= 16 then delete;
run; 

/*Prevalent-3: >= 14 days systemic NSAID after index date*/
/*opdte, ipdte*/
data jia_opdte_age;
set jia. jia_opdte_ipdte_all_age;
if index_opdte^=.;
run;
data jia_ipdte_age;
set jia. jia_opdte_ipdte_all_age;
if index_ipdte^=.;
run;

/*opdte*/
proc sql;
create table jia_opdte_all_age as
select a. *, b. birth, b. index_date, b. age
from jia. jia_opdte_all as a
inner join jia_opdte_age as b 
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*find NSAID from the druglist*/
data nsaid_jia;
set drug. druglist_jia;
if ATC_CODE in: ("M01A");
run;

/*NSAID from opdto*/
%macro jia_opdto_nsaid;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_opdto_all_nsaid_&ym._10 as
select a. *, b. ATC_CODE
from opdto. H_nhi_opdto&ym._10 as a
inner join nsaid_jia as b 
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%end;
%mend;
%jia_opdto_nsaid;

%macro jia_opdto_nsaid;
%do ym=10901 %to 10912;
proc sql;
create table temp. jia_opdto_all_nsaid_&ym._10 as
select a. *, b. ATC_CODE
from raw_new. H_nhi_opdto&ym._10 as a
inner join nsaid_jia as b 
on a. DRUG_NO= b. DRUG_NO;
quit;
%end;
%mend;
%jia_opdto_nsaid;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdto_all_nsaid_&ym._10;
set temp. jia_opdto_all_nsaid_&ym._10 (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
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
data temp. jia_opdto_all_nsaid_&ym._10;
set temp. jia_opdto_all_nsaid_&ym._10;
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
create table temp. jia_opdteto_nsaid_&ym. as
select a. *, b. ID, b. birth, b. index_date, b. age, b. ID_S, b. FUNC_DATE, b. TREAT_END_DATE, b. BIRTH_YM
from temp. jia_opdto_all_nsaid_&ym._10 as a
inner join jia_opdte_all_age as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdteto;

/*define func_date*/
%macro jia_opdteto_func;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdteto_nsaid_&ym.;
set temp. jia_opdteto_nsaid_&ym.;
if CASE_TYPE in ("08", "E3") and TREAT_END_DATE^=. then func_date_n=mdy(substr(treat_end_date, 5, 2), substr(treat_end_date, 7, 2), substr(treat_end_date, 1, 4));
else func_date_n=mdy(substr(func_date, 5, 2), substr(func_date, 7, 2), substr(func_date, 1, 4));
format func_date_n yymmdd10.;
run;
%end;
%end;
%mend;
%jia_opdteto_func;

/*within a year*/
%macro jia_opdteto_nsaid;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdteto_nsaid_&ym.;
set temp. jia_opdteto_nsaid_&ym.;
if index_date + 365 >= func_date_n >= index_date;
run;
%end;
%end;
%mend;
%jia_opdteto_nsaid;

/*DRUG_DAY*/
%macro jia_opdteto_drugday;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_opdteto_nsaid_&ym.;
set temp. jia_opdteto_nsaid_&ym.;
end_sas= func_date_n + DRUG_DAY - 1;
format end_sas yymmdd10.;
run;
%end;
%end;
%mend;
%jia_opdteto_drugday;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_opdteto_nsaid_drug_&year;
set temp. jia_opdteto_nsaid_&year.01 - temp. jia_opdteto_nsaid_&year.12;
drop DRUG_USE DRUG_FRE;
run;
%end;
%mend;
%jia_opdteto_year;

/*100-109*/
data temp. jia_opdteto_nsaid_all_drug;
set jia_opdteto_nsaid_drug_100 - jia_opdteto_nsaid_drug_109;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE ID birth index_date age ID_S FUNC_DATE DRUG_DAY end_sas BIRTH_YM func_date_n;
run;

/*ipdte*/
proc sql;
create table jia_ipdte_all_age as
select a. *, b. birth, b. index_date, b. age
from jia. jia_ipdte_all as a
inner join jia_ipdte_age as b 
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*NSAID from ipdto*/
%macro jia_ipdto_nsaid;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp. jia_ipdto_all_nsaid_&ym as
select a. *, b. ATC_CODE
from ipdto. H_nhi_ipdto&ym as a
inner join nsaid_jia as b 
on a. ORDER_CODE= b. DRUG_NO;
quit;
%end;
%end;
%mend;
%jia_ipdto_nsaid;

%macro jia_ipdto_nsaid;
%do ym= 10901 %to 10912;
proc sql;
create table temp. jia_ipdto_all_nsaid_&ym as
select a. *, b. ATC_CODE
from ipdto109. H_nhi_ipdto&ym as a
inner join nsaid_jia as b 
on a. ORDER_CODE= b. DRUG_NO;
quit;
%end;
%mend;
%jia_ipdto_nsaid;

/*FEE_YM, SEQ_NO*/
%macro var_type(year);
%do year= 107 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_ipdto_all_nsaid_&ym;
set temp. jia_ipdto_all_nsaid_&ym (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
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
data temp. jia_ipdto_all_nsaid_&ym;
set temp. jia_ipdto_all_nsaid_&ym;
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
create table temp. jia_ipdteto_nsaid_&ym. as
select a. *, b. ID, b. birth, b. index_date, b. age, b. ID_S, b. R_IN_SAS_DATE, b. BIRTH_YM
from temp. jia_ipdto_all_nsaid_&ym. as a
inner join jia_ipdte_all_age as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_ipdteto;

/*within a year*/
%macro jia_ipdteto_nsaid;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp. jia_ipdteto_nsaid_&ym.;
set temp. jia_ipdteto_nsaid_&ym.;
if index_date + 365 >= R_IN_SAS_DATE >= index_date;
run;
%end;
%end;
%mend;
%jia_ipdteto_nsaid;

/*DRUG_FRE*/
%macro jia_ipdteto_days;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_ipdteto_nsaid_drug_&ym.;
set temp. jia_ipdteto_nsaid_&ym.;
if DRUG_FRE in: ("QD") or DRUG_FRE= "QN" or DRUG_FRE= "HS" then time=1;
else if DRUG_FRE in: ("BID") or DRUG_FRE in: ("Q12H") then time=2;
else if DRUG_FRE in: ("TID") or DRUG_FRE in: ("Q8H") then time=3;
else if DRUG_FRE in: ("QID") or DRUG_FRE in: ("Q6H") then time=4;
else if DRUG_FRE in: ("Q4H") then time=6;
run;
data jia_ipdteto_nsaid_drug_&ym;
set jia_ipdteto_nsaid_drug_&ym;
if time=. then delete;
run;
%end;
%end;
%mend;
%jia_ipdteto_days;

/*drug day*/
%macro jia_ipdteto_days;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_ipdteto_nsaid_drug_&ym;
set jia_ipdteto_nsaid_drug_&ym;
d= ORDER_Q/time;
drug_day= int(d);
if drug_day<=0 then drug_end= R_IN_SAS_DATE + drug_day;
else if drug_day>0 then drug_end= R_IN_SAS_DATE + drug_day - 1;
format drug_end yymmdd10.;
run;
%end;
%end;
%mend;
%jia_ipdteto_days;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_ipdteto_nsaid_drug_&year;
set jia_ipdteto_nsaid_drug_&year.01 - jia_ipdteto_nsaid_drug_&year.12;
run;
%end;
%mend;
%jia_opdteto_year;

/*ipdteto*/
data temp. jia_ipdteto_nsaid_all_drug;
length DRUG_FRE $36.;
set jia_ipdteto_nsaid_drug_100 -  jia_ipdteto_nsaid_drug_109;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO ORDER_CODE DRUG_FRE ORDER_Q ATC_CODE ID birth index_date age ID_S R_IN_SAS_DATE time drug_day drug_end BIRTH_YM;
run;

/*opdteto*/
data jia_opdteto_nsaid;
set temp. jia_opdteto_nsaid_all_drug;
keep ID index_date func_date_n drug_day end_sas BIRTH_YM;
rename func_date_n= drug_start;
rename end_sas= drug_end;
run;

/*ipdteto*/
data jia_ipdteto_nsaid;
set temp. jia_ipdteto_nsaid_all_drug;
keep ID index_date R_IN_SAS_DATE drug_day drug_end BIRTH_YM;
rename R_IN_SAS_DATE= drug_start;
run;

/*incorporate OPD and IPD*/
data jia_opd_ipd_nsaid;
set jia_opdteto_nsaid jia_ipdteto_nsaid;
run;

/*exclude same data*/
proc sort data= jia_opd_ipd_nsaid nodupkey;
by ID BIRTH_YM index_date drug_start drug_day drug_end;
run;

/*drug start and end day*/
%macro del_short(no);
data jia_opd_ipd_nsaid; 
set jia_opd_ipd_nsaid;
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

data jia_opd_ipd_nsaid; 
set jia_opd_ipd_nsaid;
if (drug_start_lag&no.=<drug_start<=drug_end_lag&no.) and (drug_start_lag&no.=<drug_end<=drug_end_lag&no.) then delete;
drop drug_start_lag&no. drug_end_lag&no.;
run;
%mend;
%del_short(1);
%del_short(2);
%del_short(3);
%del_short(4);

data jia_opd_ipd_nsaid_lag; 
set jia_opd_ipd_nsaid;
NSAID_drug_start_lag=lag(drug_start); 
format NSAID_drug_start_lag yymmdd10.;
NSAID_drug_end_lag=lag(drug_end); 
format NSAID_drug_end_lag yymmdd10.;
by ID;
if first. ID then do; 
NSAID_drug_start_lag=.; 
NSAID_drug_end_lag=.; 
end;
run;

data jia_opd_ipd_nsaid_lag2; 
set jia_opd_ipd_nsaid_lag;
if drug_start<=NSAID_drug_start_lag then drug_start= NSAID_drug_start_lag;
keep ID BIRTH_YM index_date drug_start drug_end;
run;

/*grace period*/
data jia_opd_ipd_nsaid_lag3; 
set jia_opd_ipd_nsaid_lag2;
NSAID_drug_start_lag=lag(drug_start); 
format NSAID_drug_start_lag yymmdd10.;
NSAID_drug_end_lag=lag(drug_end); 
format NSAID_drug_end_lag yymmdd10.;
by ID BIRTH_YM;
if first. ID then do; 
NSAID_drug_start_lag=.; 
NSAID_drug_end_lag=.; 
end;
run;

data jia_opd_ipd_nsaid_lag_diff; 
set jia_opd_ipd_nsaid_lag3;
diff=drug_start - NSAID_drug_end_lag;
drop NSAID_drug_start_lag NSAID_drug_end_lag;
run;

data jia_nsaid_retain;
set jia_opd_ipd_nsaid_lag_diff;
retain n; 
by ID drug_start drug_end;
if first. ID then n=1;
if diff<=1 then n=n;
if diff>1 then n=n+1;
run;

proc sql;
create table temp. jia_nsaid_duration as
select ID, n, MIN(drug_start) as start format= yymmdd10., MAX(drug_end) as end format= yymmdd10.
from jia_nsaid_retain
group by ID, n 
order by ID, n;
quit;

/*index date*/
proc sort data= jia_nsaid_retain out= jia_nsaid_retain_id nodupkey;
by ID BIRTH_YM;
run;
proc sql;
create table jia_nsaid_duration as
select a. *, b. index_date
from temp. jia_nsaid_duration as a
left join jia_nsaid_retain_id as b
on a. ID= b. ID;
quit;

/*exclude NSAID<14 days*/
data jia. jia_nsaid_duration;
set jia_nsaid_duration;
nsaid_duration= end - start +1;
if nsaid_duration>= 14;
run;

/*number*/
proc sort data= jia. jia_nsaid_duration out= jia. jia_nsaid_duration_id nodupkey;
by ID;
run;

/***Incident cohort***/
/*Incident-1: exclude data with JIA diagnosis in the past year*/
proc sql;
create table jia_opdte_all_nsaid as
select a. *, b. index_date
from jia. jia_opdte_all as a
inner join jia. jia_nsaid_duration_id as b
on a. ID= b. ID;
quit;

/*exclude*/
data jia_opdte_all_no_inc;
set jia_opdte_all_nsaid;
func_sas= mdy(substr(FUNC_DATE, 5, 2), substr(FUNC_DATE, 7, 2), substr(FUNC_DATE, 1, 4));
format func_sas yymmdd10.;
if index_date - 365 <= func_sas < index_date then inc=1;
if inc=1 then output;
drop inc;
run;

/*keep*/
proc sort data= jia_opdte_all_no_inc;
by ID BIRTH_YM func_sas;
run;
proc sort data= jia_opdte_all_no_inc out= jia_opdte_all_no_inc_id nodupkey;
by ID BIRTH_YM;
run;

/*ipdte*/
proc sql;
create table jia_ipdte_all_nsaid as
select a. *, b. index_date
from jia. jia_ipdte_all as a
inner join jia. jia_nsaid_duration_id as b
on a. ID= b. ID;
quit;

/*exclude*/
data jia_ipdte_all_no_inc;
set jia_ipdte_all_nsaid;
if index_date - 365 <= R_IN_SAS_DATE < index_date then inc=1;
if inc=1 then output;
drop inc;
run;

/*keep*/
proc sort data= jia_ipdte_all_no_inc;
by ID BIRTH_YM R_IN_SAS_DATE;
run;
proc sort data= jia_ipdte_all_no_inc out= jia_ipdte_all_no_inc_id nodupkey;
by ID BIRTH_YM;
run;

/*incorporate OPD and IPD*/
data jia_opdte_ipdte_all_no_inc_id;
set jia_opdte_all_no_inc_id (keep= ID BIRTH_YM index_date) jia_ipdte_all_no_inc_id (keep= ID BIRTH_YM index_date);
run;

/*data with JIA diagnosis*/
proc sort data= jia_opdte_ipdte_all_no_inc_id out= jia. jia_opdte_ipdte_all_no_inc_id nodupkey;
by ID BIRTH_YM;
run;

/*exclude*/
proc sql;
create table jia. jia_opdte_ipdte_all_inc as
select a. *
from jia. jia_nsaid_duration_id as a
left join jia. jia_opdte_ipdte_all_no_inc_id as b
on a. ID= b. ID
where b. ID is null;
quit;
