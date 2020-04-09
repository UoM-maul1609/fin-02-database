function [DATA1,DATA2]=readkit_aida_aerosol03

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
DATA1.SMPS_APS_TOT=cat(2,DAT.SMPS_APS_TOT)';


DATA2.exp=cat(2,DAT2.exp)';
DATA2.TIME=cat(2,DAT2.TIME)';
DATA2.SAE=cat(2,DAT2.SAE)';
DATA2.NAE=cat(2,DAT2.NAE)';
DATA2.MAE=cat(2,DAT2.MAE)';
DATA2.SMPS_APS_TOT=cat(2,DAT2.SMPS_APS_TOT)';








function DAT1=readkit_aerosol_csv(fileName)

fid = fopen(fileName,'r');
str=fgetl(fid);

DAT1.exp=str2num(str(end-1:end));
fgetl(fid);
fgetl(fid);

DAT1.TIME=fscanf(fid,'%d',[1 1]);
fgetl(fid);

for i=1:7
    t=fgetl(fid);
    %disp(i); disp(t);
end

% DAT1.density;
% DAT1.shape_factor;
% DAT1.CPC;

DAT1.SMPS_APS_TOT=fscanf(fid,'%f\n',[1 1]);

for i=1:15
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
