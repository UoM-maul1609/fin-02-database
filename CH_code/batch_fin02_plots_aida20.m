% program to plot out data for comparisons

batch_fin02_aida20;

figure('name','AIDA20 - blind sample 1');

% add 5 mum TAMU data
% how do we mark the points above water breakthrough?
% negative data in TAMU CFDC

% CSU CFDC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
% contains NaNs
subplot(5,2,1);
iplt1=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'^','markersize',10);

    Temp(iplt2)=mean(CSU_CFDC(iplt1).DAT(iplt2).Temp,'omitnan');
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

% MIT SPIN - no data++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,5);


set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
axis([-30 20 1e0 1e10]);
title('MIT SPIN');
Temp=0;
%--------------------------------------------------------------------------

% PNNL CFDC - 1 file, only 1 datapoint++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,2,6);
iplt1=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    %third line refers to AIDA20
    plot(PNNL_CFDC(iplt1).DAT(iplt2).SSw(3), ...
        PNNL_CFDC(iplt1).DAT(iplt2).INPconc(3),'^','markersize',10);

    %PNNL_CFDC(iplt1).DAT(iplt2).SSw(2),PNNL_CFDC(iplt1).DAT(iplt2).INPconc(2)
    Temp(iplt2)=mean(PNNL_CFDC(iplt1).DAT(iplt2).Temp(3)-273.15);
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

%--------------------------------------------------------------------------
%--------------------------------------------------------------------------
%--------------------------------------------------------------------------
%--------------------------------------------------------------------------

figure('name','AIDA20 at -20°C, -25°C and -28°C');

%all data at -20 +/-1.5°C
subplot(3,1,1);

    plot(ETH_INC(1).DAT(1).SSw, ...
        ETH_INC(1).DAT(1).INPconc, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(5).SSw, ...
        ETH_INC(1).DAT(5).INPconc, ...
        '+b','markersize',10);
    hold on; 
    plot(CNR_ISAC(1).DAT(1).SSw, ...
        CNR_ISAC(1).DAT(1).INPair, ...
        '*m','markersize',10);
    hold on;
    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('AIDA20@-20 +/-1.5°C');
legend('ETH INC','ETH INC',...
    'CNR ISAC filters',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);

%all data at -25 +/-2.5°C
subplot(3,1,2);
    plot(CSU_CFDC(1).DAT(1).SSw, ...
        CSU_CFDC(1).DAT(1).INP,...
        '^k','markersize',10); 
    hold on; 
    plot(ETH_INC(1).DAT(2).SSw, ...
        ETH_INC(1).DAT(2).INPconc, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(4).SSw, ...
        ETH_INC(1).DAT(4).INPconc, ...
        '+b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(2).SSw, ...
        KIT_INKA(1).DAT(2).INPconc, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(3).SSw, ...
        KIT_INKA(1).DAT(3).INPconc, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(2).DAT(1).SSw, ...
        Leipzig_SPIN(2).DAT(1).INPconc, ...
        '^g','markersize',10);
    hold on;
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).INPconc_2mu, ...
        '^','markersize',10);
    hold on;
    plot(KIT_AIDA(1).DAT(1).SSw, ...
        KIT_AIDA(1).DAT(1).INP, ...
        '*b','markersize',10);
    hold on;
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(1:4),...
            Frankfurt_FRIDGE(iplt1).DAT(1).INPair(1:4), ...
            '*r','markersize',10);
        hold on;
    end
    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('AIDA20@-25 +/-2.5°C');
legend('CSU CFDC',...
    'ETH INC','ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN',...
    'TAMU CFDC',...
    'KIT AIDA',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);

%all data at -28 +/-2°C
subplot(3,1,3);
    plot(CSU_CFDC(1).DAT(2).SSw, ...
        CSU_CFDC(1).DAT(2).INP,...
        '^k','markersize',10); 
    hold on; 
    plot(ETH_INC(1).DAT(3).SSw, ...
        ETH_INC(1).DAT(3).INPconc, ...
        '^b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(1).SSw, ...
        KIT_INKA(1).DAT(1).INPconc, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(4).SSw, ...
        KIT_INKA(1).DAT(4).INPconc, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(1).DAT(1).SSw, ...
        Leipzig_SPIN(1).DAT(1).INPconc, ...
        '^g','markersize',10);
    hold on;
    plot(PNNL_CFDC(1).DAT(1).SSw(3), ...
        PNNL_CFDC(1).DAT(1).INPconc(3), ...
        '^c','markersize',10);
    hold on;
    plot(TAMU_CFDC(1).DAT(2).SSw, ...
        TAMU_CFDC(1).DAT(2).INPconc_2mu, ...
        '^','markersize',10);
    hold on;
    plot(KIT_AIDA(1).DAT(1).SSw, ...
        KIT_AIDA(1).DAT(1).INP, ...
        '*b','markersize',10);
    hold on;
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(5:8),...
            Frankfurt_FRIDGE(iplt1).DAT(1).INPair(5:8), ...
            '*r','markersize',10);
        hold on;
    end
    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('AIDA20@-28 +/-2°C');
legend('CSU CFDC',...
    'ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN',...
    'PNNL CFDC',...
    'TAMU CFDC',...
    'KIT AIDA',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);


%%%%%%%%%%%corresponding temperatures

figure('name','Temperatures for AIDA20 at -20°C, -25°C and -28°C');

%all data at -20 +/-1.5°C
subplot(3,1,1);

    plot(ETH_INC(1).DAT(1).SSw, ...
        ETH_INC(1).DAT(1).Temp-273.15, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(5).SSw, ...
        ETH_INC(1).DAT(5).Temp-273.15, ...
        '+b','markersize',10);
    hold on; 
    plot(CNR_ISAC(1).DAT(1).SSw, ...
        CNR_ISAC(1).DAT(1).Temp-273.15, ...
        '*m','markersize',10);
    hold on;

    
ylabel('T in °C');
xlabel('SSw');
title('AIDA20@-20 +/-1.5°C');
legend('ETH INC','ETH INC',...
    'CNR ISAC filters',...
    'Location','NorthWest');
axis([-30 20 -22 -18]);

%all data at -25 +/-2.5°C
subplot(3,1,2);
    plot(CSU_CFDC(1).DAT(1).SSw, ...
        CSU_CFDC(1).DAT(1).Temp,...
        '^k','markersize',10); 
    hold on; 
    plot(ETH_INC(1).DAT(2).SSw, ...
        ETH_INC(1).DAT(2).Temp-273.15, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(4).SSw, ...
        ETH_INC(1).DAT(4).Temp-273.15, ...
        '+b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(2).SSw, ...
        KIT_INKA(1).DAT(2).Temp-273.15, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(3).SSw, ...
        KIT_INKA(1).DAT(3).Temp-273.15, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(2).DAT(1).SSw, ...
        Leipzig_SPIN(2).DAT(1).Temp-273.15, ...
        '^g','markersize',10);
    hold on;
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).Temp-273.15, ...
        '^','markersize',10);
    hold on;
    plot(KIT_AIDA(1).DAT(1).SSw, ...
        KIT_AIDA(1).DAT(1).Temp-273.15, ...
        '*b','markersize',10);
    hold on;
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(1:4),...
            Frankfurt_FRIDGE(iplt1).DAT(1).Temp(1:4)-273.15, ...
            '*r','markersize',10);
        hold on;
    end
    
ylabel('T in °C');
xlabel('SSw');
title('AIDA20@-25 +/-2.5°C');
legend('CSU CFDC',...
    'ETH INC','ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN',...
    'TAMU CFDC',...
    'KIT AIDA',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 -27.5 -23]);


%all data at -28 +/-2°C
subplot(3,1,3);
    plot(CSU_CFDC(1).DAT(2).SSw, ...
        CSU_CFDC(1).DAT(2).Temp,...
        '^k','markersize',10); 
    hold on; 
    plot(ETH_INC(1).DAT(3).SSw, ...
        ETH_INC(1).DAT(3).Temp-273.15, ...
        '^b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(1).SSw, ...
        KIT_INKA(1).DAT(1).Temp-273.15, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(4).SSw, ...
        KIT_INKA(1).DAT(4).Temp-273.15, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(1).DAT(1).SSw, ...
        Leipzig_SPIN(1).DAT(1).Temp-273.15, ...
        '^g','markersize',10);
    hold on;
    plot(PNNL_CFDC(1).DAT(1).SSw(3), ...
        PNNL_CFDC(1).DAT(1).Temp(3)-273.15, ...
        '^c','markersize',10);
    hold on;
    plot(TAMU_CFDC(1).DAT(2).SSw, ...
        TAMU_CFDC(1).DAT(2).Temp-273.15, ...
        '^','markersize',10);
    hold on;
    plot(KIT_AIDA(1).DAT(1).SSw, ...
        KIT_AIDA(1).DAT(1).Temp-273.15, ...
        '*b','markersize',10);
    hold on;
    for iplt1=1:8
        plot(Frankfurt_FRIDGE(iplt1).DAT(1).SSw(5:8),...
            Frankfurt_FRIDGE(iplt1).DAT(1).Temp(5:8)-273.15, ...
            '*r','markersize',10);
        hold on;
    end
    
ylabel('T in °C');
xlabel('SSw');
title('AIDA20@-28 +/-2°C');
legend('CSU CFDC',...
    'ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN',...
    'PNNL CFDC',...
    'TAMU CFDC',...
    'KIT AIDA',...
    'Frankfurt FRIDGE filters',...
    'Location','NorthWest');
axis([-30 20 -30 -26]);

