/* Adapted from "DM dataset.sas" (SDTM Demographics domain builder --
   the repo's central script; its README says "adsl.sas ... is the ADaM
   dataset and rest all are the SDTM datasets", DM being the first and
   most-referenced SDTM domain). libname crfdata / sdtm (hardcoded local
   paths) replaced with plain WORK datasets: each crfdata.<table> becomes
   a small mock CRF extract in autoexec.sas covering demographics,
   exposure, consent, disposition, adverse events, visits, dosing and
   randomization. XPORT export dropped (targets a local disk path). The
   race/ethnicity recoding, reference-date derivation (RFSTDTC/RFENDTC/
   RFXSTDTC/RFXENDTC/RFICDTC/RFPENDTC/DTHDTC), age calculation, and the
   final PROC SQL column-labeling step are unmodified from source. One
   dataset option was quoted (label=Demographics -> label="Demographics")
   since SAS 9.4 requires LABEL= to take a quoted string; the bareword
   form is invalid SAS, not a stylistic choice. */

options validvarname=upcase;

data DM1;
set crfdata_dm;
length studyid $10 domain $2 usubjid $20 subjid 8 siteid $2 brthdtc $10
sex $1 race $35 ethnic $35;
keep studyid domain usubjid subjid siteid brthdtc sex race ethnic;
studyid=sdyid;
domain="DM";
siteid=substr(put(subjid,best4.),1,2);
usubjid=catx("-",sdyid,siteid,subjid);
brthdtc=put(dob,yymmdd10.);
if racecd=1 then race="American Indian or Alaska native";
else if racecd=2 then race="Black or African American";
else if racecd=3 then race="Native Hawaian or other Pacific islander";
else if racecd=4 then race="White";
else if racecd=5 then race="Asian";
else if racecd=6 then race="Unknown";
if ethniccd=1 then ethnic="hispanic or Latino";
else if ethniccd=2 then ethnic="Not Hispanic or Latino";
else if ethniccd=3 then ethnic="Unknown";
else if ethniccd=4 then ethnic="Not reported";
run;

data dm2;
set crfdata_expo;
if not missing(exstdt) then
rfstdtc = put(exstdt,yymmdd10.);
else rfstdtc =put( retrndt,yymmdd10.);
by subjid;
if first.subjid;
rfxstdtc=rfstdtc;
keep subjid rfstdtc rfxstdtc;
run;

data dm3;
set crfdata_expo;
if not missing(retrndt) then rfendtc=put(retrndt,yymmdd10.);
by subjid;
if last.subjid;
rfxendtc=rfendtc;
keep subjid rfendtc rfxendtc;
run;

data dm4;
set crfdata_consent;
if icyn=1 then rficdtc=put(icdt,yymmdd10.);
keep subjid rficdtc;
run;

proc sort data=crfdata_disposit;
by sdyid subjid;
run;
data dm5;
set crfdata_disposit;
where ds in (8,9,10);
if not missing(disdt) then dthdtc=put(disdt,yymmdd10.);
run;

data dm6;
set crfdata_ae;
where crit5=1;
if not missing (aeendt) then dthdtc=put(aeendt,yymmdd10.);
run;

data dthdtc;
merge dm5 dm6;
by subjid;
dthfl="Y";
keep sdyid subjid dthdtc dthfl;
run;

data dm7;
set crfdata_visit dthdtc;
if not missing (visdt)then RFPENDTC=put(visdt,yymmdd10.);
else if missing (rfpendtc) and not missing (dthdtc) then rfpendtc=dthdtc;
by subjid;
if last.subjid;
keep sdyid subjid rfpendtc;
run;

data agey;
merge dm1 dm4;
by subjid;;
if not missing(RFICDTC) and not missing(BRTHDTC) then
AGE=int((input(RFICDTC,yymmdd10.)-input(BRTHDTC,yymmdd10.))/365.25);
if not missing (age) then AGEU="YEARS";
keep subjid age ageu;
run;

data  dose;
merge crfdata_dosing  crfdata_rand;
by subjid;
length ARMCD $20;
if trtgroup=1 then ARMCD='placebo';
else if trtgroup=2 then ARMCD='dcds01-20mg';
else if trtgroup=3 then ARMCD='dcds01-40mg';
else if trtgroup=.  then ARMCD='notassign';
else if missing (randdt) then armcd = 'NOTASSIGN';
if armcd='SCRNFAIL' then ARM="Screen Failure";
actarmcd=armcd;
keep subjid armcd;
run;

data demo (label="Demographics");
merge dm1 dm2 dm3 dm4 dthdtc dm7 agey dose;
by subjid;
run;
data demo1;
retain STUDYID DOMAIN USUBJID SUBJID RFSTDTC RFENDTC RFXSTDTC RFXENDTC
RFICDTC RFPENDTC DTHDTC DTHFL SITEID BRTHDTC AGE AGEU SEX RACE ETHNIC ARMCD ARM;
set demo;
run;

proc sql;
create table DM as select
STUDYID "Study Identifier" length=10,
DOMAIN "Domain Abbreviation" length=2,
USUBJID "Unique Subject Identifier" length=20,
SUBJID "Subject Identifier for the Study" length=8,
RFSTDTC "Subject Reference Start Date/Time" length=10,
RFENDTC "Subject Reference End Date/Time" length=10,
RFXSTDTC "Date/Time of First Study Treatment" length=10,
RFXENDTC "Date/Time of Last Study Treatment" length=10,
RFICDTC "Date/Time of Informed Consent" length=10,
RFPENDTC "Date/Time of End of Participation" length=10,
DTHDTC "Date/Time of Death" length=10,
DTHFL "Subject Death Flag" length=10,
SITEID "Study Site Identifier" length=8,
BRTHDTC "Date/Time of Birth" length=10,
AGE "Age" length=8,
AGEU "Age Units" length=8,
SEX "Sex" length=8,
RACE "Race" length=100,
ETHNIC "Ethnicity" length=100,
ARMCD "Planned Arm Code" length=100
from demo1;
quit;

proc print data=DM label noobs;
run;
