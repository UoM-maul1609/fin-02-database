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








% approximate temperatures that we ran at
temps_a=[245 248 253];

SSwBinL=-30:5:15;
SSwBinH=SSwBinL+5;
SSwBinC=(SSwBinL+SSwBinH)./2;


% ATD first
% CSU CFDC - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
iplt1=3;
iplt2_min=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);

data1_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_csu_cfdc=zeros(length(SSwBinC),length(temps_a));



for iplt2=iplt2_min:iplt2_max
    ind=1:length(CSU_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(CSU_CFDC(iplt1).DAT(iplt2).Temp(ind)+273.15);
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=CSU_CFDC(iplt1).DAT(iplt2).INP_165(ind);
    ci_INPa=CSU_CFDC(iplt1).DAT(iplt2).UnINP165(ind);
    SSw=CSU_CFDC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=CSU_CFDC(iplt1).DAT(iplt2).UnSSw(ind);
    SAE11=CSU_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_csu_cfdc(i,it)=data1_csu_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_csu_cfdc(i,it)=data2_csu_cfdc(i,it)+sum(UnSSw(ind1));
        data3_csu_cfdc(i,it)=data3_csu_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_csu_cfdc(i,it)=data4_csu_cfdc(i,it)+length(ind1);
    end
end
data1_csu_cfdc=data1_csu_cfdc./data4_csu_cfdc;
data2_csu_cfdc=data2_csu_cfdc./data4_csu_cfdc;
data3_csu_cfdc=data3_csu_cfdc./data4_csu_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_csu_cfdc(:,i),...
        data3_csu_cfdc(:,i),data3_csu_cfdc(:,i),...
        data2_csu_cfdc(:,i),data2_csu_cfdc(:,i),...
        's','markersize',6,...
        'markeredgecolor',[59 229 127]./255,...
        'color',[59 229 127]./255,...
        'markerfacecolor',[59 229 127]./255,...
        'linewidth',2,...
        'capsize',0);
    hold on;
    set(gca,'yscale','log');
end
%--------------------------------------------------------------------------


% KIT-INKA - 4th+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_INKA_N_23_BlindA.txt - NAUA 23 is the same as 22
iplt1=1;
iplt2_min=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);

data1_kit_inka=zeros(length(SSwBinC),length(temps_a));
data2_kit_inka=zeros(length(SSwBinC),length(temps_a));
data3_kit_inka=zeros(length(SSwBinC),length(temps_a));
data4_kit_inka=zeros(length(SSwBinC),length(temps_a));



for j=3:3
    iplt2_max=length(KIT_INKA(j).DAT);
    
    for iplt2=iplt2_min:iplt2_max
        ind=1:length(KIT_INKA(j).DAT(iplt2).Temp);

        tm=mean(KIT_INKA(j).DAT(iplt2).Temp(ind));
        % find the temperature that we are most near
        it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));

        % bin the data
        INPa=KIT_INKA(j).DAT(iplt2).INPconc(ind);
        ci_INPa=KIT_INKA(j).DAT(iplt2).ciINPconc(ind);
        SSw=KIT_INKA(j).DAT(iplt2).SSw(ind);
        UnSSw=KIT_INKA(j).DAT(iplt2).ciSSw(ind);
        SAE11=KIT_INKA(j).DAT(iplt2).SAE(ind);
        for i=1:length(SSwBinC)
            ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
            data1_kit_inka(i,it)=data1_kit_inka(i,it)+sum(INPa(ind1)./SAE11(ind1));
            data2_kit_inka(i,it)=data2_kit_inka(i,it)+sum(UnSSw(ind1));
            data3_kit_inka(i,it)=data3_kit_inka(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
            data4_kit_inka(i,it)=data4_kit_inka(i,it)+length(ind1);
        end
        
        
    end
end

data1_kit_inka=data1_kit_inka./data4_kit_inka;
data2_kit_inka=data2_kit_inka./data4_kit_inka;
data3_kit_inka=data3_kit_inka./data4_kit_inka;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_kit_inka(:,i),...
        data3_kit_inka(:,i),data3_kit_inka(:,i),...
        data2_kit_inka(:,i),data2_kit_inka(:,i),...
        's','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end
%--------------------------------------------------------------------------

 
% PNNL+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-24_INKA_N_23_BlindA.txt - NAUA 23 is the same as 22
iplt1=1;
iplt2_min=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);

data1_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=iplt2_min:iplt2_max
    ind=1:length(PNNL_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(PNNL_CFDC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=PNNL_CFDC(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=PNNL_CFDC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=PNNL_CFDC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=PNNL_CFDC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=PNNL_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_pnnl_cfdc(i,it)=data1_pnnl_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_pnnl_cfdc(i,it)=data2_pnnl_cfdc(i,it)+sum(UnSSw(ind1));
        data3_pnnl_cfdc(i,it)=data3_pnnl_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_pnnl_cfdc(i,it)=data4_pnnl_cfdc(i,it)+length(ind1);
    end
end

data1_pnnl_cfdc=data1_pnnl_cfdc./data4_pnnl_cfdc;
data2_pnnl_cfdc=data2_pnnl_cfdc./data4_pnnl_cfdc;
data3_pnnl_cfdc=data3_pnnl_cfdc./data4_pnnl_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_pnnl_cfdc(:,i),...
        data3_pnnl_cfdc(:,i),data3_pnnl_cfdc(:,i),...
        data2_pnnl_cfdc(:,i),data2_pnnl_cfdc(:,i),...
        'd','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end

%--------------------------------------------------------------------------



% SPIN-MIT+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Leipzig SPIN missing NAUA22?
% 3rd file is FIN02-2015-03-24_SPIN1_blind_NAUA_1.txt
iplt1=3;
iplt2_min=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);


data1_mit_spin=zeros(length(SSwBinC),length(temps_a));
data2_mit_spin=zeros(length(SSwBinC),length(temps_a));
data3_mit_spin=zeros(length(SSwBinC),length(temps_a));
data4_mit_spin=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(MIT_SPIN(iplt1).DAT)-1; % note, number 5 looks a bit weird?
for iplt2=iplt2_min:iplt2_max
    ind=1:length(MIT_SPIN(iplt1).DAT(iplt2).Temp);
    
    tm=mean(MIT_SPIN(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=MIT_SPIN(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=MIT_SPIN(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=MIT_SPIN(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=MIT_SPIN(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=MIT_SPIN(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_mit_spin(i,it)=data1_mit_spin(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_mit_spin(i,it)=data2_mit_spin(i,it)+sum(UnSSw(ind1));
        data3_mit_spin(i,it)=data3_mit_spin(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_mit_spin(i,it)=data4_mit_spin(i,it)+length(ind1);
    end
end

data1_mit_spin=data1_mit_spin./data4_mit_spin;
data2_mit_spin=data2_mit_spin./data4_mit_spin;
data3_mit_spin=data3_mit_spin./data4_mit_spin;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_mit_spin(:,i),...
        data3_mit_spin(:,i),data3_mit_spin(:,i),...
        data2_mit_spin(:,i),data2_mit_spin(:,i),...
        '^','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',2,...
        'capsize',0);
end
%--------------------------------------------------------------------------

% TAMU+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 3rd file 150324NAUAcomp2_V2.csv
iplt1=3;
iplt2_min=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);


data1_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(TAMU_CFDC(iplt1).DAT); 
for iplt2=iplt2_min:iplt2_max
    ind=1:length(TAMU_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(TAMU_CFDC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu(ind);
    ci_INPa=TAMU_CFDC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=TAMU_CFDC(iplt1).DAT(iplt2).SSw(ind);
    %UnSSw=ones(siz%TAMU_CFDC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=TAMU_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_tamu_cfdc(i,it)=data1_tamu_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_tamu_cfdc(i,it)=data2_tamu_cfdc(i,it)+std(SSw(ind1)).*length(ind1);
        data3_tamu_cfdc(i,it)=data3_tamu_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_tamu_cfdc(i,it)=data4_tamu_cfdc(i,it)+length(ind1);
    end
end

data1_tamu_cfdc=data1_tamu_cfdc./data4_tamu_cfdc;
data2_tamu_cfdc=data2_tamu_cfdc./data4_tamu_cfdc;
data3_tamu_cfdc=data3_tamu_cfdc./data4_tamu_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_tamu_cfdc(:,i),...
        data3_tamu_cfdc(:,i),data3_tamu_cfdc(:,i),...
        data2_tamu_cfdc(:,i),data2_tamu_cfdc(:,i),...
        'o','markersize',10,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end
%--------------------------------------------------------------------------



% ETH++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 2nd is FIN02-2015-03-24_PINC_Blind2@NAUA-23.txt
iplt1=2;
iplt2_min=1;
iplt2_max=length(ETH_INC(iplt1).DAT);

data1_eth_inc=zeros(length(SSwBinC),length(temps_a));
data2_eth_inc=zeros(length(SSwBinC),length(temps_a));
data3_eth_inc=zeros(length(SSwBinC),length(temps_a));
data4_eth_inc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(ETH_INC(iplt1).DAT); 
for iplt2=iplt2_min:iplt2_max
    ind=1:length(ETH_INC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(ETH_INC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=ETH_INC(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=ETH_INC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=ETH_INC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=ETH_INC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=ETH_INC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_eth_inc(i,it)=data1_eth_inc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_eth_inc(i,it)=data2_eth_inc(i,it)+sum(UnSSw(ind1));
        data3_eth_inc(i,it)=data3_eth_inc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_eth_inc(i,it)=data4_eth_inc(i,it)+length(ind1);
    end
end

data1_eth_inc=data1_eth_inc./data4_eth_inc;
data2_eth_inc=data2_eth_inc./data4_eth_inc;
data3_eth_inc=data3_eth_inc./data4_eth_inc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i-1);
    errorbar(SSwBinC,...
        data1_eth_inc(:,i),...
        data3_eth_inc(:,i),data3_eth_inc(:,i),...
        data2_eth_inc(:,i),data2_eth_inc(:,i),...
        'd','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'markerfacecolor',[0 0 0]./100,...
        'linewidth',2,...
        'capsize',0);
end

%--------------------------------------------------------------------------





%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Now Arg Soil
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



% CSU CFDC - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
% 6th file FIN02-2015-03-25_NAUA_N2_n28_n25.na
iplt1=6;
iplt2_min=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);

data1_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_csu_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_csu_cfdc=zeros(length(SSwBinC),length(temps_a));



for iplt2=iplt2_min:iplt2_max
    ind=1:length(CSU_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(CSU_CFDC(iplt1).DAT(iplt2).Temp(ind)+273.15);
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=CSU_CFDC(iplt1).DAT(iplt2).INP_165(ind);
    ci_INPa=CSU_CFDC(iplt1).DAT(iplt2).UnINP165(ind);
    SSw=CSU_CFDC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=CSU_CFDC(iplt1).DAT(iplt2).UnSSw(ind);
    SAE11=CSU_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_csu_cfdc(i,it)=data1_csu_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_csu_cfdc(i,it)=data2_csu_cfdc(i,it)+sum(UnSSw(ind1));
        data3_csu_cfdc(i,it)=data3_csu_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_csu_cfdc(i,it)=data4_csu_cfdc(i,it)+length(ind1);
    end
end
data1_csu_cfdc=data1_csu_cfdc./data4_csu_cfdc;
data2_csu_cfdc=data2_csu_cfdc./data4_csu_cfdc;
data3_csu_cfdc=data3_csu_cfdc./data4_csu_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_csu_cfdc(:,i),...
        data3_csu_cfdc(:,i),data3_csu_cfdc(:,i),...
        data2_csu_cfdc(:,i),data2_csu_cfdc(:,i),...
        's','markersize',6,...
        'markeredgecolor',[59 229 127]./255,...
        'color',[59 229 127]./255,...
        'markerfacecolor',[59 229 127]./255,...
        'linewidth',2,...
        'capsize',0);
    hold on;
    set(gca,'yscale','log');
end
%--------------------------------------------------------------------------



% KIT-INKA - 6th+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-25_INKA_N_25_BlindB.txt - NAUA 25 is the same as 24
iplt1=1;
iplt2_min=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);

data1_kit_inka=zeros(length(SSwBinC),length(temps_a));
data2_kit_inka=zeros(length(SSwBinC),length(temps_a));
data3_kit_inka=zeros(length(SSwBinC),length(temps_a));
data4_kit_inka=zeros(length(SSwBinC),length(temps_a));



for j=6:6
    iplt2_max=length(KIT_INKA(j).DAT);
    
    for iplt2=iplt2_min:iplt2_max
        ind=1:length(KIT_INKA(j).DAT(iplt2).Temp);

        tm=mean(KIT_INKA(j).DAT(iplt2).Temp(ind));
        % find the temperature that we are most near
        it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));

        % bin the data
        INPa=KIT_INKA(j).DAT(iplt2).INPconc(ind);
        ci_INPa=KIT_INKA(j).DAT(iplt2).ciINPconc(ind);
        SSw=KIT_INKA(j).DAT(iplt2).SSw(ind);
        UnSSw=KIT_INKA(j).DAT(iplt2).ciSSw(ind);
        SAE11=KIT_INKA(j).DAT(iplt2).SAE(ind);
        for i=1:length(SSwBinC)
            ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
            data1_kit_inka(i,it)=data1_kit_inka(i,it)+sum(INPa(ind1)./SAE11(ind1));
            data2_kit_inka(i,it)=data2_kit_inka(i,it)+sum(UnSSw(ind1));
            data3_kit_inka(i,it)=data3_kit_inka(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
            data4_kit_inka(i,it)=data4_kit_inka(i,it)+length(ind1);
        end
        
        
    end
end

data1_kit_inka=data1_kit_inka./data4_kit_inka;
data2_kit_inka=data2_kit_inka./data4_kit_inka;
data3_kit_inka=data3_kit_inka./data4_kit_inka;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_kit_inka(:,i),...
        data3_kit_inka(:,i),data3_kit_inka(:,i),...
        data2_kit_inka(:,i),data2_kit_inka(:,i),...
        's','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end
%--------------------------------------------------------------------------



% PNNL+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% FIN02-2015-03-25_PNNL_CIC_Blind_2.txt 
iplt1=2;
iplt2_min=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);

data1_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_pnnl_cfdc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=iplt2_min:iplt2_max
    ind=1:length(PNNL_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(PNNL_CFDC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=PNNL_CFDC(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=PNNL_CFDC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=PNNL_CFDC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=PNNL_CFDC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=PNNL_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_pnnl_cfdc(i,it)=data1_pnnl_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_pnnl_cfdc(i,it)=data2_pnnl_cfdc(i,it)+sum(UnSSw(ind1));
        data3_pnnl_cfdc(i,it)=data3_pnnl_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_pnnl_cfdc(i,it)=data4_pnnl_cfdc(i,it)+length(ind1);
    end
end

data1_pnnl_cfdc=data1_pnnl_cfdc./data4_pnnl_cfdc;
data2_pnnl_cfdc=data2_pnnl_cfdc./data4_pnnl_cfdc;
data3_pnnl_cfdc=data3_pnnl_cfdc./data4_pnnl_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_pnnl_cfdc(:,i),...
        data3_pnnl_cfdc(:,i),data3_pnnl_cfdc(:,i),...
        data2_pnnl_cfdc(:,i),data2_pnnl_cfdc(:,i),...
        'd','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end
%--------------------------------------------------------------------------



% SPIN-MIT+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% Leipzig SPIN missing NAUA22?
% 4th file is FIN02-2015-03-25_SPIN1_blind_NAUA_2.txt
iplt1=4;
iplt2_min=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);

data1_mit_spin=zeros(length(SSwBinC),length(temps_a));
data2_mit_spin=zeros(length(SSwBinC),length(temps_a));
data3_mit_spin=zeros(length(SSwBinC),length(temps_a));
data4_mit_spin=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(MIT_SPIN(iplt1).DAT); % note, number 5 looks a bit weird?
for iplt2=iplt2_min:iplt2_max
    ind=1:length(MIT_SPIN(iplt1).DAT(iplt2).Temp);
    
    tm=mean(MIT_SPIN(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=MIT_SPIN(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=MIT_SPIN(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=MIT_SPIN(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=MIT_SPIN(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=MIT_SPIN(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_mit_spin(i,it)=data1_mit_spin(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_mit_spin(i,it)=data2_mit_spin(i,it)+sum(UnSSw(ind1));
        data3_mit_spin(i,it)=data3_mit_spin(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_mit_spin(i,it)=data4_mit_spin(i,it)+length(ind1);
    end
end

data1_mit_spin=data1_mit_spin./data4_mit_spin;
data2_mit_spin=data2_mit_spin./data4_mit_spin;
data3_mit_spin=data3_mit_spin./data4_mit_spin;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_mit_spin(:,i),...
        data3_mit_spin(:,i),data3_mit_spin(:,i),...
        data2_mit_spin(:,i),data2_mit_spin(:,i),...
        '^','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',2,...
        'capsize',0);
end
%--------------------------------------------------------------------------



% TAMU+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 6th file 150325NAUAcomp1_V2.csv
iplt1=6;
iplt2_min=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);

data1_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data2_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data3_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));
data4_tamu_cfdc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(TAMU_CFDC(iplt1).DAT); 
for iplt2=iplt2_min:iplt2_max
    ind=1:length(TAMU_CFDC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(TAMU_CFDC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu(ind);
    ci_INPa=TAMU_CFDC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=TAMU_CFDC(iplt1).DAT(iplt2).SSw(ind);
    %UnSSw=ones(siz%TAMU_CFDC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=TAMU_CFDC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_tamu_cfdc(i,it)=data1_tamu_cfdc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_tamu_cfdc(i,it)=data2_tamu_cfdc(i,it)+std(SSw(ind1)).*length(ind1);
        data3_tamu_cfdc(i,it)=data3_tamu_cfdc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_tamu_cfdc(i,it)=data4_tamu_cfdc(i,it)+length(ind1);
    end
end

data1_tamu_cfdc=data1_tamu_cfdc./data4_tamu_cfdc;
data2_tamu_cfdc=data2_tamu_cfdc./data4_tamu_cfdc;
data3_tamu_cfdc=data3_tamu_cfdc./data4_tamu_cfdc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_tamu_cfdc(:,i),...
        data3_tamu_cfdc(:,i),data3_tamu_cfdc(:,i),...
        data2_tamu_cfdc(:,i),data2_tamu_cfdc(:,i),...
        'o','markersize',10,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'linewidth',1,...
        'capsize',0);
end
%--------------------------------------------------------------------------



% ETH++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
% 5th is FIN02-2015-03-25_PINC_Blind5@NAUA-25.txt
iplt1=5;
iplt2_min=1;
iplt2_max=length(ETH_INC(iplt1).DAT);

data1_eth_inc=zeros(length(SSwBinC),length(temps_a));
data2_eth_inc=zeros(length(SSwBinC),length(temps_a));
data3_eth_inc=zeros(length(SSwBinC),length(temps_a));
data4_eth_inc=zeros(length(SSwBinC),length(temps_a));


iplt2_max=length(ETH_INC(iplt1).DAT); 
for iplt2=iplt2_min:iplt2_max
    ind=1:length(ETH_INC(iplt1).DAT(iplt2).Temp);
    
    tm=mean(ETH_INC(iplt1).DAT(iplt2).Temp(ind));
    % find the temperature that we are most near
    it=find(abs(tm-temps_a)==min(abs(tm-temps_a)));
    
    % bin the data
    INPa=ETH_INC(iplt1).DAT(iplt2).INPconc(ind);
    ci_INPa=ETH_INC(iplt1).DAT(iplt2).ciINPconc(ind);
    SSw=ETH_INC(iplt1).DAT(iplt2).SSw(ind);
    UnSSw=ETH_INC(iplt1).DAT(iplt2).ciSSw(ind);
    SAE11=ETH_INC(iplt1).DAT(iplt2).SAE(ind);
    for i=1:length(SSwBinC)
        ind1=find(SSwBinL(i)<=SSw & SSwBinH(i)>SSw);
        data1_eth_inc(i,it)=data1_eth_inc(i,it)+sum(INPa(ind1)./SAE11(ind1));
        data2_eth_inc(i,it)=data2_eth_inc(i,it)+sum(UnSSw(ind1));
        data3_eth_inc(i,it)=data3_eth_inc(i,it)+sum(ci_INPa(ind1)./SAE11(ind1));
        data4_eth_inc(i,it)=data4_eth_inc(i,it)+length(ind1);
    end
end

data1_eth_inc=data1_eth_inc./data4_eth_inc;
data2_eth_inc=data2_eth_inc./data4_eth_inc;
data3_eth_inc=data3_eth_inc./data4_eth_inc;

for i=1:length(temps_a)
    subplot(length(temps_a),2,2*i);
    errorbar(SSwBinC,...
        data1_eth_inc(:,i),...
        data3_eth_inc(:,i),data3_eth_inc(:,i),...
        data2_eth_inc(:,i),data2_eth_inc(:,i),...
        'd','markersize',6,...
        'markeredgecolor',[0 0 0]./100,...
        'color',[0 0 0]./100,...
        'markerfacecolor',[0 0 0]./100,...
        'linewidth',2,...
        'capsize',0);
end
%--------------------------------------------------------------------------





% lh=legend({'CFDC-CSU','INKA','CIC-PNNL',...
%     'SPIN-MIT','TA&M','PIMCA-PINC'})
% legend boxoff;
subplot(3,2,1)
title('Arizona Test Dust');
lh=legend({'CFDC-CSU','INKA','CIC-PNNL',...
    'SPIN-MIT','TA&M','PIMCA-PINC'},'location','southeast')
legend boxoff;
ylabel('n_s (m^{_3})');
subplot(3,2,3)
ylabel('n_s (m^{_3})');
subplot(3,2,5)
ylabel('n_s (m^{_3})');
xlabel('SSw');
subplot(3,2,6);
xlabel('SSw');
subplot(3,2,2);
title('Argentina Dust');
subplot(321);text(0.1,0.9,'245 K','units','normalized');
set(gca,'Color',[0.996 0.973 0.871]);
ylim([1e6 1e13]);
xlim([-30 20]);
subplot(323);text(0.1,0.9,'248 K','units','normalized');
set(gca,'Color',[0.969 0.925 0.902]);
ylim([1e6 1e13]);
xlim([-30 20]);
subplot(325);text(0.1,0.9,'253 K','units','normalized');
set(gca,'Color',[0.961 0.859 0.863]);
ylim([1e6 1e13]);
xlim([-30 20]);

subplot(322);text(0.1,0.9,'245 K','units','normalized');
set(gca,'Color',[0.996 0.973 0.871]);
ylim([1e6 1e13]);
xlim([-30 20]);
subplot(324);text(0.1,0.9,'248 K','units','normalized');
set(gca,'Color',[0.969 0.925 0.902]);
ylim([1e6 1e13]);
xlim([-30 20]);
subplot(326);text(0.1,0.9,'253 K','units','normalized');
set(gca,'Color',[0.961 0.859 0.863]);
ylim([1e6 1e13]);
xlim([-30 20]);

set(gcf,'position',[680          48         629        1050]);
set(gcf,'InvertHardCopy','Off');

