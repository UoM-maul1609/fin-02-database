% program to plot out data for comparisons

figure('name','Blind data - ns');


% first lets read in the aerosol data for the NAUA22, 23, 24, 25
cd readscripts/;
[DATA1,DATA2]=readkit_aida_aerosol02;

reftime=[datenum(2015,3,24,07,30,0) datenum(2015,3,24,11,40,0) ...
    datenum(2015,3,25,07,48,0) datenum(2015,3,25,11,30,0)];
times=[datenum(2015,3,24,8,37,38) datenum(2015,3,24,10,44,46);
    datenum(2015,3,24,11,40,00) datenum(2015,3,24,19,30,00);
    datenum(2015,3,25,8,56,01) datenum(2015,3,25,10,58,27); 
    datenum(2015,3,25,11,30,00) datenum(2015,3,25,19,00,00)];
naua=22:25;
aida=17:20;
SAE=zeros(4,1);
for i=1:length(naua)
    ind=find(DATA2.exp==naua(i));
    ind1=find(DATA2.TIME(ind)>=86400.*(times(i,1)-reftime(i)) & ... 
            DATA2.TIME(ind)<=86400.*(times(i,2)-reftime(i)) );
    ind=ind(ind1);
    SAE(i)=mean(DATA2.SAE(ind)).*1e-12.*1e6;
end



% for CFDCs: CFDC-CSU, INKA, CIC-PNNL, SPIN-MIT, TA&M, PIMCA_PINC
TIME=[];
SAE11=[];
for i=1:length(naua)
    ind=find(DATA2.exp==naua(i));
    [a,ind1]=sort(DATA2.TIME(ind));
    ind=ind(ind1);
    TIME=[TIME,DATA2.TIME(ind)'./86400+reftime(i)];
    SAE11=[SAE11,DATA2.SAE(ind)'];
end
    
    
% CSU
csr=[3 6]; % CFDC data of interest
csrt=[1 4]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(CSU_CFDC(csr(j)).DAT)
        CSU_CFDC(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            CSU_CFDC(csr(j)).DAT(k).Time./86400+floor(reftime(csrt(j))),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end

% INKA
csr=[3 6]; % CFDC data of interest
csrt=[2 4]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(KIT_INKA(csr(j)).DAT)
        KIT_INKA(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            KIT_INKA(csr(j)).DAT(k).Time./86400+floor(reftime(csrt(j))),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end

% PNNL
csr=[1 2]; % CFDC data of interest
csrt=[1 2 2]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(PNNL_CFDC(csr(j)).DAT)
        PNNL_CFDC(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            PNNL_CFDC(csr(j)).DAT(k).Time./86400+...
            floor(reftime(csrt(k)+2*(j-1))),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end
% MIT-SPIN
csr=[3 4]; % CFDC data of interest
csrt=[2 4]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(MIT_SPIN(csr(j)).DAT)
        MIT_SPIN(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            MIT_SPIN(csr(j)).DAT(k).Time./86400+floor(reftime(csrt(j))),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end
% TAMU
csr=[3 6]; % CFDC data of interest
csrt=[2 4]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(TAMU_CFDC(csr(j)).DAT)
        TAMU_CFDC(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            TAMU_CFDC(csr(j)).DAT(k).Time./86400+floor(reftime(csrt(j))),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end
% ETH
csr=[2 5]; % CFDC data of interest
csrt=[2 4]; % corresponding aerosol data - indexes ref time
for j=1:2
    for k=1:length(ETH_INC(csr(j)).DAT)
        ETH_INC(csr(j)).DAT(k).SAE=interp1(TIME,...
            SAE11.*1e-12.*1e6,...
            ETH_INC(csr(j)).DAT(k).Time./86400+reftime(csrt(j)),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end


% for AIDA
reftime_aida=[datenum(2015,3,24,12,13,0) datenum(2015,3,24,19,07,0) ...
    datenum(2015,3,25,12,07,0) datenum(2015,3,25,19,01,0)];

TIME=[];
SAE11=[];
for i=1:length(aida)
    ind=find(DATA1.exp==aida(i));
    [a,ind1]=sort(DATA1.TIME(ind));
    ind=ind(ind1);
    TIME=[TIME,DATA1.TIME(ind)'./86400+reftime_aida(i)];
    SAE11=[SAE11,DATA1.SAE(ind)'];
end
% AIDA
csr=[1 2 3 4]; % AIDA data of interest
csrt=[1 2 3 4]; % corresponding aerosol data - indexes ref time
for j=1:4
    for k=1:length(KIT_AIDA(csr(j)).DAT)
        KIT_AIDA(csr(j)).DAT(k).SAE=interp1(TIME ,...
            SAE11.*1e-12.*1e6,...
            KIT_AIDA(csr(j)).DAT(k).Time./86400+reftime_aida(csrt(j)),'nearest',...
            SAE11(end).*1e-12.*1e6);
    end
end



cd ..;









% Bielefeld - +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% The first file is FIN02-2015-03-24_BINARY_FIN02-22-E_r00.txt
% which is NAUA 22 - ATD
subplot(1,2,1);
iplt1=1;
iplt2_min=1;
iplt2_max=length(BIELEFELD(iplt1).DAT);

errorbar(cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).Temp), ...
    cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).INP_air)./SAE(1),...
    cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).ci_INP_air)./SAE(1),...
    'o','markersize',6,...
    'color',[73 44 99]./100,...
    'markeredgecolor',[73 44 99]./100,...
    'capsize',0);

set(gca,'Color',[0.8 0.8 0.8]);
grid on;
set(gca,'YMinorGrid','off');
set(gca,'GridColor',[1 1 1])
set(gca,'GridAlpha',1)
set(gca,'yscale','log')
set(gca,'YTick',10.^[0:1:15]);
ylim([1e3 10^13]);

xlabel('Temperature (K)')
ylabel('n_{s, geo} (m^{-2})');
text(0.025,0.975,'(a) ATD NAUA 22 / 23 and AIDA 17 / 20',...
    'units','normalized','fontsize',14);
hold on;
%--------------------------------------------------------------------------



% KIT Coldstage - +++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_KIT_ColdStage_NAUA_22-G.txt
iplt1=1;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
iplt2=1;
errorbar(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).INPair./SAE(1), ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).ci_INPair./SAE(1), ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).ci_INPair./SAE(1),...
    'd','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[52.6 29.1 7.6]./100,...
    'color',[52.6 29.1 7.6]./100,...
    'capsize',0,...
    'markerfacecolor',[52.6 29.1 7.6]./100);
%--------------------------------------------------------------------------


% NCSU-CS Coldstage - +++++++++++++++++++++++++++++++++++++++++++++++++++++
% First file is FIN02-22-H.txt
iplt1=1;
iplt2_max=length(NC_STATE_CS(iplt1).DAT);
errorbar(NC_STATE_CS(iplt1).DAT(iplt2_max).Temp, ...
    NC_STATE_CS(iplt1).DAT(iplt2_max).INPair./SAE(1),...
    [],[],NC_STATE_CS(iplt1).DAT(iplt2_max).ci_Tf2,...
    NC_STATE_CS(iplt1).DAT(iplt2_max).ci_Tf2,...
    'd','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[46 81 21]./100,...
    'color',[46 81 21]./100,...
    'capsize',0,...
    'markerfacecolor',[65 100 45]./100);

%--------------------------------------------------------------------------



% Mainz acoustic levitator+++++++++++++++++++++++++++++++++++++++++++++++++
% 5th file MZAL-FIN02-22-D.tx
iplt1=5;
iplt1_max=length(Mainz_AL);
iplt2_max=length(Mainz_AL(iplt1).DAT);
iplt2=1;
errorbar(Mainz_AL(iplt1).DAT(iplt2).Temp, ...
    Mainz_AL(iplt1).DAT(iplt2).INPa./SAE(1), ...
    Mainz_AL(iplt1).DAT(iplt2).ci_INPa./SAE(1), ...
    Mainz_AL(iplt1).DAT(iplt2).ci_INPa./SAE(1),...
    's','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[86.9 6.2 7.4]./100,...
    'color',[86.9 6.2 7.4]./100,...
    'capsize',0);
%--------------------------------------------------------------------------




% Leeds NIPI - first 6 files are fin02-2015-03-24_22+++++++++++++++++++++++
iplt1=1;
iplt1_max=length(Leeds_NIPI);
iplt2_min=1;
iplt2_max=6;
%length(Leeds_NIPI(iplt1).DAT);
Temp=[];INP=[];ci_INP=[];
for i=iplt2_min:iplt2_max
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ci_INP=[ci_INP;Leeds_NIPI(i).DAT.ci_INPair];
end
errorbar(Temp,INP./SAE(1),ci_INP./SAE(1),...
    'o','markersize',6,'color',[50.7 74.2 46.8]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------


% VODCA++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 1st file FIN02_22_TU_Wien.txt
iplt1=1;
iplt1_max=length(TUWien);
iplt2_max=length(TUWien(iplt1).DAT);
iplt2=1;
errorbar(TUWien(iplt1).DAT(iplt2).Temp, ...
    TUWien(iplt1).DAT(iplt2).INPa./SAE(1), ...
    TUWien(iplt1).DAT(iplt2).ci_INPa./SAE(1), ...
    TUWien(iplt1).DAT(iplt2).ci_INPa./SAE(1),...
    '^','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[93.8 75 17.8]./100,...
    'color',[93.8 75 17.8]./100,...
    'markerfacecolor',[93.8 75 17.8]./100,...
    'capsize',0);
%--------------------------------------------------------------------------


% WISDOM+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 8th file FIN02_22.txt
iplt1=8;
iplt1_max=length(Weizmann);
iplt2_max=length(Weizmann(iplt1).DAT);
iplt2=1;
errorbar(Weizmann(iplt1).DAT(iplt2).Temp, ...
    Weizmann(iplt1).DAT(iplt2).INPa.*1000./SAE(1), ...
    Weizmann(iplt1).DAT(iplt2).ci_INPa.*1000./SAE(1), ...
    Weizmann(iplt1).DAT(iplt2).ci_INPa.*1000./SAE(1),...
    'o','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[86.9 5.1 5.3]./100,...
    'color',[86.9 5.1 5.3]./100,...
    'markerfacecolor',[86.9 5.1 5.3]./100,...
    'capsize',0);
%--------------------------------------------------------------------------


% CSU impinger - 1st to 2nd files++++++++++++++++++++++++++++++++++++++++++
% 1st CSU impinger sample FIN02-22-A Tom Hill.txt
iplt1=1;
iplt2_max=length(CSU_impinger(iplt1).DAT);
iplt2=1;    
errorbar(CSU_impinger(iplt1).DAT(iplt2).Temp, ...
    CSU_impinger(iplt1).DAT(iplt2).INPa./SAE(1), ...
    CSU_impinger(iplt1).DAT(iplt2).cil_INPa./SAE(1), ...
    CSU_impinger(iplt1).DAT(iplt2).ciu_INPa./SAE(1),...
    'o','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[24.9 43.6 73.9]./100,...
    'color',[24.9 43.6 73.9]./100,...
    'markerfacecolor',[24.9 43.6 73.9]./100,...
    'capsize',0);
%--------------------------------------------------------------------------



% Frankfurt fridge-imm+++++++++++++++++++++++++++++++++++++++++++++++++++++
errorbar(FRANKFURT_FRIDGE_WS(1).DAT(1).Temp,...
    FRANKFURT_FRIDGE_WS(1).DAT(1).INPair./SAE(1),...
    FRANKFURT_FRIDGE_WS(1).DAT(1).ciINPair./SAE(1),...
    'x','markersize',6,'color',...
    [24.9 43.6 73.9]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------



% CSU CFDC - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
iplt1=3;
iplt2_min=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
Temp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(CSU_CFDC(iplt1).DAT(iplt2).SSw>=4 &CSU_CFDC(iplt1).DAT(iplt2).SSw<4.5 & ...
        CSU_CFDC(iplt1).DAT(iplt2).Break_Flag==0);
    Temp=[Temp,mean(CSU_CFDC(iplt1).DAT(iplt2).Temp(ind)+273.15)];
    INPa=[INPa,mean(CSU_CFDC(iplt1).DAT(iplt2).INP_165(ind))];
    ci_INPa=[ci_INPa,mean(CSU_CFDC(iplt1).DAT(iplt2).UnINP165(ind))];
    SAE11=[SAE11,mean(CSU_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,...
    's','markersize',6,...
    'markeredgecolor',[59 229 127]./255,...
    'color',[59 229 127]./255,...
    'markerfacecolor',[59 229 127]./255,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------



% KIT-INKA - 4th+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_INKA_N_23_BlindA.txt - NAUA 23 is the same as 22
iplt1=1;
iplt2_min=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for j=3:3
    iplt2_max=length(KIT_INKA(j).DAT);
    for iplt2=iplt2_min:iplt2_max
        ind=find(KIT_INKA(j).DAT(iplt2).SSw>0 );
        Temp=[Temp,mean(KIT_INKA(j).DAT(iplt2).Temp(ind))];
        ciTemp=[ciTemp,mean(KIT_INKA(j).DAT(iplt2).ciTemp(ind))];
        INPa=[INPa,mean(KIT_INKA(j).DAT(iplt2).INPconc(ind))];
        ci_INPa=[ci_INPa,mean(KIT_INKA(j).DAT(iplt2).ciINPconc(ind))];
        SAE11=[SAE11,mean(KIT_INKA(j).DAT(iplt2).SAE(ind))];
    end
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    's','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------

 
% PNNL+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_INKA_N_23_BlindA.txt - NAUA 23 is the same as 22
iplt1=1;
iplt2_min=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=iplt2_min:iplt2_max
    ind=find(PNNL_CFDC(iplt1).DAT(iplt2).SSw>0 );
    Temp=[Temp,PNNL_CFDC(iplt1).DAT(iplt2).Temp(ind)];
    ciTemp=[ciTemp,KIT_INKA(iplt1).DAT(iplt2).ciTemp(ind)];
    INPa=[INPa,PNNL_CFDC(iplt1).DAT(iplt2).INPconc(ind)];
    ci_INPa=[ci_INPa,PNNL_CFDC(iplt1).DAT(iplt2).ciINPconc(ind)];
    SAE11=[SAE11,mean(PNNL_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    'd','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------

% SPIN-MIT+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Leipzig SPIN missing NAUA22?
% 3rd file is FIN02-2015-03-24_SPIN1_blind_NAUA_1.txt
iplt1=3;
iplt2_min=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(MIT_SPIN(iplt1).DAT(iplt2).SSw>0);
    Temp=[Temp,mean(MIT_SPIN(iplt1).DAT(iplt2).Temp(ind))];
    ciTemp=[ciTemp,mean(MIT_SPIN(iplt1).DAT(iplt2).ciTemp(ind))];
    INPa=[INPa,mean(MIT_SPIN(iplt1).DAT(iplt2).INPconc(ind))];
    ci_INPa=[ci_INPa,mean(MIT_SPIN(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(MIT_SPIN(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    '^','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------

% TAMU+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 3rd file 150324NAUAcomp2_V2.csv
iplt1=3;
iplt2_min=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
Temp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(TAMU_CFDC(iplt1).DAT(iplt2).SSw>0 & ...
        TAMU_CFDC(iplt1).DAT(iplt2).Break_Flag==0);
    Temp=[Temp,mean(TAMU_CFDC(iplt1).DAT(iplt2).Temp(ind))];
    INPa=[INPa,mean(TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu(ind))];
    ci_INPa=[ci_INPa,mean(TAMU_CFDC(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(TAMU_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,...
    'o','markersize',10,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------



% ETH++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 2nd is FIN02-2015-03-24_PINC_Blind2@NAUA-23.txt
iplt1=2;
iplt2_min=1;
iplt2_max=length(ETH_INC(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(ETH_INC(iplt1).DAT(iplt2).SSw>0);
    Temp=[Temp,mean(ETH_INC(iplt1).DAT(iplt2).Temp(ind))];
    ciTemp=[ciTemp,mean(ETH_INC(iplt1).DAT(iplt2).ciTemp(ind))];
    INPa=[INPa,mean(ETH_INC(iplt1).DAT(iplt2).INPconc(ind))];
    ci_INPa=[ci_INPa,mean(ETH_INC(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(ETH_INC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    'd','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'markerfacecolor',[0 0 0]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------

% AIDA+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_AIDA_AIDA_FIN02_17.txt	
% FIN02-2015-03-24_AIDA_AIDA_FIN02_18.txt	
% FIN02-2015-03-25_AIDA_AIDA_FIN02_19.txt
% FIN02-2015-03-25_AIDA_AIDA_FIN02_20.txt
iplt1=1;
Temp=[];
ciTemp1=[];
ciTemp2=[];
INPa=[];
ci_INPa=[];
ci_INPb=[];
SAE11=[];

for j=[1 4]
    iplt2_min=1;
    iplt2_max=length(KIT_AIDA(iplt1).DAT);
    for iplt2=iplt2_min:iplt2_max
%         ind=find(KIT_AIDA(j).DAT(iplt2).SSw>0);
        ind=1:length(KIT_AIDA(j).DAT(iplt2).SSw);
        Temp=[Temp,(KIT_AIDA(j).DAT(iplt2).Temp(ind))'];
        ciTemp1=[ciTemp1,(KIT_AIDA(j).DAT(iplt2).ciupper_Temp(ind)-...
            KIT_AIDA(j).DAT(iplt2).Temp(ind))'];
        ciTemp2=[ciTemp2,(KIT_AIDA(j).DAT(iplt2).Temp(ind)-...
            KIT_AIDA(j).DAT(iplt2).cilower_Temp(ind))'];
        INPa=[INPa,(KIT_AIDA(j).DAT(iplt2).INP(ind))'];
        ci_INPa=[ci_INPa,(KIT_AIDA(j).DAT(iplt2).cihigh_INP(ind)-...
            KIT_AIDA(j).DAT(iplt2).INP(ind))'];
        ci_INPb=[ci_INPb,(KIT_AIDA(j).DAT(iplt2).INP(ind)-...
            KIT_AIDA(j).DAT(iplt2).cilow_INP(ind))'];
        SAE11=[SAE11,(KIT_AIDA(j).DAT(iplt2).SAE(ind))'];
    end
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPb./SAE11,ciTemp2,ciTemp1,...
    's','markersize',6,...
    'markeredgecolor',[50 50 50]./100,...
    'color',[50 50 50]./100,...
    'markerfacecolor',[50 50 50]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------




lh=legend({'BINARY','KIT-CS','NCSU-CS','M-AL','NIPI','VODCA',...
    'WISDOM','IS','FRIDGE-IMM','CFDC-CSU','INKA','CIC-PNNL',...
    'SPIN-MIT','TA&M','PIMCA-PINC','KIT-AIDA'})
legend boxoff;


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Now Arg Soil
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Bielefeld - +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% The first file is FIN02-2015-03-25_BINARY_FIN02-24-E_r00.txt
% which is NAUA 24 - Argentina
subplot(1,2,2);
iplt1=2;
iplt2_min=1;
iplt2_max=length(BIELEFELD(iplt1).DAT);

errorbar(cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).Temp), ...
    cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).INP_air)./SAE(3),...
    cat(1,BIELEFELD(iplt1).DAT(iplt2_min:iplt2_max).ci_INP_air)./SAE(3),...
    'o','markersize',6,...
    'color',[73 44 99]./100,...
    'markeredgecolor',[73 44 99]./100,...
    'capsize',0);

set(gca,'Color',[0.8 0.8 0.8]);
grid on;
set(gca,'YMinorGrid','off');
set(gca,'GridColor',[1 1 1])
set(gca,'GridAlpha',1)
set(gca,'yscale','log')
set(gca,'YTick',10.^[0:1:15]);
ylim([1e3 10^13]);

xlabel('Temperature (K)')
ylabel('n_{s, geo} (m^{-2})');
text(0.025,0.975,'(b) Argentina Soil Dust NAUA 24 / 25 and AIDA 18 / 19',...
    'units','normalized','fontsize',14);
hold on;
%--------------------------------------------------------------------------



% KIT Coldstage - +++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-25_KIT_ColdStage_NAUA_24-G.txt
iplt1=2;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
iplt2=1;
errorbar(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).INPair./SAE(3), ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).ci_INPair./SAE(3), ...
    KIT_COLDSTAGE(iplt1).DAT(iplt2).ci_INPair./SAE(3),...
    'd','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[52.6 29.1 7.6]./100,...
    'color',[52.6 29.1 7.6]./100,...
    'capsize',0,...
    'markerfacecolor',[52.6 29.1 7.6]./100);
%--------------------------------------------------------------------------


% NCSU-CS Coldstage - +++++++++++++++++++++++++++++++++++++++++++++++++++++
% Second file is FIN02-24-H.txt
iplt1=2;
iplt2_max=length(NC_STATE_CS(iplt1).DAT);
errorbar(NC_STATE_CS(iplt1).DAT(iplt2_max).Temp, ...
    NC_STATE_CS(iplt1).DAT(iplt2_max).INPair./SAE(3),...
    [],[],NC_STATE_CS(iplt1).DAT(iplt2_max).ci_Tf2,...
    NC_STATE_CS(iplt1).DAT(iplt2_max).ci_Tf2,...
    'd','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[46 81 21]./100,...
    'color',[46 81 21]./100,...
    'capsize',0,...
    'markerfacecolor',[65 100 45]./100);

%--------------------------------------------------------------------------



% Mainz acoustic levitator+++++++++++++++++++++++++++++++++++++++++++++++++
% 6th file MZAL-FIN02-24-D.tx
iplt1=6;
iplt1_max=length(Mainz_AL);
iplt2_max=length(Mainz_AL(iplt1).DAT);
iplt2=1;
errorbar(Mainz_AL(iplt1).DAT(iplt2).Temp, ...
    Mainz_AL(iplt1).DAT(iplt2).INPa./SAE(3), ...
    Mainz_AL(iplt1).DAT(iplt2).ci_INPa./SAE(3), ...
    Mainz_AL(iplt1).DAT(iplt2).ci_INPa./SAE(3),...
    's','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[86.9 6.2 7.4]./100,...
    'color',[86.9 6.2 7.4]./100,...
    'capsize',0);
%--------------------------------------------------------------------------




% Leeds NIPI - second 6 files are fin02-2015-03-25_24++++++++++++++++++++++
iplt1=1;
iplt1_max=length(Leeds_NIPI);
iplt2_min=7;
iplt2_max=12;
%length(Leeds_NIPI(iplt1).DAT);
Temp=[];INP=[];ci_INP=[];
for i=iplt2_min:iplt2_max
    Temp=[Temp;Leeds_NIPI(i).DAT.Temp+273.15];
    INP=[INP;Leeds_NIPI(i).DAT.INPair];
    ci_INP=[ci_INP;Leeds_NIPI(i).DAT.ci_INPair];
end
errorbar(Temp,INP./SAE(3),ci_INP./SAE(3),...
    'o','markersize',6,'color',[50.7 74.2 46.8]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------


% VODCA++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 2nd file FIN02_24_TU_Wien.txt
iplt1=2;
iplt1_max=length(TUWien);
iplt2_max=length(TUWien(iplt1).DAT);
iplt2=1;
errorbar(TUWien(iplt1).DAT(iplt2).Temp, ...
    TUWien(iplt1).DAT(iplt2).INPa./SAE(3), ...
    TUWien(iplt1).DAT(iplt2).ci_INPa./SAE(3), ...
    TUWien(iplt1).DAT(iplt2).ci_INPa./SAE(3),...
    '^','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[93.8 75 17.8]./100,...
    'color',[93.8 75 17.8]./100,...
    'markerfacecolor',[93.8 75 17.8]./100,...
    'capsize',0);
%--------------------------------------------------------------------------


% WISDOM+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 9th file FIN02_24.txt
iplt1=9;
iplt1_max=length(Weizmann);
iplt2_max=length(Weizmann(iplt1).DAT);
iplt2=1;
errorbar(Weizmann(iplt1).DAT(iplt2).Temp, ...
    Weizmann(iplt1).DAT(iplt2).INPa.*1000./SAE(3), ...
    Weizmann(iplt1).DAT(iplt2).ci_INPa.*1000./SAE(3), ...
    Weizmann(iplt1).DAT(iplt2).ci_INPa.*1000./SAE(3),...
    'o','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[86.9 5.1 5.3]./100,...
    'color',[86.9 5.1 5.3]./100,...
    'markerfacecolor',[86.9 5.1 5.3]./100,...
    'capsize',0);
%--------------------------------------------------------------------------


% CSU impinger -2nd file+++++++++++++++++++++++++++++++++++++++++++++++++++
% CSU impinger sample FIN02-24-A Tom Hill.txt
iplt1=2;
iplt2_max=length(CSU_impinger(iplt1).DAT);
iplt2=1;    
errorbar(CSU_impinger(iplt1).DAT(iplt2).Temp, ...
    CSU_impinger(iplt1).DAT(iplt2).INPa./SAE(3), ...
    CSU_impinger(iplt1).DAT(iplt2).cil_INPa./SAE(3), ...
    CSU_impinger(iplt1).DAT(iplt2).ciu_INPa./SAE(3),...
    'o','markersize',6,...
    'linewidth',2,...
    'markeredgecolor',[24.9 43.6 73.9]./100,...
    'color',[24.9 43.6 73.9]./100,...
    'markerfacecolor',[24.9 43.6 73.9]./100,...
    'capsize',0);
%--------------------------------------------------------------------------



% Frankfurt fridge-imm+++++++++++++++++++++++++++++++++++++++++++++++++++++
% 4th file
errorbar(FRANKFURT_FRIDGE_WS(4).DAT(1).Temp,...
    FRANKFURT_FRIDGE_WS(4).DAT(1).INPair./SAE(3),...
    FRANKFURT_FRIDGE_WS(4).DAT(1).ciINPair./SAE(3),...
    'x','markersize',6,'color',...
    [24.9 43.6 73.9]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------



% CSU CFDC - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
% 6th file FIN02-2015-03-25_NAUA_N2_n28_n25.na
iplt1=6;
iplt2_min=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
Temp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(CSU_CFDC(iplt1).DAT(iplt2).SSw>=4 &CSU_CFDC(iplt1).DAT(iplt2).SSw<4.5 & ...
        CSU_CFDC(iplt1).DAT(iplt2).Break_Flag==0);
    Temp=[Temp,mean(CSU_CFDC(iplt1).DAT(iplt2).Temp(ind)+273.15)];
    INPa=[INPa,mean(CSU_CFDC(iplt1).DAT(iplt2).INP_165(ind))];
    ci_INPa=[ci_INPa,mean(CSU_CFDC(iplt1).DAT(iplt2).UnINP165(ind))];
    SAE11=[SAE11,mean(CSU_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,...
    's','markersize',6,...
    'markeredgecolor',[59 229 127]./255,...
    'color',[59 229 127]./255,...
    'markerfacecolor',[59 229 127]./255,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------



% KIT-INKA - 6th+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-25_INKA_N_25_BlindB.txt - NAUA 25 is the same as 24
iplt1=1;
iplt2_min=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for j=6:6
    iplt2_max=length(KIT_INKA(j).DAT);
    for iplt2=iplt2_min:iplt2_max
        ind=find(KIT_INKA(j).DAT(iplt2).SSw>0 );
        Temp=[Temp,mean(KIT_INKA(j).DAT(iplt2).Temp(ind))];
        ciTemp=[ciTemp,mean(KIT_INKA(j).DAT(iplt2).ciTemp(ind))];
        INPa=[INPa,mean(KIT_INKA(j).DAT(iplt2).INPconc(ind))];
        ci_INPa=[ci_INPa,mean(KIT_INKA(j).DAT(iplt2).ciINPconc(ind))];
        SAE11=[SAE11,mean(KIT_INKA(j).DAT(iplt2).SAE(ind))];
    end
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    's','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------

 
% PNNL+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-25_PNNL_CIC_Blind_2.txt 
iplt1=2;
iplt2_min=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=iplt2_min:iplt2_max
    ind=find(PNNL_CFDC(iplt1).DAT(iplt2).SSw>0 );
    Temp=[Temp,PNNL_CFDC(iplt1).DAT(iplt2).Temp(ind)];
    ciTemp=[ciTemp,KIT_INKA(iplt1).DAT(iplt2).ciTemp(ind)];
    INPa=[INPa,PNNL_CFDC(iplt1).DAT(iplt2).INPconc(ind)];
    ci_INPa=[ci_INPa,PNNL_CFDC(iplt1).DAT(iplt2).ciINPconc(ind)];
    SAE11=[SAE11,mean(PNNL_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    'd','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------

% SPIN-MIT+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Leipzig SPIN missing NAUA22?
% 4th file is FIN02-2015-03-25_SPIN1_blind_NAUA_2.txt
iplt1=4;
iplt2_min=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(MIT_SPIN(iplt1).DAT(iplt2).SSw>0);
    Temp=[Temp,mean(MIT_SPIN(iplt1).DAT(iplt2).Temp(ind))];
    ciTemp=[ciTemp,mean(MIT_SPIN(iplt1).DAT(iplt2).ciTemp(ind))];
    INPa=[INPa,mean(MIT_SPIN(iplt1).DAT(iplt2).INPconc(ind))];
    ci_INPa=[ci_INPa,mean(MIT_SPIN(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(MIT_SPIN(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    '^','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------

% TAMU+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 6th file 150325NAUAcomp1_V2.csv
iplt1=6;
iplt2_min=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
Temp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(TAMU_CFDC(iplt1).DAT(iplt2).SSw>0 & ...
        TAMU_CFDC(iplt1).DAT(iplt2).Break_Flag==0);
    Temp=[Temp,mean(TAMU_CFDC(iplt1).DAT(iplt2).Temp(ind))];
    INPa=[INPa,mean(TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu(ind))];
    ci_INPa=[ci_INPa,mean(TAMU_CFDC(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(TAMU_CFDC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,...
    'o','markersize',10,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'linewidth',1,...
    'capsize',0);
%--------------------------------------------------------------------------



% ETH++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 5th is FIN02-2015-03-25_PINC_Blind5@NAUA-25.txt
iplt1=5;
iplt2_min=1;
iplt2_max=length(ETH_INC(iplt1).DAT);
Temp=[];
ciTemp=[];
INPa=[];
ci_INPa=[];
SAE11=[];

for iplt2=iplt2_min:iplt2_max
    ind=find(ETH_INC(iplt1).DAT(iplt2).SSw>0);
    Temp=[Temp,mean(ETH_INC(iplt1).DAT(iplt2).Temp(ind))];
    ciTemp=[ciTemp,mean(ETH_INC(iplt1).DAT(iplt2).ciTemp(ind))];
    INPa=[INPa,mean(ETH_INC(iplt1).DAT(iplt2).INPconc(ind))];
    ci_INPa=[ci_INPa,mean(ETH_INC(iplt1).DAT(iplt2).ciINPconc(ind))];
    SAE11=[SAE11,mean(ETH_INC(iplt1).DAT(iplt2).SAE(ind))];
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPa./SAE11,ciTemp,ciTemp,...
    'd','markersize',6,...
    'markeredgecolor',[0 0 0]./100,...
    'color',[0 0 0]./100,...
    'markerfacecolor',[0 0 0]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------


% AIDA+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_AIDA_AIDA_FIN02_17.txt	
% FIN02-2015-03-24_AIDA_AIDA_FIN02_18.txt	
% FIN02-2015-03-25_AIDA_AIDA_FIN02_19.txt
% FIN02-2015-03-25_AIDA_AIDA_FIN02_20.txt
iplt1=1;
Temp=[];
ciTemp1=[];
ciTemp2=[];
INPa=[];
ci_INPa=[];
ci_INPb=[];
SAE11=[];

for j=[2 3]
    iplt2_min=1;
    iplt2_max=length(KIT_AIDA(iplt1).DAT);
    for iplt2=iplt2_min:iplt2_max
%         ind=find(KIT_AIDA(j).DAT(iplt2).SSw>0);
        ind=1:length(KIT_AIDA(j).DAT(iplt2).SSw);
        Temp=[Temp,(KIT_AIDA(j).DAT(iplt2).Temp(ind))'];
        ciTemp1=[ciTemp1,(KIT_AIDA(j).DAT(iplt2).ciupper_Temp(ind)-...
            KIT_AIDA(j).DAT(iplt2).Temp(ind))'];
        ciTemp2=[ciTemp2,(KIT_AIDA(j).DAT(iplt2).Temp(ind)-...
            KIT_AIDA(j).DAT(iplt2).cilower_Temp(ind))'];
        INPa=[INPa,(KIT_AIDA(j).DAT(iplt2).INP(ind))'];
        ci_INPa=[ci_INPa,(KIT_AIDA(j).DAT(iplt2).cihigh_INP(ind)-...
            KIT_AIDA(j).DAT(iplt2).INP(ind))'];
        ci_INPb=[ci_INPb,(KIT_AIDA(j).DAT(iplt2).INP(ind)-...
            KIT_AIDA(j).DAT(iplt2).cilow_INP(ind))'];
        SAE11=[SAE11,(KIT_AIDA(j).DAT(iplt2).SAE(ind))'];
    end
end
errorbar(Temp,...
    INPa./SAE11,...
    ci_INPa./SAE11,ci_INPb./SAE11,ciTemp2,ciTemp1,...
    's','markersize',6,...
    'markeredgecolor',[50 50 50]./100,...
    'color',[50 50 50]./100,...
    'markerfacecolor',[50 50 50]./100,...
    'linewidth',2,...
    'capsize',0);
%--------------------------------------------------------------------------



lh=legend({'BINARY','KIT-CS','NCSU-CS','M-AL','NIPI','VODCA',...
    'WISDOM','IS','FRIDGE-IMM','CFDC-CSU','INKA','CIC-PNNL',...
    'SPIN-MIT','TA&M','PIMCA-PINC','KIT-AIDA'})
legend boxoff;


set(gcf,'InvertHardCopy','Off');

