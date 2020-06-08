function DAT=readcnr_isac01(filename)
% read in the data for fin02 / cnr isac instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,SSw,Scan,Temp, TimeInt,ciSSw,INPair,ciINPair] =...
    textread(filename,'%f %f %d %f %f %f %f %f',...
    'headerlines',l1(1));
[a,ind]=unique(Scan);


for i=1:length(a)
   DAT(i).Scan=a(i);
   
   ind=find(Scan==a(i));
   DAT(i).Time=Time(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).ciSSw=ciSSw(ind);
   DAT(i).INPair=INPair(ind);
   DAT(i).ciINPair=ciINPair(ind);
   
end
