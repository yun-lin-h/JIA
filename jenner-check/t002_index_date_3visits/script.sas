/* Adapted from 01_JIA _flowchart.sas (yun-lin-h/JIA), the "at least 3 OPD
   diagnoses within a year" index-date rule. The original assembles
   jia_opdte_all from ten yearly libname datasets (temp. jia_opdte_100 ..
   temp. jia_opdte_109) built from Taiwan NHIRD outpatient claims
   (opdte. H_nhi_opdte&ym._10) filtered to JIA-related ICD9/ICD10 codes;
   here that assembly step is replaced by a small inline claims sample
   with the same key columns (ID, BIRTH_YM, FUNC_DATE) so the nodupkey /
   lag2 / interval / index-date logic below runs unmodified. */

data jia_opdte_all;
  length ID $10. BIRTH_YM $6. FUNC_DATE $8. ICD9CM_1 $7. ICD9CM_2 $7. ICD9CM_3 $7.;
  input ID $ BIRTH_YM $ FUNC_DATE $ ICD9CM_1 $ ICD9CM_2 $ ICD9CM_3 $;
  datalines;
P001 200501 20120315 M08 . .
P001 200501 20120315 M08 . .
P001 200501 20120612 M08 . .
P001 200501 20120901 M08 . .
P001 200501 20140101 M06 . .
P002 200812 20130110 M08 . .
P002 200812 20130201 M08 . .
P003 201001 20130505 7140 . .
P003 201001 20140510 7140 . .
P003 201001 20140620 M08 . .
;
run;

/*exclude same diagnosis*/
proc sort data= jia_opdte_all out= jia_opdte_all nodupkey;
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
proc sort data= jia_opdte_all_index out= jia_opdte_all_index_id (keep= ID BIRTH_YM index_opdte);
by ID BIRTH_YM index_opdte;
run;

proc sort data= jia_opdte_all_index_id nodupkey;
by ID BIRTH_YM;
run;

/*opdte*/
proc sql;
create table jia_opdte_all_3times as
select a.*, b.index_opdte
from jia_opdte_all as a
inner join jia_opdte_all_index_id as b
on a.ID= b.ID and a.BIRTH_YM= b.BIRTH_YM;
quit;

proc print data= jia_opdte_all_index_id;
run;

proc print data= jia_opdte_all_3times;
run;
