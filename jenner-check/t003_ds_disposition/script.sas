/* Adapted from "DS dataset.sas" (SDTM Disposition domain builder).
   The source stacks five CRF-derived milestone datasets (informed
   consent, inclusion/exclusion, randomization, exposure entry, and
   disposition/death) built from crfdata.consent / crfdata.ie /
   crfdata.rand / crfdata.expo / crfdata.disposit / crfdata.ae. Those
   external tables (hardcoded local libname, not present in the repo)
   are replaced with small mock CRF extracts of the same shape in
   autoexec.sas. sdtm/xpt libnames and the XPORT export (hardcoded
   Windows paths) are dropped in favor of WORK datasets. The disposition
   code -> DSTERM/DSDECOD/DSCAT recoding and epoch derivation are
   unmodified from source. PROC PRINT added for a visible listing. */

proc sort data=crfdata_consent out=rawinf;
by sdyid subjid;
run;
data infc;
set rawinf;
where icyn=1 ;
run;
data inf;
length dsterm dsdecod dscat $200;
set infc(rename=(sdyid=studyid));
dsterm="INFORM CONSENT OBTAINED";
dsdecod="INFORM CONSENT OBTAINED";
dscat="PROTOCOL MILESTONE";
DSSTDTC=put(icdt,yymmdd10.);
drop invid icyn icdt;
run;

proc sort data=crfdata_rand out=rawrand;
by sdyid subjid;
run;
data randomisation;
length dsterm dsdecod dscat $200;
set rawrand (rename=(sdyid=studyid));
where randyn=1;
dsterm="RANDOMIZED";
dsdecod="RANDOMIZED";
dscat="PROTOCOL MILESTONE";
dsstdtc=put(randdt,yymmdd10.);
drop invid randyn visit randdt;
run;

proc sort data=crfdata_expo out=rawexpo;
by sdyid;
run;
data exposure;
length dsterm dsdecod dscat $200;
set rawexpo (rename=(sdyid=studyid));
by subjid;
if first.subjid;
where exstdt ne .;
dsterm="ENTERED INTO TRIAL";
dsdecod="ENTRY INTO TRIAL";
dscat="PROTOCOL MILESTONE";
dsstdtc=put(exstdt,yymmdd10.);
drop invid visit retrndt disp type kitnum exstdt;
run;

data dsr;
length dsterm dsdecod dscat $200;
set crfdata_disposit(rename=(sdyid=studyid));
if ds=0 then do dsterm="COMPLETED"; dsdecod="COMPLETED";dscat="DISPOSITION EVENT";end;
else if ds=1 then do dsterm="Protocol Entry Criterion Not Met"; dsdecod="SCREEN FAILURE";dscat="DISPOSITION EVENT";end;
else if ds=3 then do dsterm="SUBJECT MOVED"; dsdecod="LOST TO FOLLOW UP";dscat="DISPOSITION EVENT";end;
else if ds=4 then do dsterm="PROTOCOL VIOLATION"; dsdecod="PROTOCOL VIOLATION";dscat="DISPOSITION EVENT";end;
else if ds=8 then do dsterm="DEATH DUE TO STUDY DISEASE"; dsdecod="DEATH";dscat="DISPOSITION EVENT";end;
dsstdtc=put(disdt,yymmdd10.);
keep  studyid subjid dsterm dsdecod dscat dsstdtc;
run;

proc sort data=inf out=inffinal;
by studyid;
run;
proc sort data=randomisation out=randfinal;
by studyid;
run;
proc sort data=exposure out=exposurefinal;
by studyid;
run;
proc sort data=dsr out=dispositfinal;
by studyid subjid;
run;
data disposition;
set inffinal randfinal exposurefinal dispositfinal ;
by studyid subjid;
run;
data dsp;
length epoch $20;
keep  studyid subjid dsterm dsdecod dscat dsstdtc epoch;
merge disposition(in=a) crfdata_dm(in=b);
by studyid subjid;
if a and b;
if dsstdtc <rfendtc then Epoch="SCREENING";
if rfstdtc<=dsstdtc<=rfendtc then epoch="TREATMENT";
if dsstdtc>rfendtc then epoch="FOLLOW UP";
run;

options validvarname=upcase;
data Ds ;retain studyid domain  usubjid dsseq dsterm dsdecod dscat dsscat epoch dsstdtc;
set dsp ;
length  domain $2 usubjid $25 dsseq 8  ;
label STUDYID="Study Identifier"
DOMAIN="Domain Abbreviation"
USUBJID="Unique Subject Identifier"
DSSEQ="Sequence Number"
DSTERM="Reported Term for the Disposition Event"
DSDECOD="Standardized Disposition Term"
DSCAT="Category for Disposition Event"
DSSCAT="Subcategory for Disposition Event"
EPOCH="Epoch"
DSSTDTC="Start Date/Time of Disposition Event";
domain="DS";
siteid=substr(put(subjid,best4.),1,2);
usubjid=catx("-",studyid,siteid,subjid);
if dsterm = " " then delete;
by subjid;
retain dsseq 0;
if first.subjid then dsseq=1;
else do dsseq=dsseq+1;end;
if dscat="DISPOSITION EVENT" then dsscat="STUDY PARTICIPATION";
else dsscat=" ";
keep studyid domain  usubjid dsseq dsterm dsdecod dscat dsscat epoch dsstdtc;
run;

proc print data=Ds label noobs;
run;
