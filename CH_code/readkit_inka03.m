function DAT=readkit_inka03(filename)
% read in the data for fin02 / kit inka instrument

% changed on 2016-07-11 for the new data version, Corinna Hoose

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,Scan,Temp,ciTemp,SSw,ciSSw,INPconc,ciINPconc,...
    TimeInt,ResTime] =...
    textread(filename,'%d %d %f %d %f %f %f %f %d %f',...
    'headerlines',l1(1)+1);


[a,ind]=unique(Scan);

for i=1:length(a)
   DAT(i).Scan=a(i);
   
   ind=find(Scan==a(i));
   
   DAT(i).Time=Time(ind);

   DAT(i).Temp=Temp(ind);
   DAT(i).ciTemp=ciTemp(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).ciSSw=ciSSw(ind);
   DAT(i).INPconc=INPconc(ind);
   DAT(i).ciINPconc=ciINPconc(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).ResTime=ResTime(ind);
   
end

