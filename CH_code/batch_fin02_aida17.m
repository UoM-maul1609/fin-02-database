% batch program to read in all data files 

clear;

% Read the following

% CSU_CFDC
dir1='../CSU_CFDC/';
d=dir([dir1,'FIN02-2015-03-24_AIDA_A1_n20_n25_r01.txt']);
for i=1:length(d)
    CSU_CFDC(i).DAT=...
        readcsu_cfdc01([dir1,d(i).name]);
end

% ETH_INC
dir1='../ETH_INC/';
d=dir([dir1,'FIN02-2015-03-24_PINC_Blind1@AIDA-17.txt']);
for i=1:length(d)
    ETH_INC(i).DAT=...
        readeth_inc01([dir1,d(i).name]);
end

% KIT_INKA
dir1='../KIT_INKA/';
d=dir([dir1,'FIN02-2015-03-24_INKA_A_17_BlindA.txt']);
for i=1:length(d)
    KIT_INKA(i).DAT=...
        readkit_inka03([dir1,d(i).name]);
end

% Leipzig_SPIN
dir1='../Leipzig_SPIN/';
d=dir([dir1,'SPIN4_Sample1_AIDA_0*.txt']); %2 files
for i=1:length(d)
    Leipzig_SPIN(i).DAT=...
        readleipzig_spin01([dir1,d(i).name]);
end

% MIT_SPIN
dir1='../MIT_SPIN/';
d=dir([dir1,'FIN02-2015-03-24_SPIN1_blind_AIDA_1.txt']);
for i=1:length(d)
    MIT_SPIN(i).DAT=...
        readmit_spin01([dir1,d(i).name]);
end


% PNNL_CFDC % line 1
dir1='../PNNL_CFDC/';
d=dir([dir1,'FIN02-2015-03-24_PNNL_CIC_Blind_1.txt']);
for i=1:length(d)
    PNNL_CFDC(i).DAT=...
        readpnnl_cfdc01([dir1,d(i).name]);
end


% TAMU_CFDC
dir1='../TAMU_CFDC/';
d=dir([dir1,'150324AIDAcomposition1.txt']);
for i=1:length(d)
    TAMU_CFDC(i).DAT=...
        readtamu_cfdc([dir1,d(i).name]);
end

% CNR_ISAC
dir1='../CNR_ISAC_filters/';
d=dir([dir1,'FIN02-2015-03-24_AIDA_Filter_method_Sample_A.prn']);
for i=1:length(d)
    CNR_ISAC(i).DAT=...
        readcnr_isac01([dir1,d(i).name]);
end

% Frankfurt_FRIDGE
dir1='../Frankfurt_FRIDGE/deposition/';
d=dir([dir1,'FIN02-2015-03-24_AIDA_Exp_17_sample_*.na.prn']);
for i=1:length(d)
    Frankfurt_FRIDGE(i).DAT=...
        readfrankfurt_FRIDGE_dep02([dir1,d(i).name]);
end

% KIT_AIDA
dir1='../KIT_AIDA/';
d=dir([dir1,'FIN02-2015-03-24_AIDA_AIDA_FIN02_17.txt']);
for i=1:length(d)
    KIT_AIDA(i).DAT=...
        readkit_aida01([dir1,d(i).name]);
end


% now do plots

