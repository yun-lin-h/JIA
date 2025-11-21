/***JIA prevalence***/
/*Prevalence-1: calculate population size*/

/*<16 y/o population size*/
%macro pop;
%do i=100 %to 108;
data temp_jia. pop_first&i.; 
set temp. pop_first&i.; 
if enrol_age<16;
run;
%end;
%mend pop;
%pop;

%macro pop;
%do i=100 %to 108;
data temp_jia. pop_last&i.; 
set temp. pop_last&i.; 
if enrol_age<16;
run;
%end;
%mend pop;
%pop;

/*enrollment*/
data temp_jia. enrol100_108_jia; 
set temp_jia. pop_first100 - temp_jia. pop_first108; 
run;

/*population size*/
proc freq data= temp_jia. enrol100_108_jia;
tables enrol_yr;
run;

/*Prevalence-2: calculate case numbers*/
/*exclude same diagnosis*/
proc sort data= jia. jia_opdte_all out= jia_opdte_pre nodupkey; 
by ID BIRTH_YM FUNC_DATE ICD9CM_1-ICD9CM_3;
run;

/*change func_date to func_sas*/
data jia_opdte_pre;
set jia_opdte_pre;
func_sas= mdy(substr(FUNC_DATE, 5, 2), substr(FUNC_DATE, 7, 2), substr(FUNC_DATE, 1, 4));
format func_sas yymmdd10.;
run;

/*use lag2*/
proc sort data= jia_opdte_pre;
by ID BIRTH_YM FUNC_DATE;
run;

/*lag2*/
data jia_opdte_pre;
set jia_opdte_pre;
by ID BIRTH_YM;
func_sas_lag2= lag2(func_sas);
format func_sas_lag2 yymmdd10.;
if first. ID then no= 1;
if 0<no<=2 then func_sas_lag2=.;
no= no+1;
retain no;
drop no;
run;

/*interval*/
data jia_opdte_pre;
set jia_opdte_pre;
interval= func_sas - func_sas_lag2;
if interval > 365 or interval=. then delete;
if interval<= 365 then index_opdte= func_sas_lag2;
format index_opdte yymmdd10.;
run;

/*first index date*/
proc sort data= jia_opdte_pre out= jia_opdte_pre (keep= ID ID_S BIRTH_YM index_opdte);
by ID BIRTH_YM index_opdte;
run;

proc sort data= jia_opdte_pre nodupkey;
by ID BIRTH_YM;
run;

/*exclude same diagnosis*/
proc sort data= jia. jia_ipdte_all out= jia_ipdte_pre nodupkey; 
by ID BIRTH_YM R_IN_SAS_DATE R_OUT_SAS_DATE ICD9CM_1- ICD9CM_5;
run;

/*change R_IN_SAS_DATE to index_ipdte*/
data jia_ipdte_pre;
set jia_ipdte_pre;
index_ipdte=R_IN_SAS_DATE;
format index_ipdte yymmdd10.;
run;

/*first index date*/
proc sort data= jia_ipdte_pre out= jia_ipdte_pre (keep= ID ID_S BIRTH_YM index_ipdte birth);
by ID BIRTH_YM index_ipdte;
run;

proc sort data= jia_ipdte_pre nodupkey;
by ID BIRTH_YM;
run;

/*incorporate opdte and ipdte*/
data jia_opdte_ipdte_pre;
length BIRTH_YM $6.;
set jia_opdte_pre jia_ipdte_pre;
if index_opdte^=" " then index_date= index_opdte;
else if index_ipdte^=" " then index_date= index_ipdte;
format index_date yymmdd10.;
run;
proc sort data= jia_opdte_ipdte_pre;
by ID BIRTH_YM index_date; 
run;
proc sort data= jia_opdte_ipdte_pre out= jia_opdte_ipdte_pre_id nodupkey;
by ID BIRTH_YM;
run;

/*ID_BIRTHDAY*/
proc sql;
create table jia_opdte_ipdte_pre_id as
select a. *, b. ID_BIRTHDAY
from jia_opdte_ipdte_pre_id as a
left join raw_new. enroll_99_109 as b  
on a. ID=b. ID;
quit;

data jia_opdte_ipdte_pre_id;
set jia_opdte_ipdte_pre_id;
if ID_BIRTHDAY=" " then delete;
run;

/*index date<16 y/o*/
data jia_opdte_ipdte_pre_id;
set jia_opdte_ipdte_pre_id;
birth=mdy(substr(ID_BIRTHDAY, 5, 2), substr(ID_BIRTHDAY, 7, 2), substr(ID_BIRTHDAY, 1, 4));
format birth yymmdd10.;
a=(index_date-birth)/365.25;
age=int(a);
drop a;
if age<16;
run;

proc sort data=jia_opdte_ipdte_pre_id out=jia. jia_opdte_ipdte_pre_id nodupkey;
by ID;
run;

/*exclude 2012-2019 w/o enrollment records*/
proc sql;
create table jia. jia_opdte_ipdte_pre_id as
select a. *
from jia. jia_opdte_ipdte_pre_id  as a 
inner join temp. enrol101_108_all_first as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*>14 days NSAID after index date*/
/*opdte, ipdte*/
data jia_opdte_pre_nsaid;
set jia. jia_opdte_ipdte_pre_id;
if index_opdte^=.;
run;
data jia_ipdte_pre_nsaid;
set jia. jia_opdte_ipdte_pre_id;
if index_ipdte^=.;
run;

/*opdte*/
proc sql;
create table jia_opdte_pre_nsaid as
select a. *, b. birth, b. index_date, b. age
from jia. jia_opdte_all as a
inner join jia_opdte_pre_nsaid as b 
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*opdte, opdto*/
%macro jia_opdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table jia_opdteto_pre_nsaid_&ym. as
select a. *, b. ID, b. birth, b. index_date, b. age, b. ID_S, b. FUNC_DATE, b. TREAT_END_DATE, b. BIRTH_YM
from temp. jia_opdto_all_nsaid_&ym._10 as a
inner join jia_opdte_pre_nsaid as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_opdteto;

/*define treat end date*/
%macro jia_opdteto_func;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_opdteto_pre_nsaid_&ym.;
set jia_opdteto_pre_nsaid_&ym.;
if CASE_TYPE in ("08", "E3") and TREAT_END_DATE^=. then func_date_n=mdy(substr(treat_end_date, 5, 2), substr(treat_end_date, 7, 2), substr(treat_end_date, 1, 4));
else func_date_n=mdy(substr(func_date, 5, 2), substr(func_date, 7, 2), substr(func_date, 1, 4));
format func_date_n yymmdd10.;
run;
%end;
%end;
%mend;
%jia_opdteto_func;

/*index date within a year*/
%macro jia_opdteto_nsaid;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_opdteto_pre_nsaid_&ym.;
set jia_opdteto_pre_nsaid_&ym.;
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
data jia_opdteto_pre_nsaid_&ym.;
set jia_opdteto_pre_nsaid_&ym.;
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
data jia_opdteto_pre_nsaid_drug_&year;
set jia_opdteto_pre_nsaid_&year.01 - jia_opdteto_pre_nsaid_&year.12;
drop DRUG_USE DRUG_FRE;
run;
%end;
%mend;
%jia_opdteto_year;

/*opdteto*/
data temp. jia_opdteto_pre_nsaid_all_drug;
set jia_opdteto_pre_nsaid_drug_100 - jia_opdteto_pre_nsaid_drug_109;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO DRUG_NO ATC_CODE ID birth index_date age ID_S FUNC_DATE DRUG_DAY end_sas BIRTH_YM func_date_n;
run;

/*ipdte*/
proc sql;
create table jia_ipdte_pre_nsaid as
select a. *, b. birth, b. index_date, b. age
from jia. jia_ipdte_all as a
inner join jia_ipdte_pre_nsaid as b 
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

/*ipdte, ipdto*/
%macro jia_ipdteto;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
proc sql;
create table jia_ipdteto_pre_nsaid_&ym. as
select a. *, b. ID, b. birth, b. index_date, b. age, b. ID_S, b. R_IN_SAS_DATE, b. BIRTH_YM
from temp. jia_ipdto_all_nsaid_&ym. as a
inner join jia_ipdte_pre_nsaid as b
on a. FEE_YM= b. FEE_YM and a. APPL_TYPE= b. APPL_TYPE and a. HOSP_ID= b. HOSP_ID and a. APPL_DATE= b. APPL_DATE and a. CASE_TYPE= b. CASE_TYPE and a. SEQ_NO= b. SEQ_NO;
quit;
%end;
%end;
%mend;
%jia_ipdteto;

/*index date within a year*/
%macro jia_ipdteto_nsaid;
%do year= 100 %to 109;
%do ym=&year.01 %to &year.12;
data jia_ipdteto_pre_nsaid_&ym.;
set jia_ipdteto_pre_nsaid_&ym.;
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
data jia_ipdteto_pre_nsaid_&ym.;
set jia_ipdteto_pre_nsaid_&ym.;
if DRUG_FRE in: ("QD") or DRUG_FRE= "QN" or DRUG_FRE= "HS" then time=1;
else if DRUG_FRE in: ("BID") or DRUG_FRE in: ("Q12H") then time=2;
else if DRUG_FRE in: ("TID") or DRUG_FRE in: ("Q8H") then time=3;
else if DRUG_FRE in: ("QID") or DRUG_FRE in: ("Q6H") then time=4;
else if DRUG_FRE in: ("Q4H") then time=6;
run;
data jia_ipdteto_pre_nsaid_&ym.;
set jia_ipdteto_pre_nsaid_&ym.;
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
data jia_ipdteto_pre_nsaid_&ym.;
set jia_ipdteto_pre_nsaid_&ym.;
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
data jia_ipdteto_pre_nsaid_&year;
set jia_ipdteto_pre_nsaid_&year.01 - jia_ipdteto_pre_nsaid_&year.12;
run;
%end;
%mend;
%jia_opdteto_year;

/*ipdteto*/
data temp. jia_ipdteto_pre_nsaid_all_drug;
length DRUG_FRE $36.;
set jia_ipdteto_pre_nsaid_100 -  jia_ipdteto_pre_nsaid_109;
keep FEE_YM APPL_TYPE HOSP_ID APPL_DATE CASE_TYPE SEQ_NO ORDER_CODE DRUG_FRE ORDER_Q ATC_CODE ID birth index_date age ID_S R_IN_SAS_DATE time drug_day drug_end BIRTH_YM;
run;

/*opdteto*/
data jia_opdteto_pre_nsaid_1;
set temp. jia_opdteto_pre_nsaid_all_drug;
keep ID index_date func_date_n drug_day end_sas BIRTH_YM;
rename func_date_n= drug_start;
rename end_sas= drug_end;
run;

/*ipdteto*/
data jia_ipdteto_pre_nsaid_1;
set temp. jia_ipdteto_pre_nsaid_all_drug;
keep ID index_date R_IN_SAS_DATE drug_day drug_end BIRTH_YM;
rename R_IN_SAS_DATE= drug_start;
run;

/*incorporate OPD and IPD*/
data jia_opd_ipd_pre_nsaid;
set jia_opdteto_pre_nsaid_1 jia_ipdteto_pre_nsaid_1;
run;

/*exclude same data*/
proc sort data= jia_opd_ipd_pre_nsaid nodupkey;
by ID BIRTH_YM index_date drug_start drug_day drug_end;
run;

/*drug start and end day*/
%macro del_short(no);
data jia_opd_ipd_pre_nsaid; 
set jia_opd_ipd_pre_nsaid;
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

data jia_opd_ipd_pre_nsaid; 
set jia_opd_ipd_pre_nsaid;
if (drug_start_lag&no.=<drug_start<=drug_end_lag&no.) and (drug_start_lag&no.=<drug_end<=drug_end_lag&no.) then delete;
drop drug_start_lag&no. drug_end_lag&no.;
run;
%mend;
%del_short(1);
%del_short(2);
%del_short(3);
%del_short(4);

data jia_opd_ipd_pre_nsaid_lag; 
set jia_opd_ipd_pre_nsaid;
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

data jia_opd_ipd_pre_nsaid_lag2; 
set jia_opd_ipd_pre_nsaid_lag;
if drug_start<=NSAID_drug_start_lag then drug_start= NSAID_drug_start_lag;
keep ID BIRTH_YM index_date drug_start drug_end;
run;

/*grace period*/
data jia_opd_ipd_pre_nsaid_lag3; 
set jia_opd_ipd_pre_nsaid_lag2;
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

data jia_opd_ipd_pre_nsaid_lag_diff; 
set jia_opd_ipd_pre_nsaid_lag3;
diff=drug_start - NSAID_drug_end_lag;
drop NSAID_drug_start_lag NSAID_drug_end_lag;
run;

data jia_pre_nsaid_retain;
set jia_opd_ipd_pre_nsaid_lag_diff;
retain n; 
by ID drug_start drug_end;
if first. ID then n=1;
if diff<=1 then n=n;
if diff>1 then n=n+1;
run;

proc sql;
create table temp. jia_pre_nsaid_duration as
select ID, n, MIN(drug_start) as start format= yymmdd10., MAX(drug_end) as end format= yymmdd10.
from jia_pre_nsaid_retain
group by ID, n 
order by ID, n;
quit;

/*index date*/
proc sort data= jia_pre_nsaid_retain out= jia_pre_nsaid_retain_id nodupkey;
by ID BIRTH_YM;
run;
proc sql;
create table jia_pre_nsaid_duration as
select a. *, b. index_date
from temp. jia_pre_nsaid_duration as a
left join jia_pre_nsaid_retain_id as b
on a. ID= b. ID;
quit;

/*exclude NSAID<14 days*/
data jia. jia_pre_nsaid_duration;
set jia_pre_nsaid_duration;
nsaid_duration= end - start +1;
if nsaid_duration>= 14;
run;

/*number*/
proc sort data= jia. jia_pre_nsaid_duration out= jia. jia_pre_nsaid_duration_id nodupkey;
by ID;
run;

/*2011-2020 prevalent cohort*/
proc sql;
create table temp. jia_pre_2011_2020 as
select a. *
from jia. jia_opdte_ipdte_pre_id as a
inner join jia. jia_pre_nsaid_duration_id as b
on a. ID= b. ID;
quit;

/*Incidence-1:  calculate population size*/
/*cases*/
%macro jia_inc_pop;
%do year=2010 %to 2020;
data jia_inc_&year.;
set temp. jia_pre_2011_2020;
jia_yr= year(index_date);
if jia_yr="&year.";
keep ID ID_S index_date birth jia_yr BIRTH_YM;
run;
%end;
%mend;
%jia_inc_pop;

/*2011 prevalence*/
data pre_jia_2011;
set jia_inc_2010 jia_inc_2011;
run;

proc sort data= pre_jia_2011;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2011;
set pre_jia_2011;
by ID BIRTH_YM;
if last. ID;
run;

/*age*/
data test_pre_jia_2011;
set pre_jia_2011;
birth_yr=year(birth);
enrol_age= 2011-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2011;
set test_pre_jia_2011;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2012 prevalence*/
data pre_jia_2012;
set test_pre_jia_2011 jia_inc_2012;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2012;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2012;
set pre_jia_2012;
by ID;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2012 as
select a. *
from pre_jia_2012 as a 
left join temp. death_sort_2011 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2012;
set pre_jia_2012;
birth_yr=year(birth);
enrol_age= 2012-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2012;
set test_pre_jia_2012;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2013 prevalence*/
data pre_jia_2013;
set test_pre_jia_2012 jia_inc_2013;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2013;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2013;
set pre_jia_2013;
by ID;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2013 as
select a. *
from pre_jia_2013 as a 
left join temp. death_sort_2012 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2013;
set pre_jia_2013;
birth_yr=year(birth);
enrol_age= 2013-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2013;
set test_pre_jia_2013;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2014 prevalence*/
data pre_jia_2014;
set test_pre_jia_2013 jia_inc_2014;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2014;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2014;
set pre_jia_2014;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2014 as
select a. *
from pre_jia_2014 as a 
left join temp. death_sort_2013 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2014;
set pre_jia_2014;
birth_yr=year(birth);
enrol_age= 2014-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2014;
set test_pre_jia_2014;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2015 prevalence*/
data pre_jia_2015;
set test_pre_jia_2014 jia_inc_2015;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2015;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2015;
set pre_jia_2015;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2015 as
select a. *
from pre_jia_2015 as a 
left join temp. death_sort_2014 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2015;
set pre_jia_2015;
birth_yr=year(birth);
enrol_age= 2015-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2015;
set test_pre_jia_2015;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2016 prevalence*/
data pre_jia_2016;
set test_pre_jia_2015 jia_inc_2016;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2016;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2016;
set pre_jia_2016;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2016 as
select a. *
from pre_jia_2016 as a 
left join temp. death_sort_2015 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2016;
set pre_jia_2016;
birth_yr=year(birth);
enrol_age= 2016-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2016;
set test_pre_jia_2016;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2017 prevalence*/
data pre_jia_2017;
set test_pre_jia_2016 jia_inc_2017;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2017;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2017;
set pre_jia_2017;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2017 as
select a. *
from pre_jia_2017 as a 
left join temp. death_sort_2016 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2017;
set pre_jia_2017;
birth_yr=year(birth);
enrol_age= 2017-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2017;
set test_pre_jia_2017;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2018 prevalence*/
data pre_jia_2018;
set test_pre_jia_2017 jia_inc_2018;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2018;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2018;
set pre_jia_2018;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2018 as
select a. *
from pre_jia_2018 as a 
left join temp. death_sort_2017 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2018;
set pre_jia_2018;
birth_yr=year(birth);
enrol_age= 2018-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2018;
set test_pre_jia_2018;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*2019 prevalence*/
data pre_jia_2019;
set test_pre_jia_2018 jia_inc_2019;
keep ID ID_S index_date jia_yr birth BIRTH_YM;
run;

proc sort data= pre_jia_2019;
by ID BIRTH_YM jia_yr;
run;

data pre_jia_2019;
set pre_jia_2019;
by ID BIRTH_YM;
if last. ID;
run;

/*death*/
proc sql;
create table pre_jia_2019 as
select a. *
from pre_jia_2019 as a 
left join temp. death_sort_2018 as b  
on a. ID=b. ID
where b. ID is null;
quit;

/*age*/
data test_pre_jia_2019;
set pre_jia_2019;
birth_yr=year(birth);
enrol_age= 2019-birth_yr-1;
run;

/*age_group*/
data test_pre_jia_2019;
set test_pre_jia_2019;
if 0<=enrol_age<2 then age_group=1;
else if 2<=enrol_age<6 then age_group=2;
else if 6<=enrol_age<12 then age_group=3;
else if 12<=enrol_age<16 then age_group=4;
else delete;
run;

/*case numbers, age group*/
%macro jia_pre;
%do yr=2011 %to 2019;
data temp. test_pre_jia_&yr;
set test_pre_jia_&yr;
run;

proc freq data= temp. test_pre_jia_&yr.;
tables age_group/list missprint;
run;
%end;
%mend;
%jia_pre;

/***JIA incidence***/

/*Incidence-1: calculate population size*/
/*cases*/
%macro jia_inc_pop;
%do year=2011 %to 2019;
data jia_inc_&year.;
set jia. jia_opdte_ipdte_all_inc;
inc_year= year(index_date);
if inc_year="&year.";
run;
%end;
%mend;
%jia_inc_pop;

/*accumulate*/
%macro jia_inc_pop (year, yr);
data jia_inc_&yr.;
set jia_inc_&year. jia_inc_&yr.;
run;
%mend;
%jia_inc_pop(2010, 2011);
%jia_inc_pop(2011, 2012);
%jia_inc_pop(2012, 2013);
%jia_inc_pop(2013, 2014);
%jia_inc_pop(2014, 2015);
%jia_inc_pop(2015, 2016);
%jia_inc_pop(2016, 2017);
%jia_inc_pop(2017, 2018);
%jia_inc_pop(2018, 2019);
%jia_inc_pop(2019, 2020);

/*temp. pop_first&i. from Prevalence-1*/
%macro jia_inc_pop (i, yr, year);
proc sql;
create table test_inc_jia_&year. as
select a. *
from temp_jia. pop_first&i. as a
left join jia_inc_&yr. as b
on a. ID= b. ID
where b. ID is null;
quit;
%mend;
%jia_inc_pop(100, 2010, 2011);
%jia_inc_pop(101, 2011, 2012);
%jia_inc_pop(102, 2012, 2013);
%jia_inc_pop(103, 2013, 2014);
%jia_inc_pop(104, 2014, 2015);
%jia_inc_pop(105, 2015, 2016);
%jia_inc_pop(106, 2016, 2017);
%jia_inc_pop(107, 2017, 2018);
%jia_inc_pop(108, 2018, 2019);

/*Incidence-2: calculate case numbers*/
/*birth、ID_S*/
proc sql;
create table jia_inc as
select a. *, b. birth, b. ID_S
from jia. jia_opdte_ipdte_all_inc as a
inner join jia. jia_opdte_ipdte_all_age as b
on a. ID= b. ID;
quit;

/*new cases*/
%macro jia_inc;
%do year= 2012 %to 2019;
data jia_inc_case_&year.;
set jia_inc;
inc_year= year(index_date);
birth_year=year(birth);
age_inc=inc_year-birth_year-1;
if age_inc<0 then age_inc=0;
if inc_year="&year.";
run;

/*age group*/
data jia_inc_case_&year.;
set jia_inc_case_&year.;
if 0<=age_inc<2 then age_group=1;
else if 2<=age_inc<6 then age_group=2;
else if 6<=age_inc<12 then age_group=3;
else if 12<=age_inc<16 then age_group=4;
else delete;
run;
%end;
%mend;
%jia_inc;

/*case numbers, age group*/
%macro jia_inc;
%do year= 2012 %to 2019;
proc freq data= jia_inc_case_&year.;
tables age_group/list missprint;
run;
%end;
%mend;
%jia_inc;

/*Incidence-3: calculate person years*/
data temp. last_jia;
set temp. end101_108;
if enrol_age<16;
run;

proc sort data=temp. last_jia; 
by ID enrol_ym; 
run;

data temp. last_jia; 
set temp. last_jia; 
by ID; 
if last. ID;
run;

data temp. first_jia;
set temp. first;
if enrol_age<16;
run;

/*incident cohort or non-incident cohort*/
proc sql;
create table temp. jia_person_year as
select a.*, b. enrol_ym as end_ym, case when c. index_date ne . then 1 else 0 end as jia, c. index_date, b. prem_ym as end_prem_ym
from temp. first_jia as a 
left join temp. last_jia as b 
on a. ID= b. ID
left join jia. jia_opdte_ipdte_all_inc as c 
on a. ID= c. ID;
quit;

/*death date*/
data temp. jia_person_year;
set temp. jia_person_year;
birth_ym=substr(ID_BIRTHDAY, 1, 6);
run;

proc sql;
create table temp. jia_person_year as
select a.*, b. D_DATE
from temp. jia_person_year as a
left join temp. death100_109 as b
on a. ID= b. ID and a. BIRTH_YM= b. BIRTH_YM;
quit;

data temp. jia_person_year;
set temp. jia_person_year;
d_date_sas= mdy(substr(D_DATE, 5, 2), substr(D_DATE, 7, 2), substr(D_DATE, 1, 4));
if d_date_sas=. then end_fu="20191231";
else if d_date_sas>'31dec2019'd then end_fu="20191231";
else if d_date_sas<='31dec2019'd then end_fu=D_DATE;
end_fu_sas= mdy(substr(end_fu, 5, 2), substr(end_fu, 7, 2), substr(end_fu, 1, 4));
format end_fu_sas d_date_sas yymmdd10.;
run;

/*incident cohort: index_date- maximum(start date of enrollment or 2012/01/01)*/
/*not in incident cohort: min(end date of enrollment or 2019/12/31) - max(start date of enrollment or 2012/01/01)*/
data output. jia_person_year; 
set temp. jia_person_year;
if jia=1 then do;
py=(index_date-enrol_ym)/365.25;
end;
else if jia=0 then do;
py=(end_fu_sas-enrol_ym)/365.25;
end;
if py<0 then py=.;
run;

proc tabulate data=output. jia_person_year missing; 
var py; 
table ALL, py*(sum); run;

/***JIA patient characterisitics***/
/*Incident cohort*/
/*opdte*/
proc sql;
create table temp. jia_inc_opd_cohort as
select a.*, b. index_date
from jia. jia_opdte_all as a
inner join jia. jia_opdte_ipdte_all_inc as b
on a. ID= b. ID;
quit;

data jia_inc_opd_cohort;
set temp. jia_inc_opd_cohort;
keep ID FUNC_DATE index_date ID_S FUNC_TYPE CITY HOSP_ID BIRTH_YM;
run;

/*birthday, age*/
proc sql;
create table jia_inc_opd_cohort as
select a.*, b. birth, b. age
from jia_inc_opd_cohort as a
inner join jia. jia_opdte_ipdte_all_age as b
on a. ID= b. ID and a. BIRTH_YM=b. BIRTH_YM;
quit;

/*ipdte*/
proc sql;
create table temp. jia_inc_ipd_cohort as
select a.*, b. index_date
from jia. jia_ipdte_all as a
inner join jia. jia_opdte_ipdte_all_inc as b
on a. ID= b. ID;
quit;

data jia_inc_ipd_cohort;
set temp. jia_inc_ipd_cohort;
keep ID R_IN_SAS_DATE index_date ID_S FUNC_TYPE CITY HOSP_ID BIRTH_YM;
run;

/*birthday, age*/
proc sql;
create table jia_inc_ipd_cohort as
select a.*, b. birth, b. age
from jia_inc_ipd_cohort as a
inner join jia. jia_opdte_ipdte_all_age as b
on a. ID= b. ID and a. BIRTH_YM=b. BIRTH_YM;
quit;

/*opd, ipd*/
data jia_inc_cohort;
set jia_inc_ipd_cohort jia_inc_opd_cohort;
func_sas= mdy(substr(FUNC_DATE, 5, 2), substr(FUNC_DATE, 7, 2), substr(FUNC_DATE, 1, 4));
if R_IN_SAS_DATE^=" " then diag_date= R_IN_SAS_DATE;
else if func_sas^=" " then diag_date= func_sas;
format func_sas diag_date yymmdd10.;
drop R_IN_SAS_DATE FUNC_DATE func_sas;
run;

/*index*/
data jia_inc_cohort_id;
set jia_inc_cohort;
if index_date= diag_date;
run;

proc sort data= jia_inc_cohort_id nodupkey;
by ID BIRTH_YM;
run;

/*age*/
proc univariate data= jia_inc_cohort_id;
var age;
run;

/*age group*/
data jia_inc_cohort_id;
set jia_inc_cohort_id;
if 0<=age<2 then age_group=1;
else if 2<=age<6 then age_group=2;
else if 6<=age<12 then age_group=3;
else if 12<=age<16 then age_group=4;
run;

proc freq data= jia_inc_cohort_id;
tables age_group/list missprint;
run;

/*sex*/
proc freq data= jia_inc_cohort_id;
tables ID_S/list missprint;
run;

/*location*/
data jia_inc_cohort_id;
set jia_inc_cohort_id;
IF CITY in: ('44', '90', '91', '4322', '4611', '4616') THEN AREA=4; /*Offshore islands*/
ELSE IF CITY in: ('01', '11', '12', '31', '32', '33', '34') THEN AREA=0; /*Northern*/
ELSE IF CITY in: ('03', '35', '37', '38', '39', '17', '36') THEN AREA=1; /*Central*/
ELSE IF CITY in: ('05', '07', '22', '40', '43', '02', '21', '41', '42') THEN AREA=2; /*Southern*/
ELSE IF CITY in: ('45', '46') THEN AREA=3; /*Eastern*/
run;

proc freq data= jia_inc_cohort_id;
tables AREA/list missprint;
run;

/*department*/
proc freq data= jia_inc_cohort_id;
tables FUNC_TYPE/list missprint;
run;  

data jia_inc_cohort_id;
set jia_inc_cohort_id;
if FUNC_TYPE="04" then department="小兒科";
else if FUNC_TYPE="11" then department="皮膚科";
else if FUNC_TYPE="AE" then department="風免科";
else if FUNC_TYPE="06" then department="骨科";
else if FUNC_TYPE="14" then department="復健科";
else if FUNC_TYPE="02" then department="內科";
else department="其他科別";
run;

proc freq data= jia_inc_cohort_id;
tables department/list missprint;
run;

/*level*/
PROC SQL;
     CREATE TABLE jia_inc_cohort_id_1 AS
	 SELECT a.*, b.HOSP_Level, b.YEAR 
	 FROM jia_inc_cohort_id a
	 inner JOIN TEMPR.HOSP_LEVEL_AREA b
	 ON a.HOSP_ID=b.HOSP_ID ;
QUIT;

DATA jia_inc_cohort_id_2;
     SET jia_inc_cohort_id_1;
	 INDEX_YEAR=YEAR(INDEX_DATE);
	 TIME_INTERVAL=ABS(YEAR-INDEX_YEAR);	 
PROC SORT; BY ID birth TIME_INTERVAL; RUN;
PROC SORT NODUPKEY;BY ID birth;
RUN;

PROC SQL;
     CREATE TABLE jia_inc_cohort_id_3 AS
	 SELECT a.*, b.HOSP_Level
	 FROM jia_inc_cohort_id a
	 LEFT JOIN jia_inc_cohort_id_2 b
	 ON a.ID=b.ID & a.birth=b.birth;
QUIT;

DATA jia_inc_cohort_id_hosp;
SET jia_inc_cohort_id_3;
	 IF HOSP_Level= . THEN HOSP_Level=4;
	 KEEP ID birth  HOSP_Level ;
PROC SORT  NODUPKEY; BY ID birth; RUN;

PROC FREQ DATA=jia_inc_cohort_id_hosp; TABLE HOSP_Level/MISSING; RUN;

data temp. jia_inc_cohort_id;
set jia_inc_cohort_id;
run;
