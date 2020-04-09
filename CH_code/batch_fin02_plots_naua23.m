% program to plot out data for comparisons

figure('name','NAUA23');

% CSU CFDC - 1 file++++++++++++++++++++++++++++++++++++++++++++++
subplot(4,2,1);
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
subplot(4,2,2);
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
subplot(4,2,3);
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

% Leipzig SPIN - 5 files++++++++++++++++++++++++++++++++++++++++++++++
subplot(4,2,4);
for iplt1=1:5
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
subplot(4,2,5);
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
subplot(4,2,6);
iplt1=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    %second line refers to NAUA23
    plot(PNNL_CFDC(iplt1).DAT(iplt2).SSw(2), ...
        PNNL_CFDC(iplt1).DAT(iplt2).INPconc(2),'^','markersize',10);

    %PNNL_CFDC(iplt1).DAT(iplt2).SSw(2),PNNL_CFDC(iplt1).DAT(iplt2).INPconc(2)
    Temp(iplt2)=mean(PNNL_CFDC(iplt1).DAT(iplt2).Temp(2)-273.15);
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
subplot(4,2,7);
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

figure('name','NAUA23 at -20°C, -25°C and -28°C');

%all data at -20 +/-1.5°C
subplot(3,1,1);

    plot(CSU_CFDC(1).DAT(2).SSw, ...
        CSU_CFDC(1).DAT(2).INP,...
        '^k','markersize',10); 
    hold on; 
    plot(CSU_CFDC(1).DAT(3).SSw, ...
        CSU_CFDC(1).DAT(3).INP,...
        '+k','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(1).SSw, ...
        ETH_INC(1).DAT(1).INPconc, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(5).SSw, ...
        ETH_INC(1).DAT(5).INPconc, ...
        '+b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(1).SSw, ...
        KIT_INKA(1).DAT(1).INPconc, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(2).SSw, ...
        KIT_INKA(1).DAT(2).INPconc, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(3).DAT(1).SSw, ...
        Leipzig_SPIN(3).DAT(1).INPconc, ...
        '^g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(1).SSw, ...
        MIT_SPIN(1).DAT(1).INPconc, ...
        '^y','markersize',10);
   hold on; 
    plot(MIT_SPIN(1).DAT(5).SSw, ...
        MIT_SPIN(1).DAT(5).INPconc, ...
        '+y','markersize',10);
    hold on; 
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).INPconc_2mu, ...
        '^','markersize',10);
    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('NAUA23@-20 +/-1.5°C');
legend('CSU CFDC','CSU CFDC','ETH INC','ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN','MIT SPIN','MIT SPIN','TAMU CFDC',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);

%all data at -25 +/-1.5°C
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
    plot(Leipzig_SPIN(2).DAT(1).SSw, ...
        Leipzig_SPIN(2).DAT(1).INPconc, ...
        '^g','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(5).DAT(1).SSw, ...
        Leipzig_SPIN(5).DAT(1).INPconc, ...
        '+g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(4).SSw, ...
        MIT_SPIN(1).DAT(4).INPconc, ...
        '^y','markersize',10);
    hold on; 
    plot(PNNL_CFDC(1).DAT(1).SSw, ...
        PNNL_CFDC(1).DAT(1).INPconc, ...
        '^c','markersize',10);

    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('NAUA23@-25 +/-1.5°C');
legend('CSU CFDC','ETH INC','ETH INC',...
    'Leipzig SPIN','Leipzig SPIN','MIT SPIN','PNNL CFDC',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);

%all data at -28 +/-1.5°C
subplot(3,1,3);
    plot(ETH_INC(1).DAT(3).SSw, ...
        ETH_INC(1).DAT(3).INPconc, ...
        '^b','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(1).DAT(1).SSw, ...
        Leipzig_SPIN(1).DAT(1).INPconc, ...
        '^g','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(4).DAT(1).SSw, ...
        Leipzig_SPIN(4).DAT(1).INPconc, ...
        '+g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(2).SSw, ...
        MIT_SPIN(1).DAT(2).INPconc, ...
        '^y','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(3).SSw, ...
        MIT_SPIN(1).DAT(3).INPconc, ...
        '+y','markersize',10);
    
set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('NAUA23@-28 +/-1.5°C');
legend('ETH INC','Leipzig SPIN','Leipzig SPIN','MIT SPIN','MIT SPIN',...
    'Location','NorthWest');
axis([-30 20 1e2 1e9]);

%%%%%%%%%%%corresponding temperatures

figure('name','Temperatures for NAUA23 at -20°C, -25°C and -28°C');

%all data at -20 +/-1.5°C
subplot(3,1,1);

    plot(CSU_CFDC(1).DAT(2).SSw, ...
        CSU_CFDC(1).DAT(2).Temp,...
        '^k','markersize',10); 
    hold on; 
    plot(CSU_CFDC(1).DAT(3).SSw, ...
        CSU_CFDC(1).DAT(3).Temp,...
        '+k','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(1).SSw, ...
        ETH_INC(1).DAT(1).Temp-273.15, ...
        '^b','markersize',10);
    hold on; 
    plot(ETH_INC(1).DAT(5).SSw, ...
        ETH_INC(1).DAT(5).Temp-273.15, ...
        '+b','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(1).SSw, ...
        KIT_INKA(1).DAT(1).Temp-273.15, ...
        '^r','markersize',10);
    hold on; 
    plot(100*KIT_INKA(1).DAT(2).SSw, ...
        KIT_INKA(1).DAT(2).Temp-273.15, ...
        '+r','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(3).DAT(1).SSw, ...
        Leipzig_SPIN(3).DAT(1).Temp-273.15, ...
        '^g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(1).SSw, ...
        MIT_SPIN(1).DAT(1).Temp-273.15, ...
        '^y','markersize',10);
   hold on; 
    plot(MIT_SPIN(1).DAT(5).SSw, ...
        MIT_SPIN(1).DAT(5).Temp-273.15, ...
        '+y','markersize',10);
    hold on; 
    plot(TAMU_CFDC(1).DAT(1).SSw, ...
        TAMU_CFDC(1).DAT(1).Temp-273.15, ...
        '^','markersize',10);
    
ylabel('T in °C');
xlabel('SSw');
title('NAUA23@-20 +/-1.5°C');
legend('CSU CFDC','CSU CFDC','ETH INC','ETH INC',...
    'KIT INKA','KIT INKA',...
    'Leipzig SPIN','MIT SPIN','MIT SPIN','TAMU CFDC',...
    'Location','NorthWest');
axis([-30 20 -22 -18]);

%all data at -25 +/-1.5°C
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
    plot(Leipzig_SPIN(2).DAT(1).SSw, ...
        Leipzig_SPIN(2).DAT(1).Temp-273.15, ...
        '^g','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(5).DAT(1).SSw, ...
        Leipzig_SPIN(5).DAT(1).Temp, ...
        '+g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(4).SSw, ...
        MIT_SPIN(1).DAT(4).Temp-273.15, ...
        '^y','markersize',10);
    hold on; 
    plot(PNNL_CFDC(1).DAT(1).SSw, ...
        PNNL_CFDC(1).DAT(1).Temp-273.15, ...
        '^c','markersize',10);

    
ylabel('T in °C');
xlabel('SSw');
title('NAUA23@-25 +/-1.5°C');
legend('CSU CFDC','ETH INC','ETH INC',...
    'Leipzig SPIN','Leipzig SPIN','MIT SPIN','PNNL CFDC',...
    'Location','NorthWest');
axis([-30 20 -27 -23]);

%all data at -28 +/-1.5°C
subplot(3,1,3);
    plot(ETH_INC(1).DAT(3).SSw, ...
        ETH_INC(1).DAT(3).Temp-273.15, ...
        '^b','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(1).DAT(1).SSw, ...
        Leipzig_SPIN(1).DAT(1).Temp-273.15, ...
        '^g','markersize',10);
    hold on; 
    plot(Leipzig_SPIN(4).DAT(1).SSw, ...
        Leipzig_SPIN(4).DAT(1).Temp-273.15, ...
        '+g','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(2).SSw, ...
        MIT_SPIN(1).DAT(2).Temp-273.15, ...
        '^y','markersize',10);
    hold on; 
    plot(MIT_SPIN(1).DAT(3).SSw, ...
        MIT_SPIN(1).DAT(3).Temp-273.15, ...
        '+y','markersize',10);
    
ylabel('T in °C');
xlabel('SSw');
title('NAUA23@-28 +/-1.5°C');
legend('ETH INC','Leipzig SPIN','Leipzig SPIN','MIT SPIN','MIT SPIN',...
    'Location','NorthWest');
axis([-30 20 -30 -25]);


