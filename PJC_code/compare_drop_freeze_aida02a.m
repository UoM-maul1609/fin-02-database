% program to read data and compare drop freezing with AIDA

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

% need to compare:
% 1. Bielefeld
% 2. CSU impinger?
% 3. KIT AIDA
% 4. KIT COLDSTAGE
% 5. Leeds NIPI
% 6. Mainz AL?
% 7. NC COLDSTAGE
% 8. Frankfurt Fridge impinger / samples?

figure('name','drop freezing comparison');
% ATD- NAUA22, NAUA23, AIDA17, AIDA20

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
subplot(221);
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)],10),'r')


% CSU impinger - NAUA22 ATD
hold on;
errorbar(CSU_impinger(1).DAT.Temp,CSU_impinger(1).DAT.INPa,...
    CSU_impinger(1).DAT.cil_INPa,CSU_impinger(1).DAT.ciu_INPa,'g')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(1).DAT.Temp,FRANKFURT_FRIDGE_WI(1).DAT.INPair,...
    FRANKFURT_FRIDGE_WI(1).DAT.ciINPair,'b')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair],...
    [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(1).DAT.Temp ,KIT_COLDSTAGE(1).DAT.INPair,KIT_COLDSTAGE(1).DAT.ci_INPair,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=1:6
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind),ciINP(ind),'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(5).DAT.Temp,Mainz_AL(5).DAT.INPa,...
    Mainz_AL(5).DAT.ci_INPa,'k.-','linewidth',5,'markersize',40)
% Weizmann
errorbar(Weizmann(8).DAT.Temp,Weizmann(8).DAT.INPa.*1000,...
    Weizmann(8).DAT.ci_INPa.*1000,'g--','linewidth',5)


% TU Wien
errorbar(TUWien(1).DAT.Temp,TUWien(1).DAT.INPa,...
    TUWien(1).DAT.ci_INPa,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(1).DAT.Temp,NC_STATE_CS(1).DAT.INPair, ...
    NC_STATE_CS(1).DAT.ci_Tf,[],NC_STATE_CS(1).DAT.ci_Tf ,[],'r','r')
hold on;


set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
ylabel('Number of INP per m^3 in air');
xlabel('Temperature, K');
title('NAUA22 - ATD');

legend('Bielefeld','CSU impinger',...
    'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL','Weizmann',...
    'TU Wien','NC State CS');

%--------------------------------------------------------------------------

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Argentina - NAUA24, NAUA25, AIDA18, AIDA19, 
subplot(222);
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)],10),'r')


% CSU impinger - NAUA22 ATD
hold on;
errorbar(CSU_impinger(2).DAT.Temp,CSU_impinger(2).DAT.INPa,...
    CSU_impinger(2).DAT.cil_INPa,CSU_impinger(2).DAT.ciu_INPa,'g')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(2).DAT.Temp,FRANKFURT_FRIDGE_WI(2).DAT.INPair,...
    FRANKFURT_FRIDGE_WI(2).DAT.ciINPair,'b')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(3).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(4).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(3).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(4).DAT.INPair],...
    [FRANKFURT_FRIDGE_WS(3).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(4).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(2).DAT.Temp,KIT_COLDSTAGE(2).DAT.INPair,KIT_COLDSTAGE(2).DAT.ci_INPair,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=7:12
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind),ciINP(ind),'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(6).DAT.Temp,Mainz_AL(6).DAT.INPa,...
    Mainz_AL(6).DAT.ci_INPa,'k.-','linewidth',5,'markersize',40)


% Weizmann
errorbar(Weizmann(9).DAT.Temp,Weizmann(9).DAT.INPa.*1000,...
    Weizmann(9).DAT.ci_INPa.*1000,'g--','linewidth',5)

% TU Wien
errorbar(TUWien(2).DAT.Temp,TUWien(2).DAT.INPa,...
    TUWien(2).DAT.ci_INPa,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(2).DAT.Temp,NC_STATE_CS(2).DAT.INPair, ...
    NC_STATE_CS(2).DAT.ci_Tf,[],NC_STATE_CS(2).DAT.ci_Tf ,[],'r','r')
hold on;

set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
ylabel('Number of INP per m^3 in air');
xlabel('Temperature, K');
title('NAUA24 - Argentina');

legend('Bielefeld','CSU impinger',...
    'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL','Weizmann',...
    'TU Wien','NC State CS');



%--------------------------------------------------------------------------

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% M1
subplot(223);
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)],10),'r')
hold on;

% CSU impinger - M1
errorbar(CSU_impinger(3).DAT.Temp,CSU_impinger(3).DAT.INPw,...
    CSU_impinger(3).DAT.cil_INPw,CSU_impinger(3).DAT.ciu_INPw,'g')

% FRIDGE mystery
errorbar(FRANKFURT_FRIDGE_WS_M(1).DAT.Temp,FRANKFURT_FRIDGE_WS_M(1).DAT.INPair./1000,...
    FRANKFURT_FRIDGE_WS_M(1).DAT.ciINPair./1000,'b')
% 
% % FRIDGE samples
% errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(3).DAT.Temp ,KIT_COLDSTAGE(3).DAT.INP,KIT_COLDSTAGE(3).DAT.ci_INP,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=13:21
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind),ciINP(ind),'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(9).DAT.Temp,Mainz_AL(9).DAT.INPw,...
    Mainz_AL(9).DAT.ci_INPw,'k.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(11).DAT.Temp,Weizmann(11).DAT.INPw,...
    Weizmann(11).DAT.ci_INPw,'g--','linewidth',5)
% TU Wien
errorbar(TUWien(3).DAT.Temp,TUWien(3).DAT.INPw,...
    TUWien(3).DAT.ci_INPw,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(3).DAT.Temp,NC_STATE_CS(3).DAT.INP, ...
    NC_STATE_CS(3).DAT.ci_Tf,[],NC_STATE_CS(3).DAT.ci_Tf ,[],'r','r')
hold on;


set(gca,'yscale','log','ytick',10.^[0:1:13]);%grid on;
ylabel('Number of INP per litre in water');
xlabel('Temperature, K');
title('Mystery 1');

% legend('Bielefeld','CSU impinger',...
%     'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
%     'NC State CS');

legend('Bielefeld','CSU','Fridge','KIT Coldstage','Leeds NIPI','Mainz AL','Weizmann','TU Wien','NC State CS');

%--------------------------------------------------------------------------

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% M2
subplot(224);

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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)],10),'r')
hold on;

% CSU impinger - M2
errorbar(CSU_impinger(4).DAT.Temp,CSU_impinger(4).DAT.INPw,...
    CSU_impinger(4).DAT.cil_INPw,CSU_impinger(4).DAT.ciu_INPw,'g')

% FRIDGE mystery
errorbar(FRANKFURT_FRIDGE_WS_M(2).DAT.Temp,FRANKFURT_FRIDGE_WS_M(2).DAT.INPair./1000,...
    FRANKFURT_FRIDGE_WS_M(2).DAT.ciINPair./1000,'b')
% 
% % FRIDGE samples
% errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(4).DAT.Temp ,KIT_COLDSTAGE(4).DAT.INP,KIT_COLDSTAGE(4).DAT.ci_INP,'m')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=22:27
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind),ciINP(ind),'c')

% Mainz acoustic levitator
errorbar(Mainz_AL(10).DAT.Temp,Mainz_AL(10).DAT.INPw,...
    Mainz_AL(10).DAT.ci_INPw,'k.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(12).DAT.Temp,Weizmann(12).DAT.INPw,...
    Weizmann(12).DAT.ci_INPw,'g--','linewidth',5)
% TU Wien
errorbar(TUWien(4).DAT.Temp,TUWien(4).DAT.INPw,...
    TUWien(4).DAT.ci_INPw,'b--','linewidth',5)

% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(4).DAT.Temp,NC_STATE_CS(4).DAT.INP, ...
    NC_STATE_CS(4).DAT.ci_Tf,[],NC_STATE_CS(4).DAT.ci_Tf ,[],'r','r')
hold on;

set(gca,'yscale','log','ytick',10.^[0:1:13]);%grid on;
ylabel('Number of INP per litre in water');
xlabel('Temperature, K');
title('Mystery 2');

% legend('Bielefeld','CSU impinger',...
%     'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
%     'NC State CS');

legend('Bielefeld','CSU','Fridge','KIT Coldstage','Leeds NIPI','Mainz AL','Weizmann','TU Wien','NC State CS');





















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
errorbarxy(NC_STATE_CS(1).DAT.Temp,NC_STATE_CS(1).DAT.INPair./SAE, ...
    NC_STATE_CS(1).DAT.ci_Tf,[],NC_STATE_CS(1).DAT.ci_Tf ,[],'r','r')
hold on;

hold on;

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

errorbar([KIT_AIDA(1).DAT.Temp; NaN; KIT_AIDA(4).DAT.Temp],...
    [KIT_AIDA(1).DAT.INP./SAE1; NaN; KIT_AIDA(4).DAT.INP./SAE2],...
    [KIT_AIDA(1).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(4).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(1).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(4).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)


if plot_CFDC
    plot(CFDC_derived.CSU_A17.T,CFDC_derived.CSU_A17.ns,'c.','markersize',25);
    plot(CFDC_derived.CSU_A20.T,CFDC_derived.CSU_A20.ns,'c.','markersize',25);
    plot(CFDC_derived.ETH_A17.T,CFDC_derived.ETH_A17.ns,'m.','markersize',25);
    plot(CFDC_derived.ETH_A20.T,CFDC_derived.ETH_A20.ns,'m.','markersize',25);
end


set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end

xlabel('Temperature, K');
title('NAUA22 - ATD');

legend('Bielefeld','CSU impinger',...
    'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
    'Weizmann','TU Wien','NC State CS');

%--------------------------------------------------------------------------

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
errorbarxy(NC_STATE_CS(2).DAT.Temp,NC_STATE_CS(2).DAT.INPair./SAE, ...
    NC_STATE_CS(2).DAT.ci_Tf,[],NC_STATE_CS(2).DAT.ci_Tf ,[],'r','r')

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

set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
xlabel('Temperature, K');
title('NAUA24 - Argentina');

legend('Bielefeld','CSU impinger',...
    'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
    'Weizmann','TU Wien','NC State CS');



%--------------------------------------------------------------------------












figure('name','Impingers to Assays');

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
DAT=readkit_aida_aerosol01; % read the aida aerosol data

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
    CSU_impinger(1).DAT.cil_INPa./SAE,CSU_impinger(1).DAT.ciu_INPa./SAE,'r')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(1).DAT.Temp,FRANKFURT_FRIDGE_WI(1).DAT.INPair./SAE,...
    FRANKFURT_FRIDGE_WI(1).DAT.ciINPair./SAE,'r')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair]./SAE,...
    [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair]./SAE,'r')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(1).DAT.Temp ,KIT_COLDSTAGE(1).DAT.INPair./SAE,KIT_COLDSTAGE(1).DAT.ci_INPair./SAE,'r')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=1:6
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind)./SAE,ciINP(ind)./SAE,'r')

% Mainz acoustic levitator
errorbar(Mainz_AL(5).DAT.Temp,Mainz_AL(5).DAT.INPa./SAE,...
    Mainz_AL(5).DAT.ci_INPa./SAE,'r.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(8).DAT.Temp,Weizmann(8).DAT.INPa.*1000./SAE,...
    Weizmann(8).DAT.ci_INPa.*1000./SAE,'r-','linewidth',5)
% TU Wien
errorbar(TUWien(1).DAT.Temp,TUWien(1).DAT.INPa./SAE,...
    TUWien(1).DAT.ci_INPa./SAE,'r-','linewidth',5)
% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(1).DAT.Temp,NC_STATE_CS(1).DAT.INPair./SAE, ...
    NC_STATE_CS(1).DAT.ci_Tf,[],NC_STATE_CS(1).DAT.ci_Tf ,[],'r','r')

hold on;

hold on;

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

errorbar([KIT_AIDA(1).DAT.Temp; NaN; KIT_AIDA(4).DAT.Temp],...
    [KIT_AIDA(1).DAT.INP./SAE1; NaN; KIT_AIDA(4).DAT.INP./SAE2],...
    [KIT_AIDA(1).DAT.cilow_INP./SAE1;  NaN; KIT_AIDA(4).DAT.cilow_INP./SAE2],...
    [KIT_AIDA(1).DAT.cihigh_INP./SAE1; NaN; KIT_AIDA(4).DAT.cihigh_INP./SAE2],'linewidth',4,'markersize',10)

if plot_CFDC
    plot(CFDC_derived.CSU_A17.T,CFDC_derived.CSU_A17.ns,'c.','markersize',25);
    plot(CFDC_derived.CSU_A20.T,CFDC_derived.CSU_A20.ns,'c.','markersize',25);
    plot(CFDC_derived.ETH_A17.T,CFDC_derived.ETH_A17.ns,'m.','markersize',25);
    plot(CFDC_derived.ETH_A20.T,CFDC_derived.ETH_A20.ns,'m.','markersize',25);
end

set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
xlabel('Temperature, K');
title('ATD - impingers (red) and vials (blue)');

% legend('Bielefeld','CSU impinger',...
%     'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
%     'NC State CS');



% freezing assays.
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)].*fac,10),'b')
hold on;

% CSU impinger - M2
hold on;
errorbar(CSU_impinger(4).DAT.Temp,CSU_impinger(4).DAT.INPw.*fac,...
    CSU_impinger(4).DAT.cil_INPw.*fac,CSU_impinger(4).DAT.ciu_INPw.*fac,'b')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WS_M(2).DAT.Temp,FRANKFURT_FRIDGE_WS_M(2).DAT.INPair.*fac./1000,...
    FRANKFURT_FRIDGE_WS_M(2).DAT.ciINPair.*fac./1000,'b')
% 
% % FRIDGE samples
% errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(4).DAT.Temp ,KIT_COLDSTAGE(4).DAT.INP.*fac,KIT_COLDSTAGE(4).DAT.ci_INP.*fac,'b')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=22:27
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind).*fac,ciINP(ind).*fac,'b')

% Mainz acoustic levitator
errorbar(Mainz_AL(10).DAT.Temp,Mainz_AL(10).DAT.INPw.*fac,...
    Mainz_AL(10).DAT.ci_INPw.*fac,'b.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(12).DAT.Temp,Weizmann(12).DAT.INPw.*fac,...
    Weizmann(12).DAT.ci_INPw.*fac,'b-','linewidth',5)
% TU Wien
errorbar(TUWien(4).DAT.Temp,TUWien(4).DAT.INPw.*fac,...
    TUWien(4).DAT.ci_INPw.*fac,'b-','linewidth',5)
% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(4).DAT.Temp,NC_STATE_CS(4).DAT.INP.*fac, ...
    NC_STATE_CS(4).DAT.ci_Tf,[],NC_STATE_CS(4).DAT.ci_Tf ,[],'b','b')

hold on;










%--------------------------------------------------------------------------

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


% CSU impinger - NAUA22 ATD
hold on;
errorbar(CSU_impinger(2).DAT.Temp,CSU_impinger(2).DAT.INPa./SAE,...
    CSU_impinger(2).DAT.cil_INPa./SAE,CSU_impinger(2).DAT.ciu_INPa./SAE,'r')

% FRIDGE impinger
errorbar(FRANKFURT_FRIDGE_WI(2).DAT.Temp,FRANKFURT_FRIDGE_WI(2).DAT.INPair./SAE,...
    FRANKFURT_FRIDGE_WI(2).DAT.ciINPair./SAE,'r')

% FRIDGE samples
errorbar([FRANKFURT_FRIDGE_WS(3).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(4).DAT.Temp],...
    [FRANKFURT_FRIDGE_WS(3).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(4).DAT.INPair]./SAE,...
    [FRANKFURT_FRIDGE_WS(3).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(4).DAT.ciINPair]./SAE,'r')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(2).DAT.Temp,KIT_COLDSTAGE(2).DAT.INPair./SAE,KIT_COLDSTAGE(2).DAT.ci_INPair./SAE,'r')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=7:12
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INPair];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind)./SAE,ciINP(ind)./SAE,'r')

% Mainz acoustic levitator
errorbar(Mainz_AL(6).DAT.Temp,Mainz_AL(6).DAT.INPa./SAE,...
    Mainz_AL(6).DAT.ci_INPa./SAE,'r.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(9).DAT.Temp,Weizmann(9).DAT.INPa.*1000./SAE,...
    Weizmann(9).DAT.ci_INPa.*1000./SAE,'r-','linewidth',5)
% TU Wien
errorbar(TUWien(2).DAT.Temp,TUWien(2).DAT.INPa./SAE,...
    TUWien(2).DAT.ci_INPa./SAE,'r-','linewidth',5)
% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(2).DAT.Temp,NC_STATE_CS(2).DAT.INPair./SAE, ...
    NC_STATE_CS(2).DAT.ci_Tf,[],NC_STATE_CS(2).DAT.ci_Tf ,[],'r','r')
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

set(gca,'yscale','log','ytick',10.^[0:1:10]);%grid on;
if use_bet
    ylabel('n_{s,BET} (m^{-2})');
else
    ylabel('n_s (m^{-2})');
end
xlabel('Temperature, K');
title('Argentina - impingers (red) and vials (blue)');

% legend('Bielefeld','CSU impinger',...
%     'Fridge impinger','Fridge samples','KIT Coldstage','Leeds NIPI','Mainz AL',...
%     'NC State CS');




% freezing assays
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
patch([T T(end:-1:1)],smooth([Nin1 Nin2(end:-1:1)].*fac,10),'b')
hold on;

% CSU impinger - M1
% hold on;
errorbar(CSU_impinger(3).DAT.Temp,CSU_impinger(3).DAT.INPw.*fac,...
    CSU_impinger(3).DAT.cil_INPw.*fac,CSU_impinger(3).DAT.ciu_INPw.*fac,'b')

% FRIDGE mystery
errorbar(FRANKFURT_FRIDGE_WS_M(1).DAT.Temp,FRANKFURT_FRIDGE_WS_M(1).DAT.INPair.*fac./1000,...
    FRANKFURT_FRIDGE_WS_M(1).DAT.ciINPair.*fac./1000,'b')
% 
% % FRIDGE samples
% errorbar([FRANKFURT_FRIDGE_WS(1).DAT.Temp; NaN; FRANKFURT_FRIDGE_WS(2).DAT.Temp],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.INPair; NaN; FRANKFURT_FRIDGE_WS(2).DAT.INPair],...
%     [FRANKFURT_FRIDGE_WS(1).DAT.ciINPair;NaN; FRANKFURT_FRIDGE_WS(2).DAT.ciINPair],'y')

% KIT COLDSTAGE
errorbar(KIT_COLDSTAGE(3).DAT.Temp ,KIT_COLDSTAGE(3).DAT.INP.*fac,KIT_COLDSTAGE(3).DAT.ci_INP.*fac,'b')
 

% Leeds NIPI
Temp=[];INP=[];ciINP=[];
for i=13:21
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INP];
    ciINP=[ciINP;Leeds_NIPI(i).DAT.ci_INP];
end
[a,ind]=sort(Temp);
errorbar(Temp(ind),INP(ind).*fac,ciINP(ind).*fac,'b')

% Mainz acoustic levitator
errorbar(Mainz_AL(9).DAT.Temp,Mainz_AL(9).DAT.INPw.*fac,...
    Mainz_AL(9).DAT.ci_INPw.*fac,'b.-','linewidth',5,'markersize',40)

% Weizmann
errorbar(Weizmann(11).DAT.Temp,Weizmann(11).DAT.INPw.*fac,...
    Weizmann(11).DAT.ci_INPw.*fac,'b-','linewidth',5)
% TU Wien
errorbar(TUWien(3).DAT.Temp,TUWien(3).DAT.INPw.*fac,...
    TUWien(3).DAT.ci_INPw.*fac,'b-','linewidth',5)

% NC STATE COLDSTAGE
errorbarxy(NC_STATE_CS(3).DAT.Temp,NC_STATE_CS(3).DAT.INP.*fac, ...
    NC_STATE_CS(3).DAT.ci_Tf,[],NC_STATE_CS(3).DAT.ci_Tf ,[],'b','b')
hold on;


%--------------------------------------------------------------------------












