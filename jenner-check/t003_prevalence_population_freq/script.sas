/* Adapted from 02_JIA_prevalence_incidence_patient characteristics.sas
   (yun-lin-h/JIA), the "<16 y/o population size" step. The original loops
   %do i=100 %to 108 over nine yearly enrollment libname datasets
   (temp. pop_first&i. / temp. pop_last&i., from Taiwan's national health
   insurance enrollment file) filtering to enrol_age<16, then tabulates
   enrollment year with PROC FREQ. Here the yearly libname datasets are
   replaced by a single inline enrollment sample spanning the same
   ROC-year range (100-108, i.e. 2011-2019) with the same ENROL_AGE /
   ENROL_YR columns, so the age filter and macro-driven concatenation
   logic below run unmodified against mock data. */

/* seed one small enrollment extract per ROC year (100-108) with a mix of
   pediatric (<16) and adult enrollees, matching the shape %pop expects */
data pop_first100; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0100001 12 100
C0100002 34 100
C0100003 8 100
;
run;
data pop_first101; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0101001 15 101
C0101002 45 101
;
run;
data pop_first102; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0102001 6 102
C0102002 29 102
C0102003 14 102
;
run;
data pop_first103; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0103001 22 103
;
run;
data pop_first104; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0104001 3 104
C0104002 17 104
;
run;
data pop_first105; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0105001 10 105
;
run;
data pop_first106; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0106001 15 106
C0106002 55 106
;
run;
data pop_first107; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0107001 1 107
;
run;
data pop_first108; length ID $10.; input ID $ ENROL_AGE ENROL_YR; datalines;
C0108001 9 108
C0108002 40 108
;
run;

/*<16 y/o population size*/
%macro pop;
%do i=100 %to 108;
data temp_jia_pop_first&i.;
set pop_first&i.;
if enrol_age<16;
run;
%end;
%mend pop;
%pop;

/*enrollment*/
data enrol100_108_jia;
set temp_jia_pop_first100 - temp_jia_pop_first108;
run;

/*population size*/
proc freq data= enrol100_108_jia;
tables enrol_yr;
run;
