/* cap input rows for the captured run */
options obs=100;

/* Mock CRF extracts standing in for the external crfdata library (source
   script reads libname crfdata "C:\Documents\CRF data"; not present in
   the repo). crfdata.cm rows exercise all three partial-date-length
   branches the source handles: 4-char year, 7-char year-month, and full
   9-char date. */
data crfdata_cm;
  length sdyid $10 cmterm $30 cmstdt $9 cmendt $9;
  input sdyid $ subjid cmterm $ dose unit freq route cmstdt $ cmendt $;
  datalines;
STUDY01 101 Paracetamol 500 1 15 1 01JAN2023 05JAN2023
STUDY01 101 Ibuprofen 200 1 4 1 2023 2023
STUDY01 102 Aspirin 100 1 15 1 JAN2023 MAR2023
;
run;

data crfdata_dm;
  length subjid 8 rfstdtc rfendtc $10;
  input subjid rfstdtc :$10. rfendtc :$10.;
  datalines;
101 2023-01-01 2023-06-01
102 2023-01-01 2023-06-01
;
run;
