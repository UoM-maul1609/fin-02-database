% batch program to read in all data files 

% Read the following

% CSU_CFDC
dir1='../CSU_CFDC/';
d=dir([dir1,'FIN02-2015-03-24_NAUA_N1_n25_n20_r01.txt']);
for i=1:length(d)
    CSU_CFDC(i).DAT=...
        readcsu_cfdc01([dir1,d(i).name]);
end

% ETH_INC
dir1='../ETH_INC/';
d=dir([dir1,'FIN02-2015-03-24_PINC_Blind2@NAUA-23.txt']);
for i=1:length(d)
    ETH_INC(i).DAT=...
        readeth_inc01([dir1,d(i).name]);
end

% KIT_INKA
dir1='../KIT_INKA/';
d=dir([dir1,'FIN02-2015-03-24_INKA_N_23_BlindA.txt']);
for i=1:length(d)
    KIT_INKA(i).DAT=...
        readkit_inka01([dir1,d(i).name]);
end

% Leipzig_SPIN
dir1='../Leipzig_SPIN/';
d=dir([dir1,'SPIN4_Sample1_NAUA_0*']);
for i=1:length(d)
    Leipzig_SPIN(i).DAT=...
        readleipzig_spin01([dir1,d(i).name]);
end

% MIT_SPIN
dir1='../MIT_SPIN/';
d=dir([dir1,'FIN02-2015-03-24_SPIN1_blind_NAUA_1.txt']);
for i=1:length(d)
    MIT_SPIN(i).DAT=...
        readmit_spin01([dir1,d(i).name]);
end


% PNNL_CFDC
dir1='../PNNL_CFDC/';
d=dir([dir1,'FIN02-2015-03-24_PNNL_CIC_Blind_1.txt']);
for i=1:length(d)
    PNNL_CFDC(i).DAT=...
        readpnnl_cfdc01([dir1,d(i).name]);
end


% TAMU_CFDC
dir1='../TAMU_CFDC/';
d=dir([dir1,'150324NAUAcomposition1.txt']);
for i=1:length(d)
    TAMU_CFDC(i).DAT=...
        readtamu_cfdc([dir1,d(i).name]);
end

% now do plots

