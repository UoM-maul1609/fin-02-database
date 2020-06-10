function DAT=readcsu_impinger01(filename)
% read in the data for fin02 / csu impinger instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Temp,TimeInt,INPw,ciu_INPw,cil_INPw,INPa,ciu_INPa,cil_INPa] =...
    textread(filename,'%f %f %f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   
   ind=1:length(Temp);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).INPw=INPw(ind);
   DAT(i).ciu_INPw=ciu_INPw(ind);
   DAT(i).cil_INPw=cil_INPw(ind);
   DAT(i).INPa=INPa(ind);
   DAT(i).ciu_INPa=ciu_INPa(ind);
   DAT(i).cil_INPa=cil_INPa(ind);
   
end
