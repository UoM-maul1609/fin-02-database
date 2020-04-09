function [x_atd,x_ad,P_imping_atd,P_vial_atd,P_imping_ad,P_vial_ad]=idea_about_two_populations
% program test the idea about two populations of INPs
warning off;
% read in the data
batch_fin02_01;

use_bet=true;
aerosol_true=true;
plot_CFDC=false;

if plot_CFDC
    CFDC_derived.CSU_A17=read_CFDC_derived('../CFDC_derived_ns/CSU_CFDC_AIDA17.txt');
    CFDC_derived.CSU_A20=read_CFDC_derived('../CFDC_derived_ns/CSU_CFDC_AIDA20.txt');
    CFDC_derived.ETH_A17=read_CFDC_derived('../CFDC_derived_ns/ETH_INC_AIDA17.txt');
    CFDC_derived.ETH_A20=read_CFDC_derived('../CFDC_derived_ns/ETH_INC_AIDA20.txt');
end

if aerosol_true
    impingers;
end
%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
[DATA1,DATA2]=readkit_aida_aerosol02; % read the aida aerosol data












% figure('name','Impingers to Assays');
T_store_atd=[];
ns_store_atd=[];
method_store_atd=[];
%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
DAT=readkit_aida_aerosol01; % read the aida aerosol data
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% impingers (ATD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% ATD
% find the surface area of aerosol for this experiment
if aerosol_true
    [SAE,MAE]=calc_aerosol_naua(DATA2,NAUA,22);
else
    ind=find(DATA2.exp==22);
    SAE=mean(DATA2.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE=mean(DATA2.MAE(ind)).*1e-6.*1e-3; % kg m^-3
end

if use_bet
    SAE=MAE.*27.705.*1000;
end

% subplot(121);
clear Nin1 Nin2;
% Bielefeld - NAUA22, ATD
j=1;Temp=[];Nin_air=[];len1=length(BIELEFELD(j).DAT);
for i=1:len1
    Temp=[Temp;BIELEFELD(j).DAT(i).Temp];
    Nin_air=[Nin_air;BIELEFELD(j).DAT(i).INP_air];
end
res=0.1;
T=max(Temp):-res:min(Temp);
for i=1:length(T)
    ind=find(Temp>T(i)-res./2 & Temp<=T(i)+res./2);
    if length(ind)
        Nin1(i)=min(Nin_air(ind));
        Nin2(i)=max(Nin_air(ind));
    end
end
ind1=find(Nin1==0);ind2=find(Nin1~=0);Nin1(ind1)=interp1(ind2,Nin1(ind2),ind1,'linear','extrap');
ind1=find(Nin2==0);ind2=find(Nin2~=0);Nin2(ind1)=interp1(ind2,Nin2(ind2),ind1,'linear','extrap');

% Store variables:
T_store_atd=[T_store_atd;Temp];
ns_store_atd=[ns_store_atd;Nin_air./SAE];
method_store_atd=[method_store_atd;zeros(size(Nin_air))];





% CSU impinger - NAUA22 ATD
% Store variables:
T_store_atd=[T_store_atd;CSU_impinger(1).DAT.Temp];
ns_store_atd=[ns_store_atd;CSU_impinger(1).DAT.INPa./SAE];
method_store_atd=[method_store_atd;zeros(size(CSU_impinger(1).DAT.INPa./SAE))];



% FRIDGE impinger
T_store_atd=[T_store_atd;FRANKFURT_FRIDGE_WI(1).DAT.Temp];
ns_store_atd=[ns_store_atd;FRANKFURT_FRIDGE_WI(1).DAT.INPair./SAE];
method_store_atd=[method_store_atd;zeros(size(FRANKFURT_FRIDGE_WI(1).DAT.INPair./SAE))];


% KIT COLDSTAGE
T_store_atd=[T_store_atd;KIT_COLDSTAGE(1).DAT.Temp];
ns_store_atd=[ns_store_atd;KIT_COLDSTAGE(1).DAT.INPair./SAE];
method_store_atd=[method_store_atd;zeros(size(KIT_COLDSTAGE(1).DAT.INPair./SAE))];


% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=1:6
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
T_store_atd=[T_store_atd;Temp(ind)];
ns_store_atd=[ns_store_atd;INP(ind)./SAE];
method_store_atd=[method_store_atd;zeros(size(INP(ind)./SAE))];


% Mainz acoustic levitator
T_store_atd=[T_store_atd;Mainz_AL(5).DAT.Temp];
ns_store_atd=[ns_store_atd;Mainz_AL(5).DAT.INPa./SAE];
method_store_atd=[method_store_atd;zeros(size(Mainz_AL(5).DAT.INPa./SAE))];

% Weizmann
T_store_atd=[T_store_atd;Weizmann(8).DAT.Temp];
ns_store_atd=[ns_store_atd;Weizmann(8).DAT.INPa.*1000./SAE];
method_store_atd=[method_store_atd;zeros(size(Weizmann(8).DAT.INPa.*1000./SAE))];

% TU Wien
T_store_atd=[T_store_atd;TUWien(1).DAT.Temp];
ns_store_atd=[ns_store_atd;TUWien(1).DAT.INPa./SAE];
method_store_atd=[method_store_atd;zeros(size(TUWien(1).DAT.INPa./SAE))];

% NC STATE COLDSTAGE
T_store_atd=[T_store_atd;NC_STATE_CS(1).DAT.Temp];
ns_store_atd=[ns_store_atd;NC_STATE_CS(1).DAT.INPair./SAE];
method_store_atd=[method_store_atd;zeros(size(NC_STATE_CS(1).DAT.INPair./SAE))];

% now put on AIDA expansion data
% find the surface area of aerosol for this experiment
if aerosol_true
    ind=find(DATA1.exp==17);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE1=mean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE1=mean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

    ind=find(DATA1.exp==20);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE2=mean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE2=mean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

else
    ind=find(DATA1.exp==17);
    SAE1=mean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE1=mean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3
    ind=find(DATA1.exp==20);
    SAE2=mean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE2=mean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3
end

if use_bet
    SAE1=MAE1.*27.705.*1000;
    SAE2=MAE2.*27.705.*1000;
end

% errorbar([KIT_AIDA(1).DAT.Temp; NaN; KIT_AIDA(4).DAT.Temp],...
%     [KIT_AIDA(1).DAT.INP./SAE1; NaN; KIT_AIDA(4).DAT.INP./SAE2],...
%     [KIT_AIDA(1).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(4).DAT.cilow_INP./SAE2],...
%     [KIT_AIDA(1).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(4).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)

if plot_CFDC
    plot(CFDC_derived.CSU_A17.T,CFDC_derived.CSU_A17.ns,'c.','markersize',25);
    plot(CFDC_derived.CSU_A20.T,CFDC_derived.CSU_A20.ns,'c.','markersize',25);
    plot(CFDC_derived.ETH_A17.T,CFDC_derived.ETH_A17.ns,'m.','markersize',25);
    plot(CFDC_derived.ETH_A20.T,CFDC_derived.ETH_A20.ns,'m.','markersize',25);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% end of impingers (ATD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% freezing assays (ATD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SSA=SAE./MAE;
if use_bet
    SSA=27.705.*1000;
end
wt=0.9277./100;
fac=1./(SSA.*wt.*1000).*1000;

clear Nin1 Nin2;
% Bielefeld - M2, ATD
j=4;Temp=[];Nin_air=[];len1=length(BIELEFELD(j).DAT);
for i=1:len1
    Temp=[Temp;BIELEFELD(j).DAT(i).Temp];
    Nin_air=[Nin_air;BIELEFELD(j).DAT(i).INP_wat];
end
res=0.1;
T=max(Temp):-res:min(Temp);
for i=1:length(T)
    ind=find(Temp>T(i)-res./2 & Temp<=T(i)+res./2);
    if length(ind)
        Nin1(i)=min(Nin_air(ind));
        Nin2(i)=max(Nin_air(ind));
    end
end
ind1=find(Nin1==0);ind2=find(Nin1~=0);Nin1(ind1)=interp1(ind2,Nin1(ind2),ind1,'linear','extrap');
ind1=find(Nin2==0);ind2=find(Nin2~=0);Nin2(ind1)=interp1(ind2,Nin2(ind2),ind1,'linear','extrap');

% Store variables:
T_store_atd=[T_store_atd;Temp];
ns_store_atd=[ns_store_atd;Nin_air.*fac];
method_store_atd=[method_store_atd;ones(size(Nin_air))];

% CSU impinger - M2
% Store variables:
T_store_atd=[T_store_atd;CSU_impinger(4).DAT.Temp];
ns_store_atd=[ns_store_atd;CSU_impinger(4).DAT.INPw.*fac];
method_store_atd=[method_store_atd;ones(size(CSU_impinger(4).DAT.INPw.*fac))];


% FRIDGE impinger
T_store_atd=[T_store_atd;FRANKFURT_FRIDGE_WS_M(2).DAT.Temp];
ns_store_atd=[ns_store_atd;FRANKFURT_FRIDGE_WS_M(2).DAT.INPair.*fac./1000];
method_store_atd=[method_store_atd;ones(size(FRANKFURT_FRIDGE_WS_M(2).DAT.INPair.*fac./1000))];


% KIT COLDSTAGE
T_store_atd=[T_store_atd;KIT_COLDSTAGE(4).DAT.Temp];
ns_store_atd=[ns_store_atd;KIT_COLDSTAGE(4).DAT.INP.*fac];
method_store_atd=[method_store_atd;ones(size(KIT_COLDSTAGE(4).DAT.INP.*fac))];
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=22:27
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);

T_store_atd=[T_store_atd;Temp(ind)];
ns_store_atd=[ns_store_atd;INP(ind).*fac];
method_store_atd=[method_store_atd;ones(size(INP(ind).*fac))];


% Mainz acoustic levitator
T_store_atd=[T_store_atd;Mainz_AL(10).DAT.Temp];
ns_store_atd=[ns_store_atd;Mainz_AL(10).DAT.INPw.*fac];
method_store_atd=[method_store_atd;ones(size(Mainz_AL(10).DAT.INPw.*fac))];


% Weizmann
T_store_atd=[T_store_atd;Weizmann(12).DAT.Temp];
ns_store_atd=[ns_store_atd;Weizmann(12).DAT.INPw.*fac];
method_store_atd=[method_store_atd;ones(size(Weizmann(12).DAT.INPw.*fac))];

% TU Wien
T_store_atd=[T_store_atd;TUWien(4).DAT.Temp];
ns_store_atd=[ns_store_atd;TUWien(4).DAT.INPw.*fac];
method_store_atd=[method_store_atd;ones(size(TUWien(4).DAT.INPw.*fac))];
% NC STATE COLDSTAGE
T_store_atd=[T_store_atd;NC_STATE_CS(4).DAT.Temp];
ns_store_atd=[ns_store_atd;NC_STATE_CS(4).DAT.INP.*fac];
method_store_atd=[method_store_atd;ones(size(NC_STATE_CS(4).DAT.INP.*fac))];

% 
% hold on;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% end of freezing assays (ATD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%










%--------------------------------------------------------------------------

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Argentina - NAUA24, NAUA25, AIDA18, AIDA19, 
% subplot(122);
T_store_ad=[];
ns_store_ad=[];
method_store_ad=[];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% impingers (AD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% find the surface area of aerosol for this experiment
if aerosol_true
    [SAE,MAE]=calc_aerosol_naua(DATA2,NAUA,24);
else
    ind=find(DATA2.exp==24);
    SAE=mean(DATA2.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE=mean(DATA2.MAE(ind)).*1e-6.*1e-3; % kg m^-3
end

if use_bet
    SAE=MAE.*30.555.*1000;
end

clear Nin1 Nin2;
% Bielefeld - NAUA24, Argentina
j=2;Temp=[];Nin_air=[];len1=length(BIELEFELD(j).DAT);
for i=1:len1
    Temp=[Temp;BIELEFELD(j).DAT(i).Temp];
    Nin_air=[Nin_air;BIELEFELD(j).DAT(i).INP_air];
end
res=0.1;
T=max(Temp):-res:min(Temp);
for i=1:length(T)
    ind=find(Temp>T(i)-res./2 & Temp<=T(i)+res./2);
    if length(ind)
        Nin1(i)=min(Nin_air(ind));
        Nin2(i)=max(Nin_air(ind));
    end
end
ind1=find(Nin1==0);ind2=find(Nin1~=0);Nin1(ind1)=interp1(ind2,Nin1(ind2),ind1,'linear','extrap');
ind1=find(Nin2==0);ind2=find(Nin2~=0);Nin2(ind1)=interp1(ind2,Nin2(ind2),ind1,'linear','extrap');
% Store variables:
T_store_ad=[T_store_ad;Temp];
ns_store_ad=[ns_store_ad;Nin_air./SAE];
method_store_ad=[method_store_ad;zeros(size(Nin_air))];


% CSU impinger - NAUA22 ATD
% Store variables:
T_store_ad=[T_store_ad;CSU_impinger(2).DAT.Temp];
ns_store_ad=[ns_store_ad;CSU_impinger(2).DAT.INPa./SAE];
method_store_ad=[method_store_ad;zeros(size(CSU_impinger(2).DAT.INPa./SAE))];

% FRIDGE impinger
% Store variables:
T_store_ad=[T_store_ad;FRANKFURT_FRIDGE_WI(2).DAT.Temp];
ns_store_ad=[ns_store_ad;FRANKFURT_FRIDGE_WI(2).DAT.INPair./SAE];
method_store_ad=[method_store_ad;zeros(size(FRANKFURT_FRIDGE_WI(2).DAT.INPair./SAE))];


% KIT COLDSTAGE
% Store variables:
T_store_ad=[T_store_ad;KIT_COLDSTAGE(2).DAT.Temp];
ns_store_ad=[ns_store_ad;KIT_COLDSTAGE(2).DAT.INPair./SAE];
method_store_ad=[method_store_ad;zeros(size(KIT_COLDSTAGE(2).DAT.INPair./SAE))];


% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=7:12
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
% Store variables:
T_store_ad=[T_store_ad;Temp(ind)];
ns_store_ad=[ns_store_ad;INP(ind)./SAE];
method_store_ad=[method_store_ad;zeros(size(INP(ind)./SAE))];


% Mainz acoustic levitator
% Store variables:
T_store_ad=[T_store_ad;Mainz_AL(6).DAT.Temp];
ns_store_ad=[ns_store_ad;Mainz_AL(6).DAT.INPa./SAE];
method_store_ad=[method_store_ad;zeros(size(Mainz_AL(6).DAT.INPa./SAE))];


% Weizmann
% Store variables:
T_store_ad=[T_store_ad;Weizmann(9).DAT.Temp];
ns_store_ad=[ns_store_ad;Weizmann(9).DAT.INPa.*1000./SAE];
method_store_ad=[method_store_ad;zeros(size(Weizmann(9).DAT.INPa.*1000./SAE))];

% TU Wien
% Store variables:
T_store_ad=[T_store_ad;TUWien(2).DAT.Temp];
ns_store_ad=[ns_store_ad;TUWien(2).DAT.INPa./SAE];
method_store_ad=[method_store_ad;zeros(size(TUWien(2).DAT.INPa./SAE))];

% NC STATE COLDSTAGE
% Store variables:
T_store_ad=[T_store_ad;NC_STATE_CS(2).DAT.Temp];
ns_store_ad=[ns_store_ad;NC_STATE_CS(2).DAT.INPair./SAE];
method_store_ad=[method_store_ad;zeros(size(NC_STATE_CS(2).DAT.INPair./SAE))];


% now put on AIDA expansion data
% find the surface area of aerosol for this experiment
if aerosol_true
    ind=find(DATA1.exp==18);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE1=mean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE1=mean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

    ind=find(DATA1.exp==19);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE2=mean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE2=mean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

else
    ind=find(DATA1.exp==18);
    SAE1=mean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE1=mean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3
    ind=find(DATA1.exp==19);
    SAE2=mean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE2=mean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3
end

if use_bet
    SAE1=MAE1.*30.555.*1000;
    SAE2=MAE2.*30.555.*1000;
end

% errorbar([KIT_AIDA(2).DAT.Temp; NaN; KIT_AIDA(3).DAT.Temp],...
%     [KIT_AIDA(2).DAT.INP./SAE1; NaN; KIT_AIDA(3).DAT.INP./SAE2],...
%     [KIT_AIDA(2).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(3).DAT.cilow_INP./SAE2],...
%     [KIT_AIDA(2).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(3).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% end of impingers (AD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% freezing assays (AD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
SSA=SAE./MAE;
if use_bet
    SSA=30.555.*1000;
end
wt=0.8794./100;
fac=1./(SSA.*wt.*1000).*1000;

clear Nin1 Nin2;
% Bielefeld - M1, Argentina soil dust
j=3;Temp=[];Nin_air=[];len1=length(BIELEFELD(j).DAT);
for i=1:len1
    Temp=[Temp;BIELEFELD(j).DAT(i).Temp];
    Nin_air=[Nin_air;BIELEFELD(j).DAT(i).INP_wat];
end
res=0.1;
T=max(Temp):-res:min(Temp);
for i=1:length(T)
    ind=find(Temp>T(i)-res./2 & Temp<=T(i)+res./2);
    if length(ind)
        Nin1(i)=min(Nin_air(ind));
        Nin2(i)=max(Nin_air(ind));
    end
end
ind1=find(Nin1==0);ind2=find(Nin1~=0);Nin1(ind1)=interp1(ind2,Nin1(ind2),ind1,'linear','extrap');
ind1=find(Nin2==0);ind2=find(Nin2~=0);Nin2(ind1)=interp1(ind2,Nin2(ind2),ind1,'linear','extrap');
% Store variables:
T_store_ad=[T_store_ad;Temp];
ns_store_ad=[ns_store_ad;Nin_air.*fac];
method_store_ad=[method_store_ad;ones(size(Nin_air))];


% CSU impinger - M1
% Store variables:
T_store_ad=[T_store_ad;CSU_impinger(3).DAT.Temp];
ns_store_ad=[ns_store_ad;CSU_impinger(3).DAT.INPw.*fac];
method_store_ad=[method_store_ad;ones(size(CSU_impinger(3).DAT.INPw.*fac))];

% FRIDGE mystery
% Store variables:
T_store_ad=[T_store_ad;FRANKFURT_FRIDGE_WS_M(1).DAT.Temp];
ns_store_ad=[ns_store_ad;FRANKFURT_FRIDGE_WS_M(1).DAT.INPair.*fac./1000];
method_store_ad=[method_store_ad;ones(size(FRANKFURT_FRIDGE_WS_M(1).DAT.INPair.*fac./1000))];


% KIT COLDSTAGE
% Store variables:
T_store_ad=[T_store_ad;KIT_COLDSTAGE(3).DAT.Temp];
ns_store_ad=[ns_store_ad;KIT_COLDSTAGE(3).DAT.INP.*fac];
method_store_ad=[method_store_ad;ones(size(KIT_COLDSTAGE(3).DAT.INP.*fac))];
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=13:21
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);
% Store variables:
T_store_ad=[T_store_ad;Temp(ind)];
ns_store_ad=[ns_store_ad;INP(ind).*fac];
method_store_ad=[method_store_ad;ones(size(INP(ind).*fac))];

% Mainz acoustic levitator
% Store variables:
T_store_ad=[T_store_ad;Mainz_AL(9).DAT.Temp];
ns_store_ad=[ns_store_ad;Mainz_AL(9).DAT.INPw.*fac];
method_store_ad=[method_store_ad;ones(size(Mainz_AL(9).DAT.INPw.*fac))];

% Weizmann
% Store variables:
T_store_ad=[T_store_ad;Weizmann(11).DAT.Temp];
ns_store_ad=[ns_store_ad;Weizmann(11).DAT.INPw.*fac];
method_store_ad=[method_store_ad;ones(size(Weizmann(11).DAT.INPw.*fac))];

% TU Wien
% Store variables:
T_store_ad=[T_store_ad;TUWien(3).DAT.Temp];
ns_store_ad=[ns_store_ad;TUWien(3).DAT.INPw.*fac];
method_store_ad=[method_store_ad;ones(size(TUWien(3).DAT.INPw.*fac))];

% NC STATE COLDSTAGE
% Store variables:
T_store_ad=[T_store_ad;NC_STATE_CS(3).DAT.Temp];
ns_store_ad=[ns_store_ad;NC_STATE_CS(3).DAT.INP.*fac];
method_store_ad=[method_store_ad;ones(size(NC_STATE_CS(3).DAT.INP.*fac))];

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% end of freezing assays (AD).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%




warning on;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Now fit curves
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ATD
ind=find(method_store_atd==0 & ns_store_atd>0);
ln_ns=log(ns_store_atd(ind));
P_imping_atd=polyfit(T_store_atd(ind),ln_ns,1);

ind=find(method_store_atd==1 & ns_store_atd>0);
ln_ns=log(ns_store_atd(ind));
P_vial_atd=polyfit(T_store_atd(ind),ln_ns,1);

figure
subplot(121);
T=235:270;
plot(T,exp(polyval(P_imping_atd,T)),'r.'); hold on
plot(T,exp(polyval(P_vial_atd,T)),'b.'); 
set(gca,'yscale','log');
% AD
ind=find(method_store_ad==0 & ns_store_ad>0);
ln_ns=log(ns_store_ad(ind));
P_imping_ad=polyfit(T_store_ad(ind),ln_ns,1);

ind=find(method_store_ad==1 & ns_store_ad>0);
ln_ns=log(ns_store_ad(ind));
P_vial_ad=polyfit(T_store_ad(ind),ln_ns,1);

subplot(122);
T=235:270;
plot(T,exp(polyval(P_imping_ad,T)),'r.'); hold on
plot(T,exp(polyval(P_vial_ad,T)),'b.'); 
set(gca,'yscale','log');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% end fit curves
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%




%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Now non-linear fit curves
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
opts=optimset('MaxFunEvals',100000,'MaxIter',10000,'Tolx',1e-8,'TolFun',1e-10);
% atd
T=T_store_atd;
c.method=method_store_atd;
c.ns_store=ns_store_atd;
ind=find(c.ns_store>0 & ~isnan(c.ns_store) & ~isnan(T) );
T=T(ind);
c.method=c.method(ind);
c.ns_store=c.ns_store(ind);
x_atd = lsqcurvefit(@(beta,T) nscurve(beta,T,c),...
    [P_imping_atd P_vial_atd 0.5 0.5],...
    T,log(c.ns_store));

% ad
T=T_store_ad;
c.method=method_store_ad;
c.ns_store=ns_store_ad;
ind=find(c.ns_store>0 & ~isnan(c.ns_store) & ~isnan(T));
T=T(ind);
c.method=c.method(ind);
c.ns_store=c.ns_store(ind);
x_ad = lsqcurvefit(@(beta,T) nscurve(beta,T,c),...
    [P_imping_ad P_vial_ad 1 .1],...
    T,log(c.ns_store));   


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%






T=240:270;
figure('name','analysis');
subplot(121);
ind=find(method_store_atd==0);
plot(T_store_atd(ind),ns_store_atd(ind),'r.');hold on;
ind=find(method_store_atd==1);
plot(T_store_atd(ind),ns_store_atd(ind),'b.');hold on;
set(gca,'yscale','log');

plot(T,x_atd(5).*exp(x_atd(1).*T+x_atd(2)) +...
    (x_atd(6)).*exp(x_atd(3).*T+x_atd(4)),'r');

plot(T,exp(x_atd(1).*T+x_atd(2)) +...
    exp(x_atd(3).*T+x_atd(4)),'b');
xlabel('Temperature, K');
title('ATD');
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
legend('impinger data','vial data','fit to impinger','fit to vials')


subplot(122);
ind=find(method_store_ad==0);
plot(T_store_ad(ind),ns_store_ad(ind),'r.');hold on;
ind=find(method_store_ad==1);
plot(T_store_ad(ind),ns_store_ad(ind),'b.');hold on;
set(gca,'yscale','log');

plot(T,x_ad(5).*exp(x_ad(1).*T+x_ad(2)) +...
    (x_ad(6)).*exp(x_ad(3).*T+x_ad(4)),'r');

plot(T,exp(x_ad(1).*T+x_ad(2)) +...
    exp(x_ad(3).*T+x_ad(4)),'b');
xlabel('Temperature, K');
title('AD');
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
legend('impinger data','vial data','fit to impinger','fit to vials')


function ns=nscurve(beta,T,c)


method1=c.method;

ns=zeros(size(method1));
a2=beta(1);
a1=beta(2);
a4=beta(3);
a3=beta(4);
f1=beta(5);  % fraction lost in impingers
f2=beta(6);  % fraction lost in impingers

ind=find(method1==1);
ns(ind)=log(exp(a1+a2.*T(ind))+...
    exp(a3+a4.*T(ind)));

ind=find(method1==0);
ns(ind)=log(f1.*exp(a1+a2.*T(ind))+...
    (f2).*exp(a3+a4.*T(ind)));







