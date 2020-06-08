function DAT=readtamu_cfdc_v2(filename)
% read in the data for fin02 / tamu cfdc instrument

% fid=fopen(filename,'r');
% l1=fscanf(fid,'%d %d',[2 1]);
% fclose(fid);


[Time, SSw,Temp,ResTime,INPconc_2mu,INPconc_5mu,WDBTFlag] =...
    textread(filename,'%d %f %f %d %f %f %d','headerlines',20,'delimiter',',');

[a,ind]=unique(Temp); % dodgy, but temperature doesn't change, so use this for "scan number"

for i=1:length(a)
   DAT(i).Scan=a(i);
   
   ind=find(Temp==a(i));
   
   DAT(i).Time=Time(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).ciTemp=NaN;
   DAT(i).TimeInt=NaN;
   DAT(i).ResTime=ResTime(ind);
   DAT(i).ciSSw=NaN;
   DAT(i).INPconc_2mu=INPconc_2mu(ind);
   DAT(i).INPconc_5mu=INPconc_5mu(ind);
   DAT(i).ciINPconc=INPconc_2mu(ind).*0.39;
   DAT(i).Break_Flag=WDBTFlag(ind);
   
end

