/* cap input rows for the captured run */
options obs=100;

/* Mock CRF exposure extract standing in for the external crfdata library
   (source script reads libname crfdata "C:\Documents\CRF data"; not
   present in the repo). */
data crfdata_expo;
  length sdyid $10 type $10;
  format exstdt retrndt yymmdd10.;
  input sdyid $ subjid invid kitnum type $ exstdt :yymmdd10. retrndt :yymmdd10.;
  datalines;
STUDY01 101 1 501 tablet 2023-01-10 2023-01-20
STUDY01 102 1 502 tablet 2023-01-11 .
;
run;

/* Mock sdtm.dm standing in for the SDTM DM domain this script normally
   reads via the sdtm library once DM has already been derived (see the
   DM dataset.sas bundle for how that domain is built). Carries only the
   columns EX dataset.sas actually reads: studyid, armcd, rfstdtc/rfendtc. */
data sdtm_dm;
  length studyid $10 armcd $20 rfstdtc rfendtc $10;
  input studyid $ subjid armcd $ rfstdtc :$10. rfendtc :$10.;
  datalines;
STUDY01 101 dcds01-20mg 2023-01-10 2023-03-10
STUDY01 102 placebo 2023-01-11 2023-03-11
;
run;
