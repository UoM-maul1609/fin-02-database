function DAT=readmainz_al01(filename)
% read in the data for fin02 / mainz acoustic levitator instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Temp,TimeInt,INPw,ci_INPw,INPa,ci_INPa] =...
    textread(filename,'%f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   
   ind=1:length(Temp);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).INPw=INPw(ind);
   DAT(i).ci_INPw=ci_INPw(ind);
   DAT(i).INPa=INPa(ind);
   DAT(i).ci_INPa=ci_INPa(ind);
   
   ind1=find(DAT(i).ci_INPa==-9999);DAT(i).ci_INPa(ind1)=NaN;
end
