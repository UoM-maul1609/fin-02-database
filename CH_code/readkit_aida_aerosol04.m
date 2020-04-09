function [DATA1,DATA2]=readkit_aida_aerosol04

dir1='../KIT_AIDA_Aerosol/updated/';
d=dir([dir1,'FIN02*AIDA*.csv']);

for i=1:length(d);
    DAT(i)=readkit_aerosol_csv([dir1,d(i).name]);
end
d=dir([dir1,'FIN02*NAUA*.csv']);

for i=1:length(d);
    DAT2(i)=readkit_aerosol_csv([dir1,d(i).name]);
end

DATA1.exp=cat(2,DAT.exp)';
DATA1.TIME=cat(2,DAT.TIME)';
DATA1.SAE=cat(2,DAT.SAE)';
DATA1.NAE=cat(2,DAT.NAE)';
DATA1.MAE=cat(2,DAT.MAE)';
DATA1.CPC=cat(2,DAT.CPC)';
DATA1.SMPS_APS_TOT=cat(2,DAT.SMPS_APS_TOT)';
DATA1.SMPS_APS_SAE_minmax=cat(2,DAT.SMPS_APS_SAE_minmax)';

DATA2.exp=cat(2,DAT2.exp)';
DATA2.TIME=cat(2,DAT2.TIME)';
DATA2.SAE=cat(2,DAT2.SAE)';
DATA2.NAE=cat(2,DAT2.NAE)';
DATA2.MAE=cat(2,DAT2.MAE)';
DATA2.CPC=cat(2,DAT2.CPC)';
DATA2.SMPS_APS_TOT=cat(2,DAT2.SMPS_APS_TOT)';
DATA2.SMPS_APS_SAE_minmax=cat(2,DAT2.SMPS_APS_SAE_minmax)';








function DAT1=readkit_aerosol_csv(fileName)

fid = fopen(fileName,'r');
str=fgetl(fid);

DAT1.exp=str2num(str(end-1:end));
fgetl(fid);
fgetl(fid);

DAT1.TIME=fscanf(fid,'%d',[1 1]);
fgetl(fid);

for i=1:5
    t=fgetl(fid);
    %disp(i); disp(t);
end

% DAT1.density;
% DAT1.shape_factor;
% DAT1.CPC;

DAT1.CPC=fscanf(fid,'%f\n',[1 1]);
    t=fgetl(fid);
    
DAT1.SMPS_APS_TOT=fscanf(fid,'%f\n',[1 1]);

for i=1:9
    %fgetl(fid);
    t=fgetl(fid);
    %disp(i); disp(t);
end

DAT1.SMPS_APS_SAE_minmax=fscanf(fid,'%f\n',[1 1]);

for i=1:5
    %fgetl(fid);
    t=fgetl(fid);
    %disp(i); disp(t);
end

DAT1.lognormals01a=fscanf(fid,'%f, %f, %f\n',[3 1]);
fgetl(fid);
DAT1.lognormals01b=fscanf(fid,'%f, %f, %f\n',[3 1]);
fgetl(fid);
fgetl(fid);
fgetl(fid);
DAT1.lognormals02a=fscanf(fid,'%f, %f, %f\n',[3 1]);
fgetl(fid);
DAT1.lognormals02b=fscanf(fid,'%f, %f, %f\n',[3 1]);
fgetl(fid);
fgetl(fid);
fgetl(fid);
DAT1.lognormals03a=fscanf(fid,'%f, %f, %f\n',[3 1]);
fgetl(fid);
DAT1.lognormals03b=fscanf(fid,'%f, %f, %f\n',[3 1]);

DAT1.SAE=DAT1.lognormals02a(1);
DAT1.NAE=DAT1.lognormals01a(1);
DAT1.MAE=DAT1.lognormals03a(1);



fclose(fid);
