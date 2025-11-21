/*OPD*/
/*biologics, opdte*/
proc sql;
create table jia_inc_opdte_bio as
select a. *, b. end_fu
from temp2. jia_inc_opdte as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*opdte, opdto*/
%macro jia_opdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp2. jia_inc_opdteto_bio_drug_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. FUNC_DATE, b. TREAT_END_DATE, b. BIRTH_YM, b. end_fu
from temp. jia_opdto_drug_&ym. as a
inner join jia_inc_opdte_bio as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdteto;

/*biologics, DMARDs*/
%macro jia_opdteto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_bio_d_&ym.;
length drug_name $20.;
set temp2. jia_inc_opdteto_bio_drug_&ym.;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24", "A07EC01", "L04AX03", "L04AA06", "L04AD01", "P01BA02", "L04AX01");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
/*DMARDs*/
else if atc_code in: ("A07EC01") then drug_name="Sulfasalazine";
else if atc_code in: ("L04AX03") then drug_name="Methotrexate";
else if atc_code in: ("L04AA06") then drug_name="MMF";
else if atc_code in: ("L04AD01") then drug_name="Cyclosporine";
else if atc_code in: ("P01BA02") then drug_name="Hydroxychloroquine";
else if atc_code in: ("L04AX01") then drug_name="Azathioprine";
run;
%end;
%end;
%mend;
%jia_opdteto_drug;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_bio_d_&year.;
set jia_bio_d_&year.01 - jia_bio_d_&year.12;
drop DRUG_USE DRUG_PATH CURE_PATH;
run;
%end;
%mend;
%jia_opdteto_year;

/*opdteto*/
data temp2. jia_inc_opdteto_bio_d;
set jia_bio_d_109 jia_bio_d_108 jia_bio_d_107 jia_bio_d_106 jia_bio_d_105 jia_bio_d_104 jia_bio_d_103 jia_bio_d_102 jia_bio_d_101 jia_bio_d_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE CASE_TYPE ID index_date ID_S FUNC_DATE DRUG_DAY BIRTH_YM TREAT_END_DATE end_fu drug_name;
run;

/*opdte, druge*/
%macro jia_opdte_druge;
%do year= 100 %to 108;
%do ym=&year.01 %to &year.12;
proc sql;
create table jia_inc_opdtege_drug_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from jia_inc_opdte_bio as a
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
create table jia_inc_opdtege_drug_&ym. as
select a. index_date, a. TREAT_END_DATE, a. BIRTH_YM, a. CASE_TYPE as CASE_TYPE_opdte, b. *
from jia_inc_opdte_bio as a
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
data jia_inc_opdtege_drug_&ym.;
set jia_inc_opdtege_drug_&ym.;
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
data jia_inc_opdtege_drug_&ym.;
set jia_inc_opdtege_drug_&ym. (rename=(FEE_YM= FEE_YM_1 SEQ_NO= SEQ_NO_1));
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
data jia_inc_opdtege_drug_&ym.;
set jia_inc_opdtege_drug_&ym.;
drop FEE_YM_1 SEQ_NO_1;
run;
%end;
%end;
%mend var_type;
%var_type;

/*JIA inc druge, drugo*/
%macro jia_drugego;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table jia_inc_drugego_drug_&ym. as
select a. ID, a. BIRTH_YM, a. DRUG_DAY, a. R_HOSP_ID, a. index_date, a. TREAT_END_DATE, a. CASE_TYPE_opdte,
									  a. FUNC_DATE_n, a. DRUG_DATE_n,
									  b.*
from jia_inc_opdtege_drug_&ym. as a
inner join temp3. jia_drugo_drug_&ym. as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_drugego;

/*biologics, DMARDs*/
%macro jia_opdteto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_drugego_bio_d_&ym.;
length drug_name $20.;
set jia_inc_drugego_drug_&ym.;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24", "A07EC01", "L04AX03", "L04AA06", "L04AD01", "P01BA02", "L04AX01");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
/*DMARDs*/
else if atc_code in: ("A07EC01") then drug_name="Sulfasalazine";
else if atc_code in: ("L04AX03") then drug_name="Methotrexate";
else if atc_code in: ("L04AA06") then drug_name="MMF";
else if atc_code in: ("L04AD01") then drug_name="Cyclosporine";
else if atc_code in: ("P01BA02") then drug_name="Hydroxychloroquine";
else if atc_code in: ("L04AX01") then drug_name="Azathioprine";
run;
%end;
%end;
%mend;
%jia_opdteto_drug;

/*year*/
%macro jia_opdteto_year;
%do year= 100 %to 109;
data jia_drugego_bio_d_&year.;
set jia_drugego_bio_d_&year.01 - jia_drugego_bio_d_&year.12;
drop DRUG_USE CASE_TYPE DRUG_PATH SEQ_NO;
run;
%end;
%mend;
%jia_opdteto_year;

/*drugego*/
data temp2. jia_inc_drugego_bio_d;
set jia_drugego_bio_d_109 jia_drugego_bio_d_108 jia_drugego_bio_d_107 jia_drugego_bio_d_106 jia_drugego_bio_d_105 
jia_drugego_bio_d_104 jia_drugego_bio_d_103 jia_drugego_bio_d_102 jia_drugego_bio_d_101 jia_drugego_bio_d_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE DRUG_NO ATC_CODE ID index_date DRUG_DAY BIRTH_YM func_date_n R_HOSP_ID drug_date_n CASE_TYPE_opdte DRUG_FRE;
run;

/*drugego, opdteto*/
data temp2. jia_inc_opd_bio_d;
set temp2. jia_inc_opdteto_bio_d temp2. jia_inc_drugego_bio_d;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE CASE_TYPE ID index_date ID_S FUNC_DATE DRUG_DAY BIRTH_YM TREAT_END_DATE end_fu drug_name;
run;

/*IPD*/
/*biologics, ipdte*/
proc sql;
create table jia_inc_ipdte_bio as
select a. *, b. end_fu
from temp2. jia_inc_ipdte as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*ipdte, ipdto*/
%macro jia_ipdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table temp2. jia_inc_ipdteto_bio_drug_&ym. as
select a. *, b. ID, b. index_date, b. ID_S, b. R_IN_SAS_DATE, b. BIRTH_YM, b. end_fu
from temp. jia_ipdto_drug_&ym. as a
inner join jia_inc_ipdte_bio as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_ipdteto;

/*biologics, DMARDs*/
%macro jia_ipdteto_drug;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_ipd_bio_d_&ym.;
length drug_name $20.;
set temp2. jia_inc_ipdteto_bio_drug_&ym.;
if atc_code in:("L04AB01", "L04AB04", "L04AC07", "L04AA24", "A07EC01", "L04AX03", "L04AA06", "L04AD01", "P01BA02", "L04AX01");
/*Biologics*/
if atc_code in: ("L04AB01") then drug_name="Etanercept";
else if atc_code in: ("L04AB04") then drug_name="Adalimumab";
else if atc_code in: ("L04AC07") then drug_name="Tocilizumab";
else if atc_code in: ("L04AA24") then drug_name="Abatacept";
/*DMARDs*/
else if atc_code in: ("A07EC01") then drug_name="Sulfasalazine";
else if atc_code in: ("L04AX03") then drug_name="Methotrexate";
else if atc_code in: ("L04AA06") then drug_name="MMF";
else if atc_code in: ("L04AD01") then drug_name="Cyclosporine";
else if atc_code in: ("P01BA02") then drug_name="Hydroxychloroquine";
else if atc_code in: ("L04AX01") then drug_name="Azathioprine";
run;
%end;
%end;
%mend;
%jia_ipdteto_drug;

/*year*/
%macro jia_ipdteto_year;
%do year= 100 %to 109;
data jia_ipd_bio_d_&year.;
set jia_ipd_bio_d_&year.01 - jia_ipd_bio_d_&year.12;
drop DRUG_PATH CON_FUNC_TYPE;
run;
%end;
%mend;
%jia_ipdteto_year;

/*ipdteto*/
data temp2. jia_inc_ipd_bio_d;
length DRUG_FRE $36.;
set jia_ipd_bio_d_109 jia_ipd_bio_d_108 jia_ipd_bio_d_107 jia_ipd_bio_d_106 jia_ipd_bio_d_105 
jia_ipd_bio_d_104 jia_ipd_bio_d_103 jia_ipd_bio_d_102 jia_ipd_bio_d_101 jia_ipd_bio_d_100;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO ORDER_CODE DRUG_FRE ORDER_Q ATC_CODE ID index_date ID_S R_IN_SAS_DATE BIRTH_YM end_fu drug_name DRUG_USE;
run;

/*first biologics*/
proc sql;
create table jia_inc_opd_1stbio as
select a. *
from temp2. jia_inc_opd_bio_d as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM and a. drug_name= b. drug_name;
quit;

proc sql;
create table jia_inc_ipd_1stbio as
select a. *
from temp2. jia_inc_ipd_bio_d as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM and a. drug_name= b. drug_name;
quit;

/*keep*/
proc sort data= jia_inc_opd_1stbio out=jia_inc_opd_1stbio_rx nodupkey;
by FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO;
run;

proc sort data= jia_inc_ipd_1stbio out=jia_inc_ipd_1stbio_rx nodupkey;
by FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO;
run;

/*DMARDs*/
data jia_inc_opd_dmards;
set temp2. jia_inc_opd_bio_d;
if atc_code in:("A07EC01", "L04AX03", "L04AA06", "L04AD01", "P01BA02", "L04AX01");
run;

data jia_inc_ipd_dmards;
set temp2. jia_inc_ipd_bio_d;
if atc_code in:("A07EC01", "L04AX03", "L04AA06", "L04AD01", "P01BA02", "L04AX01");
run;

/*keep*/
proc sort data= jia_inc_opd_dmards out=jia_inc_opd_dmards_rx nodupkey;
by FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO;
run;

proc sort data= jia_inc_ipd_dmards out=jia_inc_ipd_dmards_rx nodupkey;
by FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO;
run;

/*biologics, DMARDs*/
proc sql;
create table jia_inc_opd_com_bio_d as
select a. *, b. drug_name as dmards, b. func_date as func_dmards, b. treat_end_date as treat_end_dmards, b. drug_day as drug_day_dmards, b. case_type as case_type_dmards
from jia_inc_opd_1stbio_rx as a
inner join jia_inc_opd_dmards_rx as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;

proc sql;
create table jia_inc_ipd_com_bio_d as
select a. *, b. drug_name as dmards, b. R_IN_SAS_DATE as in_dmards, b. order_q as order_q_dmards, b. drug_use as drug_use_dmards, b. drug_fre as drug_fre_dmards
from jia_inc_ipd_1stbio_rx as a
inner join jia_inc_ipd_dmards_rx as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;

/*ID, date*/
proc sort data=jia_inc_opd_com_bio_d;
by ID FUNC_DATE;
run;

proc sort data=jia_inc_ipd_com_bio_d;
by ID R_IN_SAS_DATE;
run;

/*FUNC_DATE*/
data jia_inc_opd_com_bio_d;
set jia_inc_opd_com_bio_d;
func_sas= mdy(substr(FUNC_DATE, 5, 2), substr(FUNC_DATE, 7, 2), substr(FUNC_DATE, 1, 4));
format func_sas yymmdd10.;
run;

/*cut off point*/
proc sql;
create table jia_inc_opd_com_bio_d as
select a. *, b. drug_start
from jia_inc_opd_com_bio_d as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

proc sql;
create table jia_inc_ipd_com_bio_d as
select a. *, b. drug_start
from jia_inc_ipd_com_bio_d as a
inner join jia_inc_bio_id as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*OPD: DMARDs*/
data jia_inc_opd_com_time;
length com_time $6.;
set jia_inc_opd_com_bio_d;
interval= func_sas - drug_start;
if 0<=interval<= 365  then com_time="before";
else if interval> 365 then com_time="after";
else if com_time=" " then delete;
run;

proc sort data= jia_inc_opd_com_time out=jia_inc_opd_com_time1 nodupkey;
by ID com_time;
run;

/*IPD: DMARDs*/
data jia_inc_ipd_com_time;
length com_time $6.;
set jia_inc_ipd_com_bio_d;
interval= R_IN_SAS_DATE - drug_start;
if 0<= interval<= 365  then com_time="before";
else if interval> 365 then com_time="after";
else if com_time=" " then delete;
run;

proc sort data= jia_inc_ipd_com_time out=jia_inc_ipd_com_time1 nodupkey;
by ID com_time;
run;

/*OPD, IPD*/
data jia_inc_all_com_time;
length BIRTH_YM $6.;
set jia_inc_opd_com_time1 (keep= com_time drug_name ID index_date ID_S BIRTH_YM end_fu dmards func_sas interval)
jia_inc_ipd_com_time1 (keep= com_time drug_name ID index_date ID_S BIRTH_YM end_fu dmards R_IN_SAS_DATE interval);
run;

proc sort data= jia_inc_all_com_time out=jia_inc_all_com_time1 nodupkey;
by ID com_time;
run;

/*by biologics*/
%macro drug(bio, biologics);
data jia_inc_all_com_time_&bio.;
set jia_inc_all_com_time1;
if drug_name="&biologics.";
run;
%mend;
%drug(etan, Etanercept);
%drug(ada, Adalimumab);
%drug(tocil, Tocilizumab);
%drug(abata , Abatacept);

/*before or after biologics*/
%macro drug(bio, biologics);
proc freq data= jia_inc_all_com_time_&bio.;
table com_time/list missprint;
run;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil); 
