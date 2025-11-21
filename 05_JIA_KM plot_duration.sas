proc sort data= temp2. jia_inc_bio;
by ID start end;
run;

proc sort data= temp2. jia_inc_bio out= jia_inc_bio_id nodupkey;
by ID BIRTH_YM;
run;

/*lag*/
data jia_inc_bio_lag;
set temp2. jia_inc_bio;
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

/*exclude switch, gap>60*/
proc sql;
create table jia_inc_bio_lag_4 as
select a. *
from jia_inc_bio_lag as a
left join jia_inc_bio_lag_3 as b
on a. ID= b. ID
where b. ID is null;
quit;

proc sort data= jia_inc_bio_lag_4;
by ID BIRTH_YM start end;
run;

data jia_inc_bio_lag_4_last;
set jia_inc_bio_lag_4;
by ID BIRTH_YM;
if last. ID;
run;

/*biologics*/
data jia_inc_bio_lag_4_last;
length one_bio $20.;
set jia_inc_bio_lag_4_last;
last_to_end= end_fu - end;
if gap_add=0 and last_to_end<=60 then one_bio="less60_no_switch";
else if gap_add=0 and last_to_end>60 then one_bio="more60_dc";
run;

proc freq data= jia_inc_bio_lag_4_last;
table one_bio/list missprint;
run;

proc sql;
create table jia_inc_bio_lag_cat as
select a. *, b. cat
from jia_inc_bio_lag as a
left join jia_inc_bio_lag_3 as b
on a. ID= b. ID;
quit;

proc sql;
create table jia_inc_bio_lag_cat as
select a. *, b. one_bio
from jia_inc_bio_lag_cat as a
left join jia_inc_bio_lag_4_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_lag_cat;
length index_cat $20.;
set jia_inc_bio_lag_cat;
if cat^=" " then index_cat= cat;
else if one_bio^=" " then index_cat= one_bio;
drop cat one_bio;
run;

proc sort data=jia_inc_bio_lag_cat;
by ID BIRTH_YM start end;
run;

/*continuous use*/
/*less60, no switch*/
data jia_inc_bio_lag_no_switch;
set jia_inc_bio_lag_cat;
if index_cat="less60_no_switch";
run;

proc sort data= jia_inc_bio_lag_no_switch out=jia_inc_bio_lag_no_switch_id nodupkey;
by ID BIRTH_YM;
run;

proc freq data= jia_inc_bio_lag_no_switch_id;
table drug_name/list missprint;
run;

/*less60, switch*/
data jia_inc_bio_lag_switch;
set jia_inc_bio_lag_cat;
if index_cat="less60_switch";
run;

data jia_inc_bio_lag_switch_1;
set jia_inc_bio_lag_switch;
if switch=1;
run;

proc sort data= jia_inc_bio_lag_switch_1 out=jia_inc_bio_lag_switch_1_id nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_lag_switch_1_id;
set jia_inc_bio_lag_switch_1_id;
pattern= compress(lag_drug_name||drug_name);
run;

proc freq data= jia_inc_bio_lag_switch_1_id;
table pattern/list missprint;
run;

/*interval of switch*/
data jia_inc_bio_lag_switch_1_id;
set jia_inc_bio_lag_switch_1_id;
switch_interval= start - lag_end;
if switch_interval<=14 then switch_gp=1;
else if 14<switch_interval<=30 then switch_gp=2;
else if 30<switch_interval<=60 then switch_gp=3;
run;

proc freq data= jia_inc_bio_lag_switch_1_id;
table switch_gp*lag_drug_name;
run;

/*Restart*/
/*dc>60 days and restart*/
data jia_inc_bio_lag_restart;
set jia_inc_bio_lag_cat;
if index_cat="more60_restart_same" or index_cat="more60_restart_other";
run;

data jia_inc_bio_lag_restart_1;
set jia_inc_bio_lag_restart;
if gap_no=1;
run;

proc sort data= jia_inc_bio_lag_restart_1 out=jia_inc_bio_lag_restart_1_id nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_lag_restart_1_id;
set jia_inc_bio_lag_restart_1_id;
pattern= compress(lag_drug_name||drug_name);
run;

proc freq data= jia_inc_bio_lag_restart_1_id;
table pattern/list missprint;
run;

%include "/*KM plot macro*/";  

/*KM plot of time from discontinuation to restart (all biologics)*/
/*gap>60, restart*/
data jia_inc_bio_lag_restart_1_id;
set jia_inc_bio_lag_restart_1_id;
restart_interval=start-(lag_end+60);
restart=1;
run;

/*gap>60, dc*/
data jia_inc_bio_lag_cat_dc;
set jia_inc_bio_lag_cat;
if index_cat="more60_dc";
run;

data jia_inc_bio_lag_cat_dc_last;
set jia_inc_bio_lag_cat_dc;
by ID BIRTH_YM;
if last. ID;
run;

data jia_inc_bio_lag_cat_dc_last;
set jia_inc_bio_lag_cat_dc_last;
restart_interval=end_fu-(end+60);
restart=0;
run;

data jia_dc_to_restart;
set jia_inc_bio_lag_cat_dc_last (keep= index_cat ID start end BIRTH_YM end_fu restart_interval restart) jia_inc_bio_lag_restart_1_id (keep= index_cat ID start end BIRTH_YM end_fu restart_interval restart);
restart_year= restart_interval/365.25;
run;

ods html image_dpi=300;
%ProvideSurvivalMacros
%let tatters= textattrs=(size=12pt weight=bold);
%let TitleText0 = "KM plot of time from discontinuation to restart (by all biologics)";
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

proc lifetest data=jia_dc_to_restart method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1  3  5);
time restart_year*restart(0);
run;

%ProvideSurvivalMacros
proc template;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival / store=sasuser.templat;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival2 / store=sasuser.templat;
run;

/*KM plot of time from initiation to switch (by individual biologics)*/
/*gap<= 60, switch*/
data jia_inc_bio_lag_switch_1_id_1;
set jia_inc_bio_lag_switch_1_id;
switch_date= start;
format switch_date yymmdd10.;
run;

/*gap>60, switch*/
data jia_inc_bio_lag_restart_other;
set jia_inc_bio_lag_restart_1_id;
if index_cat="more60_restart_other";
switch_date= start;
format switch_date yymmdd10.;
run;

/*switch*/
data jia_bio_switch;
set jia_inc_bio_lag_restart_other (keep= index_cat ID start end BIRTH_YM end_fu switch_date switch lag_drug_name) 
jia_inc_bio_lag_switch_1_id_1 (keep= index_cat ID start end BIRTH_YM end_fu switch_date switch lag_drug_name);
run;

proc sql;
create table jia_bio_switch_1 as
select a. start as bio_start, a. end as bio_end, a. index_date, b.*
from jia_inc_bio_lag_cat as a
inner join jia_bio_switch as b
on a. ID= b. ID;
quit;

proc sort data=jia_bio_switch_1 out= jia_bio_switch_2;
by ID BIRTH_YM bio_start bio_end;
run;

proc sort data=jia_bio_switch_2 nodupkey;
by ID BIRTH_YM;
run;

data jia_bio_switch_2;
set jia_bio_switch_2;
switch_interval= switch_date - bio_start;
switch_year= switch_interval/365.25;
run;

/*less60_no_switch*/
data jia_inc_bio_lag_no_switch_less;
set jia_inc_bio_lag_cat;
if index_cat="less60_no_switch";
run;

data jia_inc_bio_lag_no_switch_last;
set jia_inc_bio_lag_no_switch_less;
by ID BIRTH_YM;
if last. ID;
run;

data jia_inc_bio_lag_no_switch_first;
set jia_inc_bio_lag_no_switch_less;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_lag_no_switch_last;
set jia_inc_bio_lag_no_switch_last;
if end>=end_fu then switch_date=end_fu;
else if 0<(end_fu - end) <= 60 then switch_date=end;
format switch_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_lag_no_switch_com as
select a.*, b. switch_date
from jia_inc_bio_lag_no_switch_first as a
inner join jia_inc_bio_lag_no_switch_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_lag_no_switch_com_1;
set jia_inc_bio_lag_no_switch_com;
keep index_cat ID start end BIRTH_YM end_fu switch_date switch drug_name;
run;

data jia_inc_bio_lag_no_switch_com_1;
set jia_inc_bio_lag_no_switch_com_1;
switch_interval= switch_date - start;
switch_year= switch_interval/365.25;
run;

/*gap>60*/
data jia_inc_bio_lag_cat_dc_first;
set jia_inc_bio_lag_cat;
if index_cat="more60_dc";
run;

data jia_inc_bio_lag_cat_dc_first;
set jia_inc_bio_lag_cat_dc_first;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_lag_cat_dc_last;
set jia_inc_bio_lag_cat_dc_last;
switch_date=end;
format switch_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_lag_cat_dc_first_com as
select a.*, b. switch_date
from jia_inc_bio_lag_cat_dc_first as a
inner join jia_inc_bio_lag_cat_dc_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_lag_cat_dc_first_all;
set jia_inc_bio_lag_cat_dc_first_com;
keep index_cat ID start end BIRTH_YM end_fu switch_date switch drug_name;
run;

data jia_inc_bio_lag_cat_dc_first_all;
set jia_inc_bio_lag_cat_dc_first_all;
switch_interval= switch_date - start;
switch_year= switch_interval/365.25;
run;

/*gap>60, same*/
data jia_inc_bio_restart_same;
set jia_inc_bio_lag_cat;
if index_cat="more60_restart_same";
run;

data jia_inc_bio_restart_same_first;
set jia_inc_bio_restart_same;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_restart_dc;
set jia_inc_bio_restart_same;
if gap_no=1;
run;

proc sort data=jia_inc_bio_restart_dc nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_restart_dc;
set jia_inc_bio_restart_dc;
switch_date=lag_end;
format switch_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_restart_same_com as
select a.*, b. switch_date
from jia_inc_bio_restart_same_first as a
inner join jia_inc_bio_restart_dc as b
on a. ID= b. ID;
quit;

data jia_inc_bio_restart_same_all;
set jia_inc_bio_restart_same_com;
keep index_cat ID start end BIRTH_YM end_fu switch_date switch drug_name;
run;

data jia_inc_bio_restart_same_all;
set jia_inc_bio_restart_same_all;
switch_interval= switch_date - start;
switch_year= switch_interval/365.25;
run;

data jia_time_to_switch;
set jia_inc_bio_restart_same_all jia_inc_bio_lag_cat_dc_first_all jia_inc_bio_lag_no_switch_com_1 jia_bio_switch_2;
run;

%macro drug(drug, name);
data jia_time_to_switch_&drug;
set jia_time_to_switch;
if drug_name="&name" or lag_drug_name="&name";
run;
%mend;
%drug(etan, Etanercept);
%drug(ada, Adalimumab);
%drug(toci, Tocilizumab);

ods html image_dpi=300;
%ProvideSurvivalMacros
%let tatters= textattrs=(size=12pt weight=bold);
%let TitleText0 = "KM plot of time from initiation to switch (Etanercept)";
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

proc lifetest data=jia_time_to_switch_etan method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5 6);
time switch_year*switch(0);
run;

%ProvideSurvivalMacros
proc template;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival / store=sasuser.templat;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival2 / store=sasuser.templat;
run;

/*KM plot of time from initiation to discontinuation (by individual biologics, all biologics)*/
/*dc all biologics*/
/*gap>60, dc*/
data jia_inc_bio_dc;
set jia_inc_bio_lag_cat;
if index_cat="more60_dc";
run;

data jia_inc_bio_dc_first;
set jia_inc_bio_dc;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_dc_last;
set jia_inc_bio_dc;
by ID BIRTH_YM;
if last. ID;
run;

data jia_inc_bio_dc_last;
set jia_inc_bio_dc_last;
dc_all_date= end;
dc_index_date= end;
dc_index=1;
dc_all=1;
format dc_all_date dc_index_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_dc_first_com as
select a.*, b. dc_all_date, b. dc_index_date, b. dc_index, b. dc_all
from jia_inc_bio_dc_first as a
inner join jia_inc_bio_dc_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_dc_first_all;
set jia_inc_bio_dc_first_com;
keep index_cat ID start end BIRTH_YM end_fu dc_all_date dc_index_date dc_index dc_all drug_name;
run;

data jia_inc_bio_dc_first_all;
set jia_inc_bio_dc_first_all;
dc_all_interval= dc_all_date - start;
dc_index_interval= dc_index_date - start;
dc_all_year= dc_all_interval/365.25;
dc_index_year= dc_index_interval/365.25;
run;

/*gap>60, restart*/
data jia_inc_bio_restart;
set jia_inc_bio_lag_cat;
if index_cat="more60_restart_same" or  index_cat="more60_restart_other";
run;

data jia_inc_bio_restart_first;
set jia_inc_bio_restart;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_restart_last;
set jia_inc_bio_lag_restart_1_id;
dc_all_date= lag_end;
dc_index_date= lag_end;
dc_index=1;
dc_all=1;
format dc_all_date dc_index_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_restart_first_com as
select a.*, b. dc_all_date, b. dc_index_date, b. dc_index, b. dc_all
from jia_inc_bio_restart_first as a
inner join jia_inc_bio_restart_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_restart_first_all;
set jia_inc_bio_restart_first_com;
keep index_cat ID start end BIRTH_YM end_fu dc_all_date dc_index_date dc_index dc_all drug_name;
run;

data jia_inc_bio_restart_first_all;
set jia_inc_bio_restart_first_all;
dc_all_interval= dc_all_date - start;
dc_index_interval= dc_index_date - start;
dc_all_year= dc_all_interval/365.25;
dc_index_year= dc_index_interval/365.25;
run;

/*gap<=60, no switch*/
data jia_inc_bio_con;
set jia_inc_bio_lag_cat;
if index_cat="less60_no_switch";
run;

data jia_inc_bio_con_first;
set jia_inc_bio_con;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_con_last;
set jia_inc_bio_con;
by ID BIRTH_YM;
if last. ID;
run;

data jia_inc_bio_con_last;
set jia_inc_bio_con_last;
if end>=end_fu then dc_all_date=end_fu;
else if 0<(end_fu - end) <= 60 then dc_all_date=end;
if end>=end_fu then dc_index_date=end_fu;
else if 0<(end_fu - end) <= 60 then dc_index_date=end;
dc_all=0;
dc_index=0;
format dc_all_date dc_index_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_con_first_com as
select a.*, b. dc_all_date, b. dc_index_date, b. dc_index, b. dc_all
from jia_inc_bio_con_first as a
inner join jia_inc_bio_con_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_con_first_all;
set jia_inc_bio_con_first_com;
keep index_cat ID start end BIRTH_YM end_fu dc_all_date dc_index_date dc_index dc_all drug_name;
run;

data jia_inc_bio_con_first_all;
set jia_inc_bio_con_first_all;
dc_all_interval= dc_all_date - start;
dc_index_interval= dc_index_date - start;
dc_all_year= dc_all_interval/365.25;
dc_index_year= dc_index_interval/365.25;
run;

/*gap<=60, switch (dc index)*/
data jia_inc_bio_con_switch;
set jia_inc_bio_lag_cat;
if index_cat="less60_switch";
run;

data jia_inc_bio_con_switch_1st;
set jia_inc_bio_con_switch;
by ID BIRTH_YM;
if first. ID;
run;

data jia_inc_bio_switch_index;
set jia_inc_bio_con_switch;
if switch=1;
run;

proc sort data= jia_inc_bio_switch_index nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_switch_index;
set jia_inc_bio_switch_index;
dc_index_date= lag_end;
dc_index=1;
format dc_index_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_con_switch_1st_com as
select a.*, b. dc_index_date, b. dc_index
from jia_inc_bio_con_switch_1st as a
inner join jia_inc_bio_switch_index as b
on a. ID= b. ID;
quit;

data jia_inc_bio_con_switch_1st_com;
set jia_inc_bio_con_switch_1st_com;
keep index_cat ID start end BIRTH_YM end_fu dc_index_date dc_index drug_name;
run;

data jia_inc_bio_con_switch_1st_com;
set jia_inc_bio_con_switch_1st_com;
dc_index_interval= dc_index_date - start;
dc_index_year= dc_index_interval/365.25;
run;

/*gap<=60, switch (dc all)*/
data jia_inc_bio_switch_dc_all;
set jia_inc_bio_con_switch;
if gap_no=1;
run;

proc sort data= jia_inc_bio_switch_dc_all nodupkey;
by ID BIRTH_YM;
run;

data jia_inc_bio_switch_dc_all;
set jia_inc_bio_switch_dc_all;
dc_all_date= lag_end;
dc_all=1;
format dc_all_date yymmdd10.;
run;

proc sql;
create table jia_inc_bio_con_switch_dc_all as
select a.*, b. dc_all_date, b. dc_all
from jia_inc_bio_con_switch_1st_com as a
left join jia_inc_bio_switch_dc_all as b
on a. ID= b. ID;
quit;

data jia_inc_bio_con_switch_last;
set jia_inc_bio_con_switch;
by ID BIRTH_YM;
if last. ID;
run;

proc sql;
create table jia_inc_bio_con_switch_dc_all as
select a.*, b. end as no_dc_end
from jia_inc_bio_con_switch_dc_all as a
left join jia_inc_bio_con_switch_last as b
on a. ID= b. ID;
quit;

data jia_inc_bio_con_switch_dc_all;
set jia_inc_bio_con_switch_dc_all;
if dc_all_date=. and no_dc_end>=end_fu then dc_all_date= end_fu;
else if dc_all_date=. then dc_all_date= no_dc_end;
if dc_all=. then dc_all=0;
run;

data jia_inc_bio_con_switch_dc_all;
set jia_inc_bio_con_switch_dc_all;
keep index_cat ID start end BIRTH_YM end_fu dc_index_date dc_index dc_all_date dc_all drug_name;
run;

data jia_inc_bio_con_switch_dc_all;
set jia_inc_bio_con_switch_dc_all;
dc_all_interval= dc_all_date - start;
dc_all_year= dc_all_interval/365.25;
dc_index_interval= dc_index_date - start;
dc_index_year= dc_index_interval/365.25;
run;

data jia_time_to_dc;
set jia_inc_bio_restart_first_all jia_inc_bio_dc_first_all jia_inc_bio_con_first_all jia_inc_bio_con_switch_dc_all;
run;

%macro drug(drug, name);
data jia_time_to_dc_index_&drug;
set jia_time_to_dc;
if drug_name="&name";
run;
%mend;
%drug(etan, Etanercept);
%drug(ada, Adalimumab);
%drug(tocil, Tocilizumab);

ods html image_dpi=300;
%ProvideSurvivalMacros
%let tatters= textattrs=(size=12pt weight=bold);
%let TitleText0 = "KM plot of time from initiation to discontinuation (Etanercept)";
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

proc lifetest data=jia_time_to_dc_index_etan method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5 6);
time dc_index_year*dc_index(0);
run;

%ProvideSurvivalMacros
proc template;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival / store=sasuser.templat;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival2 / store=sasuser.templat;
run;

/*time to dc all*/
ods html image_dpi=300;
%ProvideSurvivalMacros
%let tatters= textattrs=(size=12pt weight=bold);
%let TitleText0 = "KM plot of time from initiation to discontinuation (all biologics)";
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

proc lifetest data=jia_time_to_dc method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5 6 7);
time dc_all_year*dc_all(0);
run;

%ProvideSurvivalMacros
proc template;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival / store=sasuser.templat;
     delete Stat.Lifetest.Graphics.ProductLimitSurvival2 / store=sasuser.templat;
run;

/*discontinuation rate (95% CI)*/
%macro drug(dr);
ods select cif;
proc lifetest data=jia_time_to_dc_index_&dr. plots=cif(test) timelist=1 3 5;
time dc_index_year*dc_index(0)/eventcode=1;
run;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);

ods select cif;
proc lifetest data=jia_time_to_dc plots=cif(test) timelist=1 3 5;
time dc_all_year*dc_all(0)/eventcode=1;
run;

/*KM median¡AKM25%*/
%macro drug(dr);
proc lifetest data=jia_time_to_dc_index_&dr. method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5);
time dc_index_year*dc_index(0);
run; 
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);

proc lifetest data=jia_time_to_dc method= km plots=survival(atrisk(maxlen=13 outside(0.05))= 0 1 2 3 4 5);
time dc_all_year*dc_all(0);
run; 

/*number at risk*/
%macro drug(dr);
proc lifetest data=jia_time_to_dc_index_&dr. plots=survival(atrisk(atrisktickonly maxlen=13 outside)=0 1 3 5) timelist=1 to 5 by 2;
time dc_index_year*dc_index(0);
run;
%mend;
%drug(etan);
%drug(ada);
%drug(tocil);

proc lifetest data=jia_time_to_dc plots=survival(atrisk(atrisktickonly maxlen=13 outside)=0 1 3 5) timelist=1 to 5 by 2;
time dc_all_year*dc_all(0);
run;

/*mean(SD)¡BMedian (IQR)*/
%macro biologics(dr);
proc univariate data= jia_time_to_dc_index_&dr.;
var dc_index_year;
run;
%mend;
%biologics(etan);
%biologics(ada);
%biologics(tocil);

proc univariate data= jia_time_to_dc;
var dc_all_year;
run;
