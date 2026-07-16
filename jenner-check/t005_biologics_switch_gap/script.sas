/* Adapted from 05_JIA_KM plot_duration.sas (yun-lin-h/JIA), the biologics
   switch/gap categorization step used before duration analysis. The
   original reads temp2. jia_inc_bio, a per-episode biologics-treatment
   extract (ID, BIRTH_YM, drug_name, start/end dates) built earlier in the
   pipeline from Taiwan NHIRD claims. Here that extract is replaced by a
   small inline sample of biologic treatment episodes with the same
   columns, so the lag()/retain switch-detection and gap-detection logic
   (and the final PROC FREQ tabulation) below run unmodified. */

data jia_inc_bio;
  length ID $10. BIRTH_YM $6. drug_name $20.;
  input ID $ BIRTH_YM $ drug_name $ start :yymmdd10. end :yymmdd10.;
  format start end yymmdd10.;
  datalines;
P001 200501 Etanercept 2013-01-10 2013-06-10
P001 200501 Etanercept 2013-06-15 2013-12-15
P001 200501 Adalimumab 2014-06-01 2014-12-01
P002 200812 Tocilizumab 2013-02-01 2013-08-01
P002 200812 Tocilizumab 2013-08-05 2014-02-05
P003 201001 Abatacept 2014-03-01 2014-09-01
P003 201001 Abatacept 2015-03-01 2015-09-01
;
run;

proc sort data= jia_inc_bio;
by ID start end;
run;

proc sort data= jia_inc_bio out= jia_inc_bio_id nodupkey;
by ID BIRTH_YM;
run;

/*lag*/
data jia_inc_bio_lag;
set jia_inc_bio;
by ID BIRTH_YM;
lag_drug_name=lag(drug_name);
lag_end=lag(end);
format lag_end yymmdd10.;
if first. ID then lag_end=.;
if first. ID then lag_drug_name=" ";
run;

/*switch*/
data jia_inc_bio_lag;
set jia_inc_bio_lag;
if drug_name= lag_drug_name then switch=0;
else if lag_drug_name=" " then switch=0;
else if drug_name^= lag_drug_name then switch=1;
run;

data jia_inc_bio_lag;
set jia_inc_bio_lag;
retain switch_add;
by ID BIRTH_YM;
if first. ID then switch_add= 0;
switch_add= switch + switch_add;
run;

/*gap*/
data jia_inc_bio_lag;
set jia_inc_bio_lag;
gap= start - lag_end;
if gap<= 60  then gap_no=0;
else if gap> 60 then gap_no=1;
run;

/*gap_no*/
data jia_inc_bio_lag;
set jia_inc_bio_lag;
retain gap_add;
by ID BIRTH_YM;
if first. ID then gap_add= 0;
gap_add= gap_no + gap_add;
run;

/*switch or gap>60*/
data jia_inc_bio_lag_1;
set jia_inc_bio_lag;
if switch>0 or gap_no>0;
run;

proc sort data= jia_inc_bio_lag_1 out=jia_inc_bio_lag_2 nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_lag_3;
length cat $20.;
set jia_inc_bio_lag_2;
if switch=1 and gap_no=1 then cat="more60_restart_other";
else if switch=1 and gap_no=0 then cat="less60_switch";
else if switch=0 and gap_no=1 then cat="more60_restart_same";
run;

proc freq data= jia_inc_bio_lag_3;
table cat/list missprint;
run;

proc print data= jia_inc_bio_lag;
run;
