function DAT=readpnnl_cfdc01(filename)
% read in the data for fin02 / pnnl cfdc instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);


[SSw, Time,Scan,Temp,ciTemp,TimeInt,ResTime,...
    ciSSw,INPconc,ciINPconc] =...
    textread(filename,'%f %f %d %f %f %d %f %f %f %f',...
    'headerlines',l1(1));

[a,ind]=unique(Scan);

for i=1:length(a)
   DAT(i).Scan=a(i);
   
   ind=find(Scan==a(i));
   
   DAT(i).Time=Time(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).ciTemp=ciTemp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).ResTime=ResTime(ind);
   DAT(i).ciSSw=ciSSw(ind);
   DAT(i).INPconc=INPconc(ind);
   DAT(i).ciINPconc=ciINPconc(ind);
   
end

