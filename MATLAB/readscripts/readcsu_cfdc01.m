function DAT=readcsu_cfdc01(filename)
% read in the data for fin02 / csu cfdc instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,Scan,ResTime,TimeInt,SSw,...
    UnSSw, Temp, UnT,INP,UnINP,...
    INP_165,UnINP165,Imp_Flag,Break_Flag,Aero_Flag] =...
    textread(filename,'%f %d %f %d %f %f %f %f %f %f %f %f %d %d %d',...
    'headerlines',l1(1)+2);

[a,ind]=unique(Scan);

for i=1:length(a)
   DAT(i).Scan=a(i);
   
   ind=find(Scan==a(i));
   
   DAT(i).Time=Time(ind);
   DAT(i).ResTime=ResTime(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).UnSSw=UnSSw(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).UnT=UnT(ind);
   DAT(i).INP=INP(ind); %.*1000;
   DAT(i).UnINP=UnINP(ind); %.*1000;
   DAT(i).INP_165=INP_165(ind); %.*1000;
   DAT(i).UnINP165=UnINP165(ind); %.*1000;
   DAT(i).Imp_Flag=Imp_Flag(ind);
   DAT(i).Break_Flag=Break_Flag(ind);
   DAT(i).Aero_Flag=Aero_Flag(ind);
   
end
