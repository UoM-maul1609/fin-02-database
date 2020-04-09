% program to plot out data for comparisons

batch_fin02_aida17;

figure('name','AIDA17 - blind sample 1','Position', [100, 100, 1000, 700]);

% add 5 mum TAMU data
% how do we mark the points above water breakthrough?
% negative data in TAMU CFDC

%++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
[DATA1,DATA2]=readkit_aida_aerosol02; % read the aida aerosol data

% find the surface area of aerosol for this experiment
ind=find(DATA1.exp==17);
%mean over all time intervals
SAE=mean(DATA1.SAE(ind)).*1e-12.*1e6; % m^2 m^-3  
MAE=mean(DATA1.MAE(ind)).*1e-6.*1e-3; % g m^-3
NAE=mean(DATA1.NAE(ind)).*1e6; % m^-3

% CSU CFDC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,1);
iplt1=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'^','markersize',10);

    Temp(iplt2)=mean(CSU_CFDC(iplt1).DAT(iplt2).Temp);
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('CSU CFDC');
legend(num2str(Temp',3),'Location','SouthEast');
%--------------------------------------------------------------------------

% ETH INC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,2);
iplt1=1;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'^','markersize',10);

    Temp(iplt2)=mean(ETH_INC(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('ETH INC');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% KIT INKA - 1 file++++++++++++++++++++++++++++++++++++++++++++++
% Correct SSw by a factor of 100
subplot(5,2,3);
iplt1=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(100*KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'^','markersize',10);

    Temp(iplt2)=mean(KIT_INKA(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('KIT INKA');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% Leipzig SPIN - 2 files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,4);
for iplt1=1:2
    iplt2_max=length(Leipzig_SPIN(iplt1).DAT);
    for iplt2=1:iplt2_max
        plot(Leipzig_SPIN(iplt1).DAT(iplt2).SSw, ...
            Leipzig_SPIN(iplt1).DAT(iplt2).INPconc,'^','markersize',10);
        Temp(iplt1,iplt2)=mean(Leipzig_SPIN(iplt1).DAT(iplt2).Temp)-273.15;
        hold on;
    end
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('Leipzig SPIN');
legend(num2str(Temp,3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% MIT SPIN - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,5);
iplt1=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(MIT_SPIN(iplt1).DAT(iplt2).SSw, ...
        MIT_SPIN(iplt1).DAT(iplt2).INPconc,'^','markersize',10);

    Temp(iplt2)=mean(MIT_SPIN(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('MIT SPIN');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% PNNL CFDC - 1 file, only 1 datapoint++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,6);
iplt1=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    %first line refers to AIDA17
    plot(PNNL_CFDC(iplt1).DAT(iplt2).SSw(1), ...
        PNNL_CFDC(iplt1).DAT(iplt2).INPconc(1),'^','markersize',10);

    %PNNL_CFDC(iplt1).DAT(iplt2).SSw(2),PNNL_CFDC(iplt1).DAT(iplt2).INPconc(2)
    Temp(iplt2)=mean(PNNL_CFDC(iplt1).DAT(iplt2).Temp(1)-273.15);
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('PNNL CFDC');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% TAMU CFDC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,7);
iplt1=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(TAMU_CFDC(iplt1).DAT(iplt2).SSw, ...
        TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu,'^','markersize',10);

    Temp(iplt2)=mean(TAMU_CFDC(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('TAMU CFDC');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% KIT AIDA - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,8);
iplt1=1;
iplt2_max=length(KIT_AIDA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_AIDA(iplt1).DAT(iplt2).SSw, ...
        KIT_AIDA(iplt1).DAT(iplt2).INP,'^','markersize',10);

    Temp(iplt2)=mean(KIT_AIDA(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('KIT AIDA');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% CNR ISAC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,9);
iplt1=1;
iplt2_max=length(CNR_ISAC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CNR_ISAC(iplt1).DAT(iplt2).SSw, ...
        CNR_ISAC(iplt1).DAT(iplt2).INPair,'^','markersize',10);

    Temp(iplt2)=mean(CNR_ISAC(iplt1).DAT(iplt2).Temp)-273.15;
    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('CNR ISAC');
legend(num2str(Temp',3),'Location','SouthEast');
Temp=0;
%--------------------------------------------------------------------------

% Frankfurt FRIDGE - 8 files, 2 temperatures each++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,10);

for iplt1=1:8
    iplt2_max=length(Frankfurt_FRIDGE(iplt1).DAT);
    %first 4 values belong to one temperature, next 4 values to a lower
    %temperature ...
    for iplt2=1:iplt2_max
        plot(Frankfurt_FRIDGE(iplt1).DAT(iplt2).SSw(1:4), ...
            Frankfurt_FRIDGE(iplt1).DAT(iplt2).INPair(1:4),'^','markersize',10);

        Temp(iplt1,iplt2)=mean(Frankfurt_FRIDGE(iplt1).DAT(iplt2).Temp(1:4))-273.15;
        hold on;
    end
end

for iplt1=1:8
    iplt2_max=length(Frankfurt_FRIDGE(iplt1).DAT);
    %first 4 values belong to one temperature, next 4 values to a lower
    %temperature ...
    for iplt2=1:iplt2_max
        plot(Frankfurt_FRIDGE(iplt1).DAT(iplt2).SSw(5:8), ...
            Frankfurt_FRIDGE(iplt1).DAT(iplt2).INPair(5:8),'+','markersize',10);

        Temp2(iplt1,iplt2)=mean(Frankfurt_FRIDGE(iplt1).DAT(iplt2).Temp(5:8))-273.15;
        hold on;
    end
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('Frankfurt FRIDGE');
legend(num2str([Temp',Temp2']',3),'Location','SouthEast');
Temp=0;
Temp2=0;
%print('../CH_code/AIDA17_overview','-dpng');

%--------------------------------------------------------------------------
%--------------------------------------------------------------------------
%--------------------------------------------------------------------------

%%%%%%%%%now a closer look at the -20deg data

figure('name','AIDA17 at -20°C: water breakthrough and cut sizes','Position', [100, 100, 1000, 700]);

%all data at -20 +/-1.5°C
    plot([[CSU_CFDC(1).DAT(1).SSw.*(1-CSU_CFDC(1).DAT(1).Break_Flag)]',...
        [CSU_CFDC(1).DAT(2).SSw.*(1-CSU_CFDC(1).DAT(2).Break_Flag)]']', ...
        [[CSU_CFDC(1).DAT(1).INP.*(1-CSU_CFDC(1).DAT(1).Break_Flag)/NAE]',...
        [CSU_CFDC(1).DAT(2).INP.*(1-CSU_CFDC(1).DAT(2).Break_Flag)/NAE]']',...
        '^k','markersize',10);  
    hold on; 
    plot([[CSU_CFDC(1).DAT(1).SSw.*(1-CSU_CFDC(1).DAT(1).Break_Flag)]',...
        [CSU_CFDC(1).DAT(2).SSw.*(1-CSU_CFDC(1).DAT(2).Break_Flag)]']', ...
        [[CSU_CFDC(1).DAT(1).INP_165.*(1-CSU_CFDC(1).DAT(1).Break_Flag)/NAE]',...
        [CSU_CFDC(1).DAT(2).INP_165.*(1-CSU_CFDC(1).DAT(2).Break_Flag)/NAE]']',...
        '+k','markersize',10); 
    hold on; 
    %data above water breakthrough (Break_Flag=1)
    plot([[CSU_CFDC(1).DAT(1).SSw.*CSU_CFDC(1).DAT(1).Break_Flag]',...
        [CSU_CFDC(1).DAT(2).SSw.*CSU_CFDC(1).DAT(2).Break_Flag]']', ...
        [[CSU_CFDC(1).DAT(1).INP.*CSU_CFDC(1).DAT(1).Break_Flag/NAE]',...
        [CSU_CFDC(1).DAT(2).INP.*CSU_CFDC(1).DAT(2).Break_Flag/NAE]']',...
        'ok','markersize',10,'MarkerFaceColor','k'); 
    hold on; 
    h1=plot([[CSU_CFDC(1).DAT(1).SSw.*CSU_CFDC(1).DAT(1).Break_Flag]',...
        [CSU_CFDC(1).DAT(2).SSw.*CSU_CFDC(1).DAT(2).Break_Flag]']', ...
        [[CSU_CFDC(1).DAT(1).INP_165.*CSU_CFDC(1).DAT(1).Break_Flag/NAE]',...
        [CSU_CFDC(1).DAT(2).INP_165.*CSU_CFDC(1).DAT(2).Break_Flag/NAE]']',...
        'ok','markersize',10,'MarkerFaceColor','k'); 
    hold on; 
        plot(ETH_INC(1).DAT(4).SSw, ...
        ETH_INC(1).DAT(4).INPconc/NAE, ...
        '+b','markersize',10);
    hold on; 
    %negative scan number (above water breakthrough)
    plot(ETH_INC(1).DAT(1).SSw, ...
        ETH_INC(1).DAT(1).INPconc/NAE, ...
        'ob','markersize',10,'MarkerFaceColor','b');
    hold on; 
    plot(100*KIT_INKA(1).DAT(3).SSw, ...
        KIT_INKA(1).DAT(3).INPconc/NAE, ...
        '^r','markersize',10);
    hold on; 
    %negative scan number (above water breakthrough)
    plot(100*KIT_INKA(1).DAT(2).SSw, ...
        KIT_INKA(1).DAT(2).INPconc/NAE, ...
        'or','markersize',10,'MarkerFaceColor','r');
    hold on; 
    plot(Leipzig_SPIN(2).DAT(1).SSw, ...
        Leipzig_SPIN(2).DAT(1).INPconc/NAE, ...
        '^g','markersize',10);
    hold on;
    plot(MIT_SPIN(1).DAT(3).SSw, ...
        MIT_SPIN(1).DAT(3).INPconc/NAE, ...
        '+y','markersize',10);
    hold on;
    plot(MIT_SPIN(1).DAT(1).SSw, ...
        MIT_SPIN(1).DAT(1).INPconc/NAE, ...
        'oy','markersize',10,'MarkerFaceColor','y');
    hold on;
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).INPconc_2mu/NAE, ...
        '>','markersize',10,'Color',[0/255. 139/255. 139/255.]);
    hold on;
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).INPconc_5mu/NAE, ...
        '+','markersize',10,'Color',[0/255. 139/255. 139/255.]);
    hold on;
    plot(KIT_AIDA(1).DAT(1).SSw, ...
        KIT_AIDA(1).DAT(1).INP/NAE, ...
        '*b','markersize',10);
    hold on;
    plot(CNR_ISAC(1).DAT(1).SSw, ...
        CNR_ISAC(1).DAT(1).INPair/NAE, ...
        '*m','markersize',10);
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(1:4),...
            Frankfurt_FRIDGE(iplt1).DAT(1).INPair(1:4)/NAE, ...
            '*r','markersize',10);
        hold on;
    end
       
    
set(get(get(h1,'Annotation'),'LegendInformation'),'IconDisplayStyle','off');
    
set(gca,'yscale','log');
ylabel('f_ice');
xlabel('SSw  in %');
title('AIDA17@-20 +/-1.5°C');
legend('CSU CFDC',...
    'CSU CFDC larger cut size',...
    'CSU CFDC above water breakthrough',...
    'ETH INC','ETH INC above water breakthrough',...
    'KIT INKA','KIT INKA above water breakthrough',...
    'Leipzig SPIN',...
    'MIT SPIN',...
    'MIT SPIN above water breakthrough',...
    'TAMU CFDC cut size 2 mu','TAMU CFDC cut size 5 mu',...
    'KIT AIDA',...
    'CNR ISAC filters',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 1e-8 1.]);
print('../CH_code/AIDA17_m20_fice','-dpng');


%%%%%%%%%now a closer look at the -25deg data

figure('name','AIDA17 at -25°C: water breakthrough and cut sizes','Position', [100, 100, 1000, 700]);

%all data at -25 +/-1.5°C
    plot([[CSU_CFDC(1).DAT(3).SSw.*(1-CSU_CFDC(1).DAT(3).Break_Flag)]',...
        [CSU_CFDC(1).DAT(4).SSw.*(1-CSU_CFDC(1).DAT(4).Break_Flag)]']', ...
        [[CSU_CFDC(1).DAT(3).INP.*(1-CSU_CFDC(1).DAT(3).Break_Flag)/NAE]',...
        [CSU_CFDC(1).DAT(4).INP.*(1-CSU_CFDC(1).DAT(4).Break_Flag)/NAE]']',...
        '^k','markersize',10); 
    hold on; 
    plot([[CSU_CFDC(1).DAT(3).SSw.*(1-CSU_CFDC(1).DAT(3).Break_Flag)]',...
        [CSU_CFDC(1).DAT(4).SSw.*(1-CSU_CFDC(1).DAT(4).Break_Flag)]']', ...
        [[CSU_CFDC(1).DAT(3).INP_165.*(1-CSU_CFDC(1).DAT(3).Break_Flag)/NAE]',...
        [CSU_CFDC(1).DAT(4).INP_165.*(1-CSU_CFDC(1).DAT(4).Break_Flag)/NAE]']',...
        '+k','markersize',10); 
    hold on; 
    %data above water breakthrough (Break_Flag=1)
    plot([[CSU_CFDC(1).DAT(3).SSw.*CSU_CFDC(1).DAT(3).Break_Flag]',...
        [CSU_CFDC(1).DAT(4).SSw.*CSU_CFDC(1).DAT(4).Break_Flag]']', ...
        [[CSU_CFDC(1).DAT(3).INP.*CSU_CFDC(1).DAT(3).Break_Flag/NAE]',...
        [CSU_CFDC(1).DAT(4).INP.*CSU_CFDC(1).DAT(4).Break_Flag/NAE]']',...
        'ok','markersize',10,'MarkerFaceColor','k'); 
    hold on; 
    h1=plot([[CSU_CFDC(1).DAT(3).SSw.*CSU_CFDC(1).DAT(3).Break_Flag]',...
        [CSU_CFDC(1).DAT(4).SSw.*CSU_CFDC(1).DAT(4).Break_Flag]']', ...
        [[CSU_CFDC(1).DAT(3).INP_165.*CSU_CFDC(1).DAT(3).Break_Flag/NAE]',...
        [CSU_CFDC(1).DAT(4).INP_165.*CSU_CFDC(1).DAT(4).Break_Flag/NAE]']',...
        'ok','markersize',10,'MarkerFaceColor','k'); 
    hold on; 
        plot(ETH_INC(1).DAT(3).SSw, ...
        ETH_INC(1).DAT(3).INPconc/NAE, ...
        '+b','markersize',10);
    hold on; 
    %negative scan number (above water breakthrough)
    plot(ETH_INC(1).DAT(2).SSw, ...
        ETH_INC(1).DAT(2).INPconc/NAE, ...
        'ob','markersize',10,'MarkerFaceColor','b');
    hold on; 
    plot(100*KIT_INKA(1).DAT(4).SSw, ...
        KIT_INKA(1).DAT(4).INPconc/NAE, ...
        '^r','markersize',10);
    hold on; 
    %negative scan number (above water breakthrough)
    plot(100*KIT_INKA(1).DAT(1).SSw, ...
        KIT_INKA(1).DAT(1).INPconc/NAE, ...
        'or','markersize',10,'MarkerFaceColor','r');
    hold on; 
    plot(Leipzig_SPIN(1).DAT(1).SSw, ...
        Leipzig_SPIN(1).DAT(1).INPconc/NAE, ...
        '^g','markersize',10);
    hold on;
    plot(MIT_SPIN(1).DAT(2).SSw, ...
        MIT_SPIN(1).DAT(2).INPconc/NAE, ...
        '^y','markersize',10);
    plot(PNNL_CFDC(1).DAT(1).SSw(1), ...
        PNNL_CFDC(1).DAT(1).INPconc(1)/NAE, ...
        '^c','markersize',10,'MarkerFaceColor','c');
    hold on;
    plot(TAMU_CFDC(1).DAT(2).SSw, ...
        TAMU_CFDC(1).DAT(2).INPconc_2mu/NAE, ...
        '>','markersize',10,'Color',[0/255. 139/255. 139/255.]);
    hold on;
    plot(TAMU_CFDC(1).DAT(2).SSw, ...
        TAMU_CFDC(1).DAT(2).INPconc_5mu/NAE, ...
        '+','markersize',10,'Color',[0/255. 139/255. 139/255.]);
    hold on;
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(5:8),...
            Frankfurt_FRIDGE(iplt1).DAT(1).INPair(5:8)/NAE, ...
            '*r','markersize',10);
        hold on;
    end

set(get(get(h1,'Annotation'),'LegendInformation'),'IconDisplayStyle','off');
    
set(gca,'yscale','log');
ylabel('f_ice');
xlabel('SSw  in %');
title('AIDA17@-25 +/-1.5°C');
legend('CSU CFDC',...
    'CSU CFDC larger cut size',...
    'CSU CFDC above water breakthrough',...
    'ETH INC','ETH INC above water breakthrough',...
    'KIT INKA','KIT INKA above water breakthrough',...
    'Leipzig SPIN',...
    'MIT SPIN',...
    'PNNL CFDC',...
    'TAMU CFDC cut size 2 mu','TAMU CFDC cut size 5 mu',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 1e-8 1.]);
print('../CH_code/AIDA17_m25_fice','-dpng');

