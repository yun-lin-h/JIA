/*OPD*/
/*JIA incident cohort, opdte*/
proc sql;
create table temp2. jia_inc_opdte as
select a. *, b. index_date
from jia. jia_opdte_all as a
inner join jia. jia_opdte_ipdte_all_inc as b
on a. ID= b. ID;
quit;

/*jia biologics druglist*/
data drug. biologics_jia;
set drug. druglist_jia;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24");
run;

/*JIA biologics from opdto*/
%macro jia_opdto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp2. jia_opdto_bio_&ym.;
length drug_name $20.;
set temp. jia_opdto_drug_&ym.;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
run;
%end;
%end;
%mend;
%jia_opdto_drug;

/*opdte, opdto*/
%macro jia_opdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp2. jia_inc_opdteto_bio_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. FUNC_DATE, b. TREAT_END_DATE, b. BIRTH_YM, b. CITY, b. ICD9CM_1, b. ICD9CM_2, b. ICD9CM_3
from temp2. jia_opdto_bio_&ym. as a
inner join temp2. jia_inc_opdte as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdteto;

/*define func_date*/
%macro jia_inc_opdteto_func;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp2. jia_inc_opdteto_bio_&ym.;
set temp2. jia_inc_opdteto_bio_&ym.;
if CASE_TYPE in ("08", "E3") and TREAT_END_DATE^=. then func_date_n=mdy(substr(treat_end_date, 5, 2), substr(treat_end_date, 7, 2), substr(treat_end_date, 1, 4));
else func_date_n=mdy(substr(func_date, 5, 2), substr(func_date, 7, 2), substr(func_date, 1, 4));
format func_date_n yymmdd10.;
run;
%end;
%end;
%mend;
%jia_inc_opdteto_func;

/*DRUG_DAY*/
%macro jia_opdteto_drugday;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp2. jia_inc_opdteto_bio_&ym.;
set temp2. jia_inc_opdteto_bio_&ym.;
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
data jia_inc_opdteto_bio_&year.;
set temp2. jia_inc_opdteto_bio_&year.01 - temp2. jia_inc_opdteto_bio_&year.12;
drop DRUG_USE DRUG_PATH CURE_PATH;
run;
%end;
%mend;
%jia_opdteto_year;

/*year*/
data temp2. jia_inc_opdteto_bio;
set jia_inc_opdteto_bio_109 jia_inc_opdteto_bio_108 jia_inc_opdteto_bio_107 jia_inc_opdteto_bio_106 jia_inc_opdteto_bio_105
jia_inc_opdteto_bio_104 jia_inc_opdteto_bio_103 jia_inc_opdteto_bio_102 jia_inc_opdteto_bio_101 jia_inc_opdteto_bio_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE ID index_date ID_S FUNC_DATE DRUG_DAY end_sas BIRTH_YM func_date_n drug_name;
run;

/*opdte, druge*/
%macro jia_opdte_druge;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp3. jia_inc_opdtege_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from temp2. jia_inc_opdte as a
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
create table temp3. jia_inc_opdtege_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from temp2. jia_inc_opdte as a
inner join druge109. H_nhi_druge&ym. as b
on a. ID= b. ID and a. FUNC_DATE= b. FUNC_DATE and a. HOSP_ID= b. R_HOSP_ID and a. PRSN_ID= b. PRSN_ID;
quit;
%end;
%mend;
%jia_opdte_druge;

/*date*/
%macro jia_opdte_druge;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_inc_opdtege_&ym.;
set temp3. jia_inc_opdtege_&ym.;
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
data temp3. jia_inc_opdtege_&ym.;
set temp3. jia_inc_opdtege_&ym. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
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
data temp3. jia_inc_opdtege_&ym.;
set temp3. jia_inc_opdtege_&ym.;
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

/*find biologics from JIA drugo*/
%macro jia_opdto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp3. jia_drugo_bio_&ym.;
length drug_name $20.;
set temp3. jia_drugo_drug_&ym.
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
run;
%end;
%end;
%mend;
%jia_opdto_drug;

/*JIA inc druge, biologics drugo*/
%macro jia_drugego;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp3. jia_inc_drugego_bio_&ym. as
select a. ID, a. BIRTH_YM, a. DRUG_DAY, a. R_HOSP_ID, a. index_date, a. TREAT_END_DATE, a. CASE_TYPE_opdte,
									  a. FUNC_DATE_n, a. DRUG_DATE_n,
									  b.*
from temp3. jia_inc_opdtege_&ym. as a
inner join temp3. jia_drugo_bio_&ym. as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_drugego;

/*year*/
%macro jia_drugego;
%do year= 100 %to 109;
data jia_inc_bio_drugego_&year.;
set temp3. jia_inc_drugego_bio_&year.01 - temp3. jia_inc_drugego_bio_&year.12;
drug_use_n=drug_use*1;
drop drug_use CASE_TYPE DRUG_PATH SEQ_NO;
run;
%end;
%mend;
%jia_drugego;

/*year*/
data temp3. jia_inc_drugego_bio;
set jia_inc_drugego_bio_109 jia_inc_drugego_bio_108 jia_inc_drugego_bio_107 jia_inc_drugego_bio_106 jia_inc_drugego_bio_105 jia_inc_drugego_bio_104 jia_inc_drugego_bio_103 jia_inc_drugego_bio_102 jia_inc_drugego_bio_101 jia_inc_drugego_bio_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE DRUG_NO ATC_CODE ID index_date DRUG_DAY BIRTH_YM func_date_n R_HOSP_ID drug_date_n CASE_TYPE_opdte DRUG_FRE drug_use_n;
run;

/*opdteto, drugego*/
data temp3. jia_inc_opd_bio;
set temp3. jia_inc_drugego_bio (keep= ID BIRTH_YM DRUG_DAY index_date func_date_n drug_date_n DRUG_NO DRUG_FRE ATC_code drug_use_n) 
temp2. jia_inc_opdteto_bio (keep= DRUG_NO DRUG_DAY ATC_code ID index_date BIRTH_YM func_date_n end_sas);
run;

/*drugego*/
data temp3. jia_inc_opd_bio;
set temp3. jia_inc_opd_bio;
if end_sas^=. then drug_end=end_sas;
else if end_sas=. and DRUG_DAY=0 then drug_end= DRUG_DATE_N + DRUG_DAY;
else if DRUG_DAY=0 then drug_end= DRUG_DATE_N + DRUG_DAY;
else if end_sas=. then drug_end= DRUG_DATE_N + DRUG_DAY -1;
format drug_end yymmdd10.;
run;

data temp3. jia_inc_opd_bio;
set temp3. jia_inc_opd_bio;
if DRUG_DATE_n^=. then drug_start= DRUG_DATE_n;
else if DRUG_DATE_n=. then drug_start= FUNC_DATE_N;
format drug_start yymmdd10.;
run;

/*keep*/
proc sort data= temp3. jia_inc_opd_bio out= temp3. jia_inc_opd_bio nodupkey;
by ID BIRTH_YM index_date drug_start DRUG_NO end_sas;
run;

/*IPD*/
/*JIA incident cohort, ipdte*/
proc sql;
create table temp2. jia_inc_ipdte as
select a. *, b. index_date
from jia. jia_ipdte_all as a
inner join jia. jia_opdte_ipdte_all_inc as b
on a. ID= b. ID;
quit;

/*find JIA biologics from ipdto*/
%macro jia_ipdto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data temp2. jia_ipdto_bio_&ym.;
length drug_name $20.;
set temp. jia_ipdto_drug_&ym.;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
run;
%end;
%end;
%mend;
%jia_ipdto_drug;

/*ipdte, ipdto*/
%macro jia_ipdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp2. jia_inc_ipdteto_bio_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. R_IN_SAS_DATE, b. BIRTH_YM
from temp2. jia_ipdto_bio_&ym. as a
inner join temp2. jia_inc_ipdte as b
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
data jia_inc_ipdteto_bio_&ym.;
set temp2. jia_inc_ipdteto_bio_&ym.;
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
data jia_inc_ipdteto_bio_&ym.;
set jia_inc_ipdteto_bio_&ym.;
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
data jia_inc_ipdteto_bio_&ym.;
set jia_inc_ipdteto_bio_&ym.;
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
data jia_inc_ipdteto_bio_&year.;
set jia_inc_ipdteto_bio_&year.01 - jia_inc_ipdteto_bio_&year.12;
drop DRUG_PATH CON_FUNC_TYPE;
run;
%end;
%mend;
%jia_opdteto_year;

/*ipdteto*/
data temp2. jia_inc_ipdteto_bio;
length DRUG_FRE $36.;
set jia_inc_ipdteto_bio_109 jia_inc_ipdteto_bio_108 jia_inc_ipdteto_bio_107 jia_inc_ipdteto_bio_106 jia_inc_ipdteto_bio_105
jia_inc_ipdteto_bio_104 jia_inc_ipdteto_bio_103 jia_inc_ipdteto_bio_102 jia_inc_ipdteto_bio_101 jia_inc_ipdteto_bio_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO ORDER_CODE DRUG_FRE ORDER_Q ATC_CODE ID index_date ID_S R_IN_SAS_DATE drug_day_int drug_end BIRTH_YM drug_name;
run;

/*opdteto, drugego*/
data jia_inc_opd_bio;
set temp3. jia_inc_opd_bio;
keep ID index_date func_date_n drug_day drug_end BIRTH_YM atc_code drug_start;
run;

/*ipdteto*/
data jia_inc_ipdteto_bio;
set temp2. jia_inc_ipdteto_bio;
keep ID index_date R_IN_SAS_DATE drug_day_int drug_end BIRTH_YM atc_code;
rename R_IN_SAS_DATE= drug_start;
run;

data jia_inc_ipdteto_bio;
set jia_inc_ipdteto_bio;
drug_day=drug_day_int;
drop drug_day_int;
run;

/*OPD, IPD*/
data jia_inc_opd_ipd_bio;
length BIRTH_YM $6.;
set jia_inc_opd_bio jia_inc_ipdteto_bio;
run;

/*keep*/
proc sort data= jia_inc_opd_ipd_bio nodupkey;
by ID index_date drug_start drug_end drug_day atc_code drug_name BIRTH_YM ;
run;

/*follow-up duration*/
proc sql;
create table jia_inc_opd_ipd_bio as
select a.*, b. D_DATE
from jia_inc_opd_ipd_bio as a
left join temp. death100_109 as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

data jia_inc_opd_ipd_bio;
set jia_inc_opd_ipd_bio;
d_date_sas= mdy(substr(D_DATE, 5, 2), substr(D_DATE, 7, 2), substr(D_DATE, 1, 4));
if D_DATE^=" " then end_fu=d_date_sas;
else end_fu= '31dec2020'd;
format end_fu d_date_sas yymmdd10.;
run;

/*keep drugs after index date*/
data jia_inc_bio;
set jia_inc_opd_ipd_bio;
if index_date<=drug_start;
run;

/*start*/
proc sort data= jia_inc_bio;
by ID drug_start drug_end;
run;

/*biologics*/
proc sort data= jia_inc_bio out= jia_inc_bio_id nodupkey;
by ID BIRTH_YM;
run;

proc freq data=jia_inc_bio_id;
table drug_name;
run;

/*biologics*/
%macro biologics(drug, dr);
data jia_inc_bio_1st_&dr.;
set jia_inc_bio_id;
if drug_name="&drug";
run;
%mend;
%biologics(Etanercept, etan);
%biologics(Adalimumab, ada);
%biologics(Tocilizumab, tocil);
%biologics(Abatacept, abata);

%macro drug(drug, name);
data jia_inc_bio_&drug.;
set jia_inc_bio;
if drug_name="&name";
run;
%mend;
%drug(etan, Etanercept);
%drug(ada, Adalimumab);
%drug(tocil, Tocilizumab);
%drug(abata , Abatacept);

/*biologics drug day*/
%macro drug(drug);
data jia_inc_bio_day_&drug.;
set jia_inc_bio_&drug.;
if drug_day<7 then day_gp=1;
else if drug_day=7 then day_gp=2;
else if 7<drug_day<14 then day_gp=3;
else if drug_day=14 then day_gp=4;
else if 14<drug_day<28 then day_gp=5;
else if drug_day=28 then day_gp=6;
else if drug_day>28 then day_gp=7;
run;

proc freq data= jia_inc_drug_day_&drug.;
tables day_gp/list missprint;
run;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);

/*adjust biologics drug supply day*/
/*Etanercept: 7 days*/
data jia_inc_bio_etan;
set jia_inc_bio_etan;
if DRUG_DAY<7 then drug_day_n=7;
else if DRUG_DAY>=7 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;

/*Adalimumab¡BTocilizumab: 14 days*/
%macro drug(drug);
data jia_inc_bio_&drug.;
set jia_inc_bio_&drug.;
if DRUG_DAY<14 then drug_day_n=14;
else if DRUG_DAY>=14 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;
%mend;
%drug(ada);
%drug(tocil);

/*Other biologics: 28 days*/
%macro drug(drug);
data jia_inc_bio_&drug.;
set jia_inc_bio_&drug.;
if DRUG_DAY<28 then drug_day_n=28;
else if DRUG_DAY>=28 then drug_day_n=DRUG_DAY;
drug_end= drug_start + drug_day_n -1;
run;
%mend;
%drug(abata);

/*drug start and end date*/
%macro del_short(drug, no);
data jia_inc_bio_&drug.; 
set jia_inc_bio_&drug.;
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

data jia_inc_bio_&drug.; 
set jia_inc_bio_&drug.;
if (drug_start_lag&no.=<drug_start<=drug_end_lag&no.) and (drug_start_lag&no.=<drug_end<=drug_end_lag&no.) then delete;
drop drug_start_lag&no. drug_end_lag&no.;
run;
%mend;
%del_short(etan, 1);
%del_short(etan, 2);

%del_short(ada, 1);
%del_short(ada, 2);

%del_short(tocil, 1);
%del_short(tocil, 2);

%del_short(abata, 1);
%del_short(abata, 2);

%macro drug(drug);
data jia_inc_bio_&drug._lag; 
set jia_inc_bio_&drug.;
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

data jia_inc_bio_&drug._lag2; 
set jia_inc_bio_&drug._lag;
if drug_start<=&drug._drug_start_lag then drug_start= &drug._drug_start_lag;
keep ID index_date drug_start drug_end;
run;

/*grace period*/
data jia_inc_bio_&drug._lag3; 
set jia_inc_bio_&drug._lag2;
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

data jia_inc_bio_&drug._lag_diff; 
set jia_inc_bio_&drug._lag3;
diff=drug_start - &drug._drug_end_lag;
drop &drug._drug_start_lag &drug._drug_end_lag;
run;

data jia_inc_bio_&drug._retain;
set jia_inc_bio_&drug._lag_diff;
retain n; 
by ID drug_start drug_end;
if first. ID then n=1;
if diff<=1 then n=n;
if diff>1 then n=n+1;
run;

proc sql;
create table jia_inc_bio_&drug._duration as
select ID, n, MIN(drug_start) as start format= yymmdd10., MAX(drug_end) as end format= yymmdd10.
from jia_inc_bio_&drug._retain
group by ID, n 
order by ID, n;
quit;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);
%drug(abata);

/*BIRTH_YM, drug_name, index_date, ATC_code, end_fu*/
%macro drug(drug);
proc sort data= jia_inc_bio_&drug. out= jia_inc_bio_&drug._id nodupkey;
by ID;
run;

proc sql;
create table jia_inc_bio_&drug._duration as
select a.*, b. BIRTH_YM, b. drug_name, b. index_date, b. ATC_code, b. end_fu
from jia_inc_bio_&drug._duration as a
inner join jia_inc_bio_&drug._id as b
on a. ID= b. ID;
quit;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);
%drug(abata);

data temp2. jia_inc_bio;
set jia_inc_bio_etan_duration jia_inc_bio_ada_duration jia_inc_bio_tocil_duration jia_inc_bio_abata_duration;
run;

/***Incident cohort***/
/*first biologic*/
data jia_inc_bio_first;
set temp2. jia_inc_bio;
duration= start - index_date;
duration_year= duration/365.25;
run;

proc sort data= jia_inc_bio_first;
by ID start end;
run;

proc sort data= jia_inc_bio_first nodupkey;
by ID;
run;

proc univariate data= jia_inc_bio_first;
title "diagnosed to first biologic use";
var duration_year;
run;

/*drug*/
%macro biologics(drug, dr);
data jia_inc_bio_first_&dr.;
set jia_inc_bio_first;
if drug_name="&drug";
run;
%mend;
%biologics(Etanercept, etan);
%biologics(Adalimumab, ada);
%biologics(Tocilizumab, tocil);
%biologics(Abatacept, abata);

/*treatment duration mean, IQR*/
%macro biologics(drug, dr);
proc univariate data= jia_inc_bio_first_&dr.;
title "diagnosed to first &drug. use";
var duration_year;
run;
%mend;
%biologics(Etanercept, etan);
%biologics(Adalimumab, ada);
%biologics(Tocilizumab, tocil);
%biologics(Abatacept, abata);

/*incident cohort, end of follow up date*/
proc sql;
create table jia_inc_end_fu as
select a. ID, a. index_date, b. D_DATE
from jia. jia_opdte_ipdte_all_inc as a
left join temp. death100_109 as b
on a. ID= b. ID;
quit;

data jia_inc_end_fu;
set jia_inc_end_fu;
d_date_sas= mdy(substr(D_DATE, 5, 2), substr(D_DATE, 7, 2), substr(D_DATE, 1, 4));
if D_DATE^=" " then end_fu=d_date_sas;
else end_fu= '31dec2020'd;
format end_fu d_date_sas yymmdd10.;
run;

/*diagnosed to biologics use*/
proc sql;
create table jia_inc_no_bio as
select a.*
from jia_inc_end_fu as a
left join jia_inc_bio_first as b
on a. ID= b. ID
where b. ID is null;
quit;

/*label bio 0 or 1*/
data jia_inc_no_bio;
set jia_inc_no_bio;
bio=0;
run;

data jia_inc_bio_first;
set jia_inc_bio_first;
bio=1;
run;

/*set*/
data jia_inc_bio_all;
set jia_inc_no_bio jia_inc_bio_first;
keep ID index_date end_fu start end bio;
run;

data jia_inc_bio_all;
set jia_inc_bio_all;
if bio=1 then duration= start - index_date;
else if bio=0 then duration= end_fu - index_date;
duration_year= duration/365.25;
run;

%include "/*KM plot macro*/";

ods html image_dpi=300; 
%ProvideSurvivalMacros
%let TitleText0 = "JIA diagnosed to biologics use";
%let TitleText2 = &titletext0;
%let nTitles    = 1;
%let yOptions= label="Survival probability" linearopts=(viewmin=0 viewmax=1 tickvaluelist=(0 .2 .4 .6 .8 1.0));
%let xOptions= label="Years" linearopts=(tickvaluelist=(0 1 2 3 4 5 6 7));
%let AtRiskOpts = labelattrs=(size=10pt weight=bold) valueattrs=(size=10pt);
%let GraphOpts = attrpriority=none
DataLinePatterns=(Solid Solid)
DataContrastColors=(CXEF6C00 CX00755E)
DataColors=(CXEF6C00 CX00755E);
%CompileSurvivalTemplates

/*KM plot of diagnosed to biologics use*/ /*index date to biologics use*/
proc lifetest data=jia_inc_bio_all method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5 6 7);
time duration_year*bio(0);
run;


%ProvideSurvivalMacros
proc template;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival / store=sasuser.templat;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival2 / store=sasuser.templat;
run;

/*medication rate*/
ods select cif;
proc lifetest data=jia_inc_bio_all plots=cif(test) timelist=1 3 5;
time duration_year*bio(0)/eventcode=1; 
run;
