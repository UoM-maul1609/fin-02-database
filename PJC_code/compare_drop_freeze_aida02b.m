% program to read data and compare drop freezing with AIDA
warning off;
% read in the data
batch_fin02_01;

use_bet=true;
aerosol_true=true;
plot_CFDC=false;


if aerosol_true
    impingers;
end


% ATD- NAUA22, NAUA23, AIDA17, AIDA20



figure('name','NAUA impingers to AIDA expansions');

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
[DATA1,DATA2]=readkit_aida_aerosol02; % read the aida aerosol data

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

subplot(121);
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)]./SAE,10),'r')


% CSU impinger - NAUA22 ATD
hold on;
errorbar(CSU_impinger(1).DAT.Temp,CSU_impinger(1).DAT.INPa./SAE, ...
    CSU_impinger(1).DAT.cil_INPa./SAE,CSU_impinger(1).DAT.ciu_INPa./SAE,'g')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(1).DAT.Temp,FRANKFURT_FRIDGE_WI(1).DAT.INPair./SAE,...
    FRANKFURT_FRIDGE_WI(1).DAT.ciINPair./SAE,'b')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair]./SAE,...
    [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair]./SAE,'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(1).DAT.Temp ,KIT_COLDSTAGE(1).DAT.INPair./SAE,KIT_COLDSTAGE(1).DAT.ci_INPair./SAE,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=1:6
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind)./SAE,ciINP(ind)./SAE,'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(5).DAT.Temp,Mainz_AL(5).DAT.INPa./SAE,...
    Mainz_AL(5).DAT.ci_INPa./SAE,'k.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(8).DAT.Temp,Weizmann(8).DAT.INPa.*1000./SAE,...
    Weizmann(8).DAT.ci_INPa.*1000./SAE,'g--','linewidth',5)
% TU Wien
errorbar(TUWien(1).DAT.Temp,TUWien(1).DAT.INPa./SAE,...
    TUWien(1).DAT.ci_INPa./SAE,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbar(NC_STATE_CS(1).DAT.Temp,NC_STATE_CS(1).DAT.INPair./SAE, ...
    [],[],NC_STATE_CS(1).DAT.ci_Tf,NC_STATE_CS(1).DAT.ci_Tf ,'r')
hold on;

hold on;

% now put on AIDA expansion data
% find the surface area of aerosol for this experiment
if aerosol_true
    ind=find(DATA1.exp==17);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE1=nanmean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE1=nanmean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

    ind=find(DATA1.exp==20);
    [a,ind2]=sort(DATA1.TIME(ind));
    SAE2=nanmean(DATA1.SAE(ind(ind2(end)))).*1e-12.*1e6; % m^2 m^-3
    MAE2=nanmean(DATA1.MAE(ind(ind2(end)))).*1e-6.*1e-3; % kg m^-3

    % find the surface area of aerosol for this experiment
    [SAEn1,MAEn1]=calc_aerosol_naua(DATA2,NAUA,22);
    [SAEn2,MAEn2]=calc_aerosol_naua(DATA2,NAUA,23);
    
    
else
    ind=find(DATA1.exp==17);
    SAE1=nanmean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE1=nanmean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3
    ind=find(DATA1.exp==20);
    SAE2=nanmean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAE2=nanmean(DATA1.MAE(ind)).*1e-6.*1e-3; % kg m^-3

    ind=find(DATA2.exp==22);
    SAEn1=nanmean(DATA2.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAEn1=nanmean(DATA2.MAE(ind)).*1e-6.*1e-3; % kg m^-3

    ind=find(DATA2.exp==23);
    SAEn2=nanmean(DATA2.SAE(ind)).*1e-12.*1e6; % m^2 m^-3
    MAEn2=nanmean(DATA2.MAE(ind)).*1e-6.*1e-3; % kg m^-3

end


if use_bet
    SAE1=MAE1.*27.705.*1000;
    SAE2=MAE2.*27.705.*1000;
    SAEn1=MAEn1.*27.705.*1000;
    SAEn2=MAEn2.*27.705.*1000;
end

errorbar([KIT_AIDA(1).DAT.Temp; NaN; KIT_AIDA(4).DAT.Temp],...
    [KIT_AIDA(1).DAT.INP./SAE1; NaN; KIT_AIDA(4).DAT.INP./SAE2],...
    [KIT_AIDA(1).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(4).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(1).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(4).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)

% save:
KIT_AIDA_atd.T=[KIT_AIDA(1).DAT.Temp; NaN; KIT_AIDA(4).DAT.Temp];
KIT_AIDA_atd.ns=[[KIT_AIDA(1).DAT.INP./SAE1; NaN; KIT_AIDA(4).DAT.INP./SAE2],...
    [KIT_AIDA(1).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(4).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(1).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(4).DAT.cihigh_INP./SAE2]];



set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end

xlabel('Temperature, K');
title('NAUA22 - ATD');


probes={'BINARY','NCSU-CS',...
    'FRIDGE-IMM(I)','FRIDGE-IMM(F)','KIT-CS','{\mu}L-NIPI','M-AL',...
    'WISDOM','VODCA','NCSU-CS','AIDA',...
    'CFDC-CSU','PINC-ETHZ','SPIN-TROPOS','SPIN-MIT','INKA','CFDC-TAMU','CIC-PNNL'};

%--------------------------------------------------------------------------
f=gcf;
[CSU_CFDC_atd,ETH_INC_atd,KIT_INKA_atd,Leipzig_SPIN_atd,...
    MIT_SPIN_atd,PNNL_CFDC_atd,TAMU_CFDC_atd]=plot_CFDC_scans('atd',CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
    PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2,probes(end-6:end));
figure(f);
% 
[CSU_CFDC_atd,ETH_INC_atd,KIT_INKA_atd,Leipzig_SPIN_atd,...
    MIT_SPIN_atd,PNNL_CFDC_atd,TAMU_CFDC_atd]=plot_CFDCs('atd',CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
    PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2);

legend(probes);



%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Argentina - NAUA24, NAUA25, AIDA18, AIDA19, 
subplot(122);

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

clear SAE1 SAE2;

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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)]./SAE,10),'r')


% CSU impinger - NAUA24 Arg
hold on;
errorbar(CSU_impinger(2).DAT.Temp,CSU_impinger(2).DAT.INPa./SAE,...
    CSU_impinger(2).DAT.cil_INPa./SAE,CSU_impinger(2).DAT.ciu_INPa./SAE,'g')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(2).DAT.Temp,FRANKFURT_FRIDGE_WI(2).DAT.INPair./SAE,...
    FRANKFURT_FRIDGE_WI(2).DAT.ciINPair./SAE,'b')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(3).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(4).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(3).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(4).DAT.INPair]./SAE,...
    [FRANKFURT_FRIDGE_WS(3).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(4).DAT.ciINPair]./SAE,'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(2).DAT.Temp,KIT_COLDSTAGE(2).DAT.INPair./SAE,KIT_COLDSTAGE(2).DAT.ci_INPair./SAE,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=7:12
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind)./SAE,ciINP(ind)./SAE,'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(6).DAT.Temp,Mainz_AL(6).DAT.INPa./SAE,...
    Mainz_AL(6).DAT.ci_INPa./SAE,'k.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(9).DAT.Temp,Weizmann(9).DAT.INPa.*1000./SAE,...
    Weizmann(9).DAT.ci_INPa.*1000./SAE,'g--','linewidth',5)
% TU Wien
errorbar(TUWien(2).DAT.Temp,TUWien(2).DAT.INPa./SAE,...
    TUWien(2).DAT.ci_INPa./SAE,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbar(NC_STATE_CS(2).DAT.Temp,NC_STATE_CS(2).DAT.INPair./SAE, ...
    [],[],NC_STATE_CS(2).DAT.ci_Tf,NC_STATE_CS(2).DAT.ci_Tf ,'r')


hold on;

hold on;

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

errorbar([KIT_AIDA(2).DAT.Temp; NaN; KIT_AIDA(3).DAT.Temp],...
    [KIT_AIDA(2).DAT.INP./SAE1; NaN; KIT_AIDA(3).DAT.INP./SAE2],...
    [KIT_AIDA(2).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(3).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(2).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(3).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)

% save:
KIT_AIDA_ad.T=[KIT_AIDA(2).DAT.Temp; NaN; KIT_AIDA(3).DAT.Temp];
KIT_AIDA_ad.ns=[[KIT_AIDA(2).DAT.INP./SAE1; NaN; KIT_AIDA(3).DAT.INP./SAE2],...
    [KIT_AIDA(2).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(3).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(2).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(3).DAT.cihigh_INP./SAE2]];

set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
xlabel('Temperature, K');
title('NAUA24 - Argentina');




%--------------------------------------------------------------------------
f=gcf;
[CSU_CFDC_ad,ETH_INC_ad,KIT_INKA_ad,Leipzig_SPIN_ad,...
    MIT_SPIN_ad,PNNL_CFDC_ad,TAMU_CFDC_ad]=plot_CFDC_scans('ad',CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
    PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2,probes(end-6:end));

figure(f)
[CSU_CFDC_ad,ETH_INC_ad,KIT_INKA_ad,Leipzig_SPIN_ad,...
    MIT_SPIN_ad,PNNL_CFDC_ad,TAMU_CFDC_ad]=plot_CFDCs('ad',CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
    PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2);

legend(probes);


compare_CFDCs_and_drop(P_imping_atd,CSU_CFDC_atd,ETH_INC_atd,KIT_INKA_atd,...
    Leipzig_SPIN_atd,MIT_SPIN_atd,PNNL_CFDC_atd,TAMU_CFDC_atd,KIT_AIDA_atd,probes(end-6:end))
h=refline(1,0);set(h,'color','k','linewidth',4,'linestyle','--');
xlabel('drop freezing techniques, n_s (m^{-2})');
ylabel('dry dispersion techniques, n_s (m^{-2})');
grid on;

compare_CFDCs_and_drop(P_imping_ad,CSU_CFDC_ad,ETH_INC_ad,KIT_INKA_ad,...
    Leipzig_SPIN_ad,MIT_SPIN_ad,PNNL_CFDC_ad,TAMU_CFDC_ad,KIT_AIDA_ad,probes(end-6:end))
h=refline(1,0);set(h,'color','k','linewidth',4,'linestyle','--');
xlabel('drop freezing techniques, n_s (m^{-2})');
ylabel('dry dispersion techniques, n_s (m^{-2})');
grid on;

warning on;









