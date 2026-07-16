/* Adapted from 06_JIA_add on DMARD.sas (yun-lin-h/JIA), the "was a DMARD
   added before or after biologics were started" step. The original
   builds jia_inc_opd_com_bio_d from a chain of PROC SQL joins across
   Taiwan NHIRD outpatient/inpatient claims (jia_inc_opd_1stbio_rx joined
   to jia_inc_opd_dmards_rx, joined to jia_inc_bio_id for drug_start);
   here that chain is replaced by a single inline sample with the same
   key columns (ID, dmards, func_sas, drug_start) so the before/after
   window derivation and the two %macro drug(bio[, biologics]) callers
   below -- one that splits by biologic, one that runs PROC FREQ per
   biologic -- run unmodified. */

data jia_inc_opd_com_bio_d;
  length ID $10. drug_name $20. dmards $20.;
  input ID $ drug_name $ dmards $ func_sas :yymmdd10. drug_start :yymmdd10.;
  format func_sas drug_start yymmdd10.;
  datalines;
P001 Etanercept Methotrexate 2013-03-01 2013-01-10
P002 Etanercept Sulfasalazine 2014-06-01 2013-01-10
P003 Adalimumab Hydroxychloroquine 2013-04-01 2013-01-10
P004 Tocilizumab Azathioprine 2013-02-01 2013-01-10
P005 Abatacept MMF 2015-03-01 2013-01-10
;
run;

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

data jia_inc_all_com_time1;
set jia_inc_opd_com_time1;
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
%drug(abata, Abatacept);

/*before or after biologics*/
%macro drug_freq(bio);
proc freq data= jia_inc_all_com_time_&bio.;
table com_time/list missprint;
run;
%mend;
%drug_freq(etan);
%drug_freq(ada);
%drug_freq(tocil);
%drug_freq(abata);
