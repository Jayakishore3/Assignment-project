/* cap input rows for the captured run */
options obs=100;

/* Mock CRF vitals extract standing in for the external crfdata library
   (source script reads libname crfdata "C:\Documents\CRF data"; not
   present in the repo). Shape matches the columns VS dataset.sas reads:
   sdyid subjid visit temp/sysbp/diabp/pulse + their units + vsdt/vstm. */
data crfdata_vitals;
  length sdyid $10 tempu $10 bpu $10 pulseu $10;
  format vsdt yymmdd10. vstm time5.;
  input sdyid $ subjid visit temp sysbp diabp pulse vsdt :yymmdd10. vstm :time5.;
  tempu = "degree C";
  bpu = "mmHg";
  pulseu = "bpm";
  datalines;
STUDY01 101 1 36.8 118 76 72 2023-01-10 08:15
STUDY01 101 2 36.9 120 78 74 2023-02-10 08:20
STUDY01 102 1 37.1 132 84 88 2023-01-11 09:00
STUDY01 102 2 37.0 128 82 80 2023-02-11 09:05
;
run;
