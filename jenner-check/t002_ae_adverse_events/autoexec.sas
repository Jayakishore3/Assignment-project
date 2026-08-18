/* cap input rows for the captured run */
options obs=100;

/* Mock CRF extracts standing in for the external crfdata library (source
   script reads libname crfdata "C:\Documents\CRF data"; not present in
   the repo). Shapes match the columns AE dataset.sas reads: crfdata.ae
   (adverse event CRF page) and crfdata.dm (reference dates for epoching). */
data crfdata_ae;
  length sdyid $10 pterm $40 socterm $40;
  format aestdt aeendt yymmdd10.;
  input sdyid $ subjid invid aeid pterm $ socterm $ lltcode aestdt :yymmdd10. aeendt :yymmdd10.
        sev aeser action rel out crit1 crit2 crit3 crit4 crit5 aeongo;
  datalines;
STUDY01 101 1 1 Headache Nervous_system_disorders 10019211 2023-01-15 2023-01-18 1 0 1 1 2 0 0 0 0 0 0
STUDY01 101 2 1 Nausea Gastrointestinal_disorders 10028813 2023-02-01 2023-02-03 2 0 1 2 2 0 0 0 0 0 0
STUDY01 102 1 1 Rash Skin_disorders 10037844 2023-01-20 . 1 0 1 1 4 0 0 0 0 0 1
;
run;

data crfdata_dm;
  length subjid 8 rfstdtc rfendtc rficdtc $10;
  input subjid rfstdtc :$10. rfendtc :$10. rficdtc :$10.;
  datalines;
101 2023-01-10 2023-03-10 2023-01-05
102 2023-01-11 2023-03-11 2023-01-06
;
run;
