/* cap input rows for the captured run */
options obs=100;

/* Mock CRF extracts standing in for the external crfdata library (source
   script reads libname crfdata "C:\Documents\CRF data"; not present in
   the repo). Shapes match the columns DS dataset.sas reads from each of
   consent, randomization, exposure, disposition and DM. */
data crfdata_consent;
  length sdyid $10;
  format icdt yymmdd10.;
  input sdyid $ subjid invid icyn icdt :yymmdd10.;
  datalines;
STUDY01 101 1 1 2023-01-05
STUDY01 102 1 1 2023-01-06
;
run;

data crfdata_rand;
  length sdyid $10;
  format randdt yymmdd10.;
  input sdyid $ subjid invid visit randyn randdt :yymmdd10.;
  datalines;
STUDY01 101 1 1 1 2023-01-10
STUDY01 102 1 1 1 2023-01-11
;
run;

data crfdata_expo;
  length sdyid $10 type $10;
  format exstdt yymmdd10.;
  input sdyid $ subjid invid visit disp retrndt kitnum type $ exstdt :yymmdd10.;
  datalines;
STUDY01 101 1 1 0 . 501 tablet 2023-01-10
STUDY01 102 1 1 0 . 502 tablet 2023-01-11
;
run;

data crfdata_disposit;
  length sdyid $10;
  format disdt yymmdd10.;
  input sdyid $ subjid ds disdt :yymmdd10.;
  datalines;
STUDY01 101 0 2023-03-10
STUDY01 102 4 2023-02-20
;
run;

data crfdata_dm;
  length studyid $10 rfstdtc rfendtc $10;
  input studyid $ subjid rfstdtc :$10. rfendtc :$10.;
  datalines;
STUDY01 101 2023-01-10 2023-03-10
STUDY01 102 2023-01-11 2023-03-11
;
run;
