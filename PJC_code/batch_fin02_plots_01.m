% program to plot out data for comparisons

figure('name','mystery samples');



% Bielefeld - 1st to 4th files+++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,1);
iplt1=1;
iplt2_max=length(BIELEFELD(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(BIELEFELD(iplt1).DAT(iplt2).Temp, ...
        BIELEFELD(iplt1).DAT(iplt2).INP_wat);

    hold on;
end

iplt1=2;
iplt2_max=length(BIELEFELD(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(BIELEFELD(iplt1).DAT(iplt2).Temp, ...
        BIELEFELD(iplt1).DAT(iplt2).INP_wat,'r');

    hold on;
end

iplt1=3;
iplt2_max=length(BIELEFELD(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(BIELEFELD(iplt1).DAT(iplt2).Temp, ...
        BIELEFELD(iplt1).DAT(iplt2).INP_wat,'g');

    hold on;
end

iplt1=4;
iplt2_max=length(BIELEFELD(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(BIELEFELD(iplt1).DAT(iplt2).Temp, ...
        BIELEFELD(iplt1).DAT(iplt2).INP_wat,'b');

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('Bielefeld');
%--------------------------------------------------------------------------

% CNR ISAC - 1st to 4th files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,2);
iplt1=1;
iplt2_max=length(CNR_ISAC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CNR_ISAC(iplt1).DAT(iplt2).SSw, ...
        CNR_ISAC(iplt1).DAT(iplt2).INPair,'^','markersize',10);

    hold on;
end

iplt1=2;
iplt2_max=length(CNR_ISAC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CNR_ISAC(iplt1).DAT(iplt2).SSw, ...
        CNR_ISAC(iplt1).DAT(iplt2).INPair,'^r','markersize',10);

    hold on;
end

iplt1=3;
iplt2_max=length(CNR_ISAC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CNR_ISAC(iplt1).DAT(iplt2).SSw, ...
        CNR_ISAC(iplt1).DAT(iplt2).INPair,'^g','markersize',10);

    hold on;
end

iplt1=4;
iplt2_max=length(CNR_ISAC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CNR_ISAC(iplt1).DAT(iplt2).SSw, ...
        CNR_ISAC(iplt1).DAT(iplt2).INPair,'b^','markersize',10);

    hold on;
end

% set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('CNR ISAC');
%--------------------------------------------------------------------------

% CSU CFDC - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,3);
iplt1=1;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'r','markersize',5);

    hold on;
end

iplt1=3;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'g','markersize',5);

    hold on;
end

iplt1=4;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'b','markersize',5);

    hold on;
end

iplt1=5;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'m','markersize',5);

    hold on;
end

iplt1=6;
iplt2_max=length(CSU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_CFDC(iplt1).DAT(iplt2).SSw, ...
        CSU_CFDC(iplt1).DAT(iplt2).INP,'c','markersize',5);

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('CSU CFDC');
%--------------------------------------------------------------------------



% CSU impinger - 1st to 2nd files++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,4);
iplt1=1;
iplt2_max=length(CSU_impinger(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_impinger(iplt1).DAT(iplt2).Temp, ...
        CSU_impinger(iplt1).DAT(iplt2).INPw);

    hold on;
end

iplt1=2;
iplt2_max=length(CSU_impinger(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(CSU_impinger(iplt1).DAT(iplt2).Temp, ...
        CSU_impinger(iplt1).DAT(iplt2).INPw,'r');

    hold on;
end


set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('CSU impinger');
%--------------------------------------------------------------------------


% ETH INC - 1st to 6th files+++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,5);
iplt1=1;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'r','markersize',5);

    hold on;
end

iplt1=3;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'g','markersize',5);

    hold on;
end

iplt1=4;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'b','markersize',5);

    hold on;
end

iplt1=5;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'m','markersize',5);

    hold on;
end

iplt1=6;
iplt2_max=length(ETH_INC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(ETH_INC(iplt1).DAT(iplt2).SSw, ...
        ETH_INC(iplt1).DAT(iplt2).INPconc,'c','markersize',5);

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('ETH INC');
%--------------------------------------------------------------------------


% KIT AIDA - 1st to 4th files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,6);
iplt1=1;
iplt2_max=length(KIT_AIDA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_AIDA(iplt1).DAT(iplt2).Temp, ...
        KIT_AIDA(iplt1).DAT(iplt2).INP);

    hold on;
end

iplt1=2;
iplt2_max=length(KIT_AIDA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_AIDA(iplt1).DAT(iplt2).Temp, ...
        KIT_AIDA(iplt1).DAT(iplt2).INP,'r');

    hold on;
end

iplt1=3;
iplt2_max=length(KIT_AIDA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_AIDA(iplt1).DAT(iplt2).Temp, ...
        KIT_AIDA(iplt1).DAT(iplt2).INP,'g');

    hold on;
end

iplt1=4;
iplt2_max=length(KIT_AIDA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_AIDA(iplt1).DAT(iplt2).Temp, ...
        KIT_AIDA(iplt1).DAT(iplt2).INP,'b');

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('T (K)');
title('KIT AIDA');
%--------------------------------------------------------------------------


% KIT Coldstage - 1st to 4th files+++++++++++++++++++++++++++++++++++++++++
subplot(5,3,7);
iplt1=1;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
        KIT_COLDSTAGE(iplt1).DAT(iplt2).INP);

    hold on;
end

iplt1=2;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
        KIT_COLDSTAGE(iplt1).DAT(iplt2).INP,'r');

    hold on;
end

iplt1=3;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
        KIT_COLDSTAGE(iplt1).DAT(iplt2).INP,'g');

    hold on;
end

iplt1=4;
iplt2_max=length(KIT_COLDSTAGE(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_COLDSTAGE(iplt1).DAT(iplt2).Temp, ...
        KIT_COLDSTAGE(iplt1).DAT(iplt2).INP,'b');

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('KIT Coldstage');
%--------------------------------------------------------------------------


% KIT INKA - 1st to 6th files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,8);
iplt1=1;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'^','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'r^','markersize',5);

    hold on;
end

iplt1=3;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'g^','markersize',5);

    hold on;
end

iplt1=4;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'b^','markersize',5);

    hold on;
end

iplt1=5;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'m^','markersize',5);

    hold on;
end

iplt1=6;
iplt2_max=length(KIT_INKA(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(KIT_INKA(iplt1).DAT(iplt2).SSw, ...
        KIT_INKA(iplt1).DAT(iplt2).INPconc,'c^','markersize',5);

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('KIT INKA');
%--------------------------------------------------------------------------


% Leeds NIPI - not sure what they've done, so just plot them all out+++++++
subplot(5,3,9);
iplt1=1;
iplt1_max=length(Leeds_NIPI);
iplt2_max=length(Leeds_NIPI(iplt1).DAT);

for iplt1=1:iplt1_max
    for iplt2=1:iplt2_max
        plot(Leeds_NIPI(iplt1).DAT(iplt2).Temp+273.15, ...
            Leeds_NIPI(iplt1).DAT(iplt2).INP);

        hold on;
    end
end

set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('Leeds NIPI');
%--------------------------------------------------------------------------


% Leipzig SPIN - first 9 files then last 8+++++++++++++++++++++++++++++++++
subplot(5,3,10);
iplt1=1;
iplt2_max=length(Leipzig_SPIN(iplt1).DAT);
for iplt1=1:9
    for iplt2=1:iplt2_max
        plot(Leipzig_SPIN(iplt1).DAT(iplt2).SSw, ...
            Leipzig_SPIN(iplt1).DAT(iplt2).INPconc,'','markersize',5);
        hold on;
    end
end

for iplt1=10:17
    for iplt2=1:iplt2_max
        plot(Leipzig_SPIN(iplt1).DAT(iplt2).SSw, ...
            Leipzig_SPIN(iplt1).DAT(iplt2).INPconc,'r','markersize',5);
        hold on;
    end
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('Leipzig SPIN');
%--------------------------------------------------------------------------

% Mainz acoustic levitator - not sure what they've done, so just plot them all out+++++++
subplot(5,3,11);
iplt1=1;
iplt1_max=length(Mainz_AL);
iplt2_max=length(Mainz_AL(iplt1).DAT);

for iplt1=1:iplt1_max
    for iplt2=1:iplt2_max
        plot(Mainz_AL(iplt1).DAT(iplt2).Temp, ...
            Mainz_AL(iplt1).DAT(iplt2).INPw);

        hold on;
    end
end

set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('Mainz AL');
%--------------------------------------------------------------------------


% MIT SPIN - 1st to 4th files++++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,12);
iplt1=1;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(MIT_SPIN(iplt1).DAT(iplt2).SSw, ...
        MIT_SPIN(iplt1).DAT(iplt2).INPconc,'','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(MIT_SPIN(iplt1).DAT(iplt2).SSw, ...
        MIT_SPIN(iplt1).DAT(iplt2).INPconc,'r','markersize',5);

    hold on;
end

iplt1=3;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(MIT_SPIN(iplt1).DAT(iplt2).SSw, ...
        MIT_SPIN(iplt1).DAT(iplt2).INPconc,'g','markersize',5);

    hold on;
end

iplt1=4;
iplt2_max=length(MIT_SPIN(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(MIT_SPIN(iplt1).DAT(iplt2).SSw, ...
        MIT_SPIN(iplt1).DAT(iplt2).INPconc,'b','markersize',5);

    hold on;
end


set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('MIT SPIN');
%--------------------------------------------------------------------------



% NC Coldstage - 1st to 3rd files++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,13);
iplt1=1;
iplt2_max=length(NC_STATE_CS(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(NC_STATE_CS(iplt1).DAT(iplt2).Temp, ...
        NC_STATE_CS(iplt1).DAT(iplt2).INP);

    hold on;
end

iplt1=2;
iplt2_max=length(NC_STATE_CS(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(NC_STATE_CS(iplt1).DAT(iplt2).Temp, ...
        NC_STATE_CS(iplt1).DAT(iplt2).INP,'r');

    hold on;
end

iplt1=3;
iplt2_max=length(NC_STATE_CS(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(NC_STATE_CS(iplt1).DAT(iplt2).Temp, ...
        NC_STATE_CS(iplt1).DAT(iplt2).INP,'g');

    hold on;
end


set(gca,'yscale','log');
ylabel({'number of INP per',' litre of water'});
xlabel('T (K)');
title('NC State Coldstage');
%--------------------------------------------------------------------------

% PNNL CFDC - 1st to 2nd files+++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,14);
iplt1=1;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(PNNL_CFDC(iplt1).DAT(iplt2).SSw, ...
        PNNL_CFDC(iplt1).DAT(iplt2).INPconc,'^','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(PNNL_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(PNNL_CFDC(iplt1).DAT(iplt2).SSw, ...
        PNNL_CFDC(iplt1).DAT(iplt2).INPconc,'r^','markersize',5);

    hold on;
end

set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('PNNL CFDC');
%--------------------------------------------------------------------------


% TAMU CFDC - 1st to 4th files+++++++++++++++++++++++++++++++++++++++++++++
subplot(5,3,15);
iplt1=1;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(TAMU_CFDC(iplt1).DAT(iplt2).SSw, ...
        TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu,'','markersize',5);

    hold on;
end

iplt1=2;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(TAMU_CFDC(iplt1).DAT(iplt2).SSw, ...
        TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu,'r','markersize',5);

    hold on;
end

iplt1=3;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(TAMU_CFDC(iplt1).DAT(iplt2).SSw, ...
        TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu,'g','markersize',5);

    hold on;
end

iplt1=4;
iplt2_max=length(TAMU_CFDC(iplt1).DAT);
for iplt2=1:iplt2_max
    plot(TAMU_CFDC(iplt1).DAT(iplt2).SSw, ...
        TAMU_CFDC(iplt1).DAT(iplt2).INPconc_2mu,'b','markersize',5);

    hold on;
end


% Frankfurt FRIDGE


set(gca,'yscale','log');
ylabel({'number of INP per',' m^3 of air'});
xlabel('SSw');
title('TAMU CFDC');
%--------------------------------------------------------------------------

% print -dpng first_cut.png
