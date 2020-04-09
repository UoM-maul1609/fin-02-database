function DAT=readtamu_cfdc(filename)
% read in the data for fin02 / tamu cfdc instrument

% fid=fopen(filename,'r');
% l1=fscanf(fid,'%d %d',[2 1]);
% fclose(fid);


[SSw, Scan,Temp,ciTemp,TimeInt,ResTime,...
    ciSSw,INPconc_2mu,INPconc_5mu,ciINPconc,Time] =...
    textread(filename,'%f %d %f %f %d %f %f %f %f %f %f',...
    'headerlines',21);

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
   DAT(i).INPconc_2mu=INPconc_2mu(ind);
   DAT(i).INPconc_5mu=INPconc_5mu(ind);
   DAT(i).ciINPconc=ciINPconc(ind);
   
end

