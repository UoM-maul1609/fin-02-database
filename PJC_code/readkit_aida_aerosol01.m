function DAT=readkit_aida_aerosol01
% this function read the xlsx files and calculates various important
% parameters 

% read in data
[NUMERIC1a,TXT1a]=xlsread('../KIT_AIDA_Aerosol/FIN02_1-15_AIDA_sd-fit.xls');
[NUMERIC1n,TXT1n]=xlsread('../KIT_AIDA_Aerosol/FIN02_1-21_NAUA_sd-fit.xls');
[NUMERIC1n_p2,TXT1n_p2]=xlsread('../KIT_AIDA_Aerosol/FIN02_1-21_NAUA_sd-fit_p2.xls');
[NUMERIC2a,TXT2a]=xlsread('../KIT_AIDA_Aerosol/FIN02_21-27_AIDA_sd-fit.xls');
[NUMERIC2n,TXT2n]=xlsread('../KIT_AIDA_Aerosol/FIN02_26-29_NAUA_sd-fit.xls');

[NUMERIC3a,TXT3a]=xlsread('../KIT_AIDA_Aerosol/FIN02_17_AIDA_sd-fit.xls');
[NUMERIC4a,TXT4a]=xlsread('../KIT_AIDA_Aerosol/FIN02_18_AIDA_sd-fit.xls');
[NUMERIC5a,TXT5a]=xlsread('../KIT_AIDA_Aerosol/FIN02_19_AIDA_sd-fit.xls');
[NUMERIC6a,TXT6a]=xlsread('../KIT_AIDA_Aerosol/FIN02_20_AIDA_sd-fit.xls');

[NUMERIC3n,TXT3n]=xlsread('../KIT_AIDA_Aerosol/FIN02_22_NAUA_sd-fit.xls');
[NUMERIC4n,TXT4n]=xlsread('../KIT_AIDA_Aerosol/FIN02_23_NAUA_sd-fit.xls');
[NUMERIC5n,TXT5n]=xlsread('../KIT_AIDA_Aerosol/FIN02_24_NAUA_sd-fit.xls');
[NUMERIC6n,TXT6n]=xlsread('../KIT_AIDA_Aerosol/FIN02_25_NAUA_sd-fit.xls');


% append data together
% AIDA:
NUM_A=[NUMERIC1a;NUMERIC3a;NUMERIC4a;NUMERIC5a;NUMERIC6a;NUMERIC2a];
TXT_A=[TXT1a;TXT3a(2:end,:);TXT4a(2:end,:);TXT5a(2:end,:);TXT6a(2:end,:);TXT2a(2:end,:)];
% NAUA:
NUM_N=[NUMERIC1n;NUMERIC1n_p2;NUMERIC3n;NUMERIC4n;NUMERIC5n;NUMERIC6n;NUMERIC2n];
TXT_N=[TXT1n;TXT1n_p2(2:end,:);TXT3n(2:end,:);TXT4n(2:end,:);TXT5n(2:end,:);TXT6n(2:end,:);TXT2n(2:end,:)];


% all data in struct for AIDA
expnum=NUM_A(:,1);
% [a,i]=unique(expnum);
a=expnum;
l1=length(NUM_A(1,:))+1;
for i=1:length(a)
    DAT.AIDA(i).expnum=a(i);
    DAT.AIDA(i).typ=TXT_A{i+1,4};
    DAT.AIDA(i).tref=x2mdate(NUM_A(i,4));
    DAT.AIDA(i).tref2=datestr(x2mdate(NUM_A(i,4)));
    
    DAT.AIDA_tref(i)=(x2mdate(NUM_A(i,4)));
    DAT.AIDA_tref2{i}=datestr(x2mdate(NUM_A(i,4)));

    for j=6:l1
       eval(['DAT.AIDA(i).',TXT_A{1,j},'=NUM_A(i,j-1);']);
    end
    DAT.AIDA_exp=expnum;
end

% all data in struct for NAUA
expnum=NUM_N(:,1);
% [a,i]=unique(expnum);
a=expnum;
l1=length(NUM_N(1,:))+1;
for i=1:length(a)
    DAT.NAUA(i).expnum=a(i);
    DAT.NAUA(i).typ=TXT_N{i+1,4};
    DAT.NAUA(i).tref=x2mdate(NUM_N(i,4));
    DAT.NAUA(i).tref2=datestr(x2mdate(NUM_N(i,4)));
    
    DAT.NAUA_tref(i)=(x2mdate(NUM_N(i,4)));
    DAT.NAUA_tref2{i}=datestr(x2mdate(NUM_N(i,4)));

    for j=6:l1
       eval(['DAT.NAUA(i).',TXT_N{1,j},'=NUM_N(i,j-1);']);
    end
    DAT.NAUA_exp=expnum;
end

