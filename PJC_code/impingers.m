% impinger times:
% see: FIN02 offline tables.pdf
% and: FIN02_ExperimentHours_NAUA.pdf

NAUA(1).exp=22;
NAUA(1).tref=datenum(2015,3,24,7,30,0);

NAUA(1).times1=[datenum(2015,3,24,8,37,38) datenum(2015,3,24,9,12,49) ...
    datenum(2015,3,24,9,13,36) datenum(2015,3,24,9,42,01) ...
    datenum(2015,3,24,9,42,45) datenum(2015,3,24,10,13,52) ...
    datenum(2015,3,24,10,14,19) datenum(2015,3,24,10,44,46) ];

NAUA(1).times2=[datenum(2015,3,24,8,34,36) datenum(2015,3,24,8,37,47) ...
    datenum(2015,3,24,8,39,40) datenum(2015,3,24,9,13,41) ...
    datenum(2015,3,24,9,14,48) datenum(2015,3,24,9,42,50) ...
    datenum(2015,3,24,9,43,47) datenum(2015,3,24,10,14,23) ...
    datenum(2015,3,24,10,15,08) datenum(2015,3,24,10,44,55)];


%---
NAUA(2).exp=23;
NAUA(2).tref=datenum(2015,3,24,11,40,0);

%---

NAUA(3).exp=24;
NAUA(3).tref=datenum(2015,3,25,7,48,0);

NAUA(3).times1=[datenum(2015,3,25,8,56,01) datenum(2015,3,25,9,25,39) ...
    datenum(2015,3,25,9,26,34) datenum(2015,3,25,9,56,15) ...
    datenum(2015,3,25,9,56,50) datenum(2015,3,25,10,27,53) ...
    datenum(2015,3,25,10,28,41) datenum(2015,3,25,10,58,27) ];

NAUA(3).exp=24;
NAUA(3).times2=[datenum(2015,3,25,8,55,11) datenum(2015,3,25,8,56,08) ...
    datenum(2015,3,25,8,56,47) datenum(2015,3,25,9,26,42) ...
    datenum(2015,3,25,9,27,35) datenum(2015,3,25,9,56,53) ...
    datenum(2015,3,25,9,57,20) datenum(2015,3,25,10,28,45) ...
    datenum(2015,3,25,10,29,13) datenum(2015,3,25,10,58,32)];
%---
NAUA(4).exp=25;
NAUA(4).tref=datenum(2015,3,25,11,30,0);
%-------------------------------------------------------------



% from FIN02_ExperimentParameters_AIDA.pdf:
AIDA(1).exp=17;
AIDA(1).tref=datenum(2015,3,24,12,13,0);

AIDA(2).exp=18;
AIDA(2).tref=datenum(2015,3,24,19,07,0);

AIDA(3).exp=19;
AIDA(3).tref=datenum(2015,3,25,12,07,0);

AIDA(4).exp=20;
AIDA(4).tref=datenum(2015,3,25,19,01,0);
