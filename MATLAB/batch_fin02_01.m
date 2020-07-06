% batch program to read in all data files 

% Read the following
% Bielefeld
cd readscripts/
dir1='../../Bielefeld/';
d=dir([dir1,'*.txt']);
for i=1:length(d)
    BIELEFELD(i).DAT=...
        readbielefeld01([dir1,d(i).name]);
end

% CNR_ISAC_filters
dir1='../../CNR_ISAC_filters/';
d=dir([dir1,'*.prn']);
for i=1:length(d)
    CNR_ISAC(i).DAT=...
        readcnr_isac01([dir1,d(i).name]);
end


% CSU_CFDC - needs updating to latest files
dir1='../../CSU_CFDC/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    CSU_CFDC(i).DAT=...
        readcsu_cfdc01([dir1,d(i).name]);
end

% CSU_impinger
dir1='../../CSU_impinger/';
d=dir([dir1,'*.txt']);
for i=1:length(d)
    CSU_impinger(i).DAT=...
        readcsu_impinger01([dir1,d(i).name]);
end


% ETH_INC
dir1='../../ETH_INC/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    ETH_INC(i).DAT=...
        readeth_inc01([dir1,d(i).name]);
end

% KIT_AIDA
dir1='../../KIT_AIDA/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    KIT_AIDA(i).DAT=...
        readkit_aida01([dir1,d(i).name]);
end


% KIT_COLDSTAGE
dir1='../../KIT_COLDSTAGE/KIT_ColdStage/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    KIT_COLDSTAGE(i).DAT=...
        readkit_coldstage01([dir1,d(i).name]);
end


% KIT_INKA
dir1='../../KIT_INKA/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    KIT_INKA(i).DAT=...
        readkit_inka02([dir1,d(i).name]);
end




% Leeds_NIPI
dir1='../../Leeds_NIPI/';
d=dir([dir1,'fin*.txt']);
for i=1:length(d)
    Leeds_NIPI(i).DAT=...
        readleeds_nipi01([dir1,d(i).name]);
end


% Leipzig_SPIN
dir1='../../Leipzig_SPIN/';
d=dir([dir1,'SPIN*.txt']);
for i=1:length(d)
    Leipzig_SPIN(i).DAT=...
        readleipzig_spin01([dir1,d(i).name]);
end

% Mainz_AL
dir1='../../Mainz_AL/';
d=dir([dir1,'MZAL-FIN*.txt']);
for i=1:length(d)
    Mainz_AL(i).DAT=...
        readmainz_al01([dir1,d(i).name]);
    % following email on 2016/07/20
    Mainz_AL(i).DAT.Temp=Mainz_AL(i).DAT.Temp+2.5;
end

% MIT_SPIN
dir1='../../MIT_SPIN/';
d=dir([dir1,'FIN*.txt']);
for i=1:length(d)
    MIT_SPIN(i).DAT=...
        readmit_spin01([dir1,d(i).name]);
end


% NC_STATE_COLDSTAGE
dir1='../../NC_STATE_COLDSTAGE/';
d=dir([dir1,'FIN*.txt']);
for i=1:2
    NC_STATE_CS(i).DAT=...
        readncstate_coldstage01([dir1,d(i).name]);
end
for i=3:length(d)
    NC_STATE_CS(i).DAT=...
        readncstate_coldstage02([dir1,d(i).name]);
end


% PNNL_CFDC
dir1='../../PNNL_CFDC/';
d=dir([dir1,'FIN*2015-03-*.txt']);
for i=1:length(d)
    PNNL_CFDC(i).DAT=...
        readpnnl_cfdc01([dir1,d(i).name]);
end


% TAMU_CFDC
dir1='../../TAMU_CFDC/20161101/';
d=dir([dir1,'*.csv']);
for i=1:length(d)
    TAMU_CFDC(i).DAT=...
        readtamu_cfdc_v2([dir1,d(i).name]);
%         readtamu_cfdc([dir1,d(i).name]);
end

% Frankfurt FRIDGE deposition
dir1='../../Frankfurt_FRIDGE/deposition/';
d=dir([dir1,'*.prn']);
for i=1:length(d)
    FRANKFURT_FRIDGE_D(i).DAT=...
        readfrankfurt_FRIDGE_dep01([dir1,d(i).name]);
end

% Frankfurt FRIDGE wet suspension impinger
dir1='../../Frankfurt_FRIDGE/wet suspension/';
d=dir([dir1,'*Impinger*.prn']);
for i=1:length(d)
    FRANKFURT_FRIDGE_WI(i).DAT=...
        readfrankfurt_FRIDGE_wet01([dir1,d(i).name]);
end
% Frankfurt FRIDGE wet suspension samples
d=dir([dir1,'*sample*.prn']);
for i=1:length(d)
    FRANKFURT_FRIDGE_WS(i).DAT=...
        readfrankfurt_FRIDGE_wet01([dir1,d(i).name]);
end
% Frankfurt FRIDGE wet suspension mystery samples
d=dir([dir1,'Mytery-Vial*.prn']);
for i=1:length(d)
    FRANKFURT_FRIDGE_WS_M(i).DAT=...
        readfrankfurt_FRIDGE_wet01([dir1,d(i).name]);
end

% Weizmann
dir1='../../Weizmann/';
d=dir([dir1,'FIN02_*.txt']);
for i=1:length(d)
    Weizmann(i).DAT=...
        readweizmann01([dir1,d(i).name]);
end

% TU Wien
dir1='../../TU Wien/';
d=dir([dir1,'FIN02_*.txt']);
for i=1:length(d)
    TUWien(i).DAT=...
        readtuwien01([dir1,d(i).name]);
end

cd ../
% now do plots


