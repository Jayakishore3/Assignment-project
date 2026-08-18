/* cap input rows for the captured run */
options obs=100;

/* Mock CRF extracts standing in for the external crfdata library (source
   script reads libname crfdata "C:\Documents\CRF data"; not present in
   the repo). Six small tables cover the columns DM dataset.sas reads:
   demographics, exposure, consent, disposition, adverse events, visits,
   dosing, and randomization. Two subjects, one of whom dies on-study
   (crit5=1 in AE) so the DTHDTC/DTHFL branch is exercised too. */
data crfdata_dm;
  length sdyid $10 sex $1;
  format dob yymmdd10.;
  input sdyid $ subjid racecd ethniccd dob :yymmdd10. sex $;
  datalines;
STUDY01 101 4 2 1980-05-12 M
STUDY01 102 5 1 1975-11-03 F
;
run;

data crfdata_expo;
  format exstdt retrndt yymmdd10.;
  input subjid exstdt :yymmdd10. retrndt :yymmdd10.;
  datalines;
101 2023-01-10 2023-03-10
102 2023-01-11 2023-03-11
;
run;

data crfdata_consent;
  input subjid icyn icdt :yymmdd10.;
  format icdt yymmdd10.;
  datalines;
101 1 2023-01-05
102 1 2023-01-06
;
run;

data crfdata_disposit;
  length sdyid $10;
  format disdt yymmdd10.;
  input sdyid $ subjid ds disdt :yymmdd10.;
  datalines;
STUDY01 101 0 2023-03-10
STUDY01 102 8 2023-02-20
;
run;

data crfdata_ae;
  input subjid crit5 aeendt :yymmdd10.;
  format aeendt yymmdd10.;
  datalines;
101 0 .
102 1 2023-02-20
;
run;

data crfdata_visit;
  length sdyid $10;
  format visdt yymmdd10.;
  input sdyid $ subjid visdt :yymmdd10.;
  datalines;
STUDY01 101 2023-03-10
STUDY01 102 2023-02-20
;
run;

data crfdata_dosing;
  input subjid trtgroup;
  datalines;
101 2
102 3
;
run;

data crfdata_rand;
  format randdt yymmdd10.;
  input subjid randdt :yymmdd10.;
  datalines;
101 2023-01-10
102 2023-01-11
;
run;
