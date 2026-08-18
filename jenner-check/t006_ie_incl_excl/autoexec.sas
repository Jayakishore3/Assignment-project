/* cap input rows for the captured run */
options obs=100;

/* Mock CRF extracts standing in for the external crfdata library (source
   script reads libname crfdata "C:\Documents\CRF data"; not present in
   the repo). Shapes match the columns IE.sas reads from the
   inclusion/exclusion CRF page, the visit log, and DM (for rfstdtc). */
data crfdata_ie;
  length sdyid $10 iecritcd $10 ieres $1;
  format iedt yymmdd10.;
  input sdyid $ subjid invid iecritcd $ ieres $ iedt :yymmdd10.;
  datalines;
STUDY01 101 1 INC01 Y 2023-01-08
STUDY01 101 1 EXC01 N 2023-01-08
STUDY01 102 1 INC02 Y 2023-01-09
;
run;

data crfdata_visit;
  length sdyid $10;
  format visdt yymmdd10.;
  input sdyid $ subjid visit visdt :yymmdd10.;
  datalines;
STUDY01 101 1 2023-01-08
STUDY01 102 1 2023-01-09
;
run;

data crfdata_dm;
  length subjid 8 rfstdtc $10;
  input subjid rfstdtc :$10.;
  datalines;
101 2023-01-10
102 2023-01-11
;
run;
