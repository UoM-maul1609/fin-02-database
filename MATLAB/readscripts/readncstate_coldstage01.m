function DAT=readncstate_coldstage01(filename)
% read in the data for fin02 / nc state coldstage instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,Temp,TimeInt,INP,ci_Tf,INPair,ci_Tf2] =...
    textread(filename,'%f %f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   
   ind=1:length(Temp);
   DAT(i).Time=Time(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).INP=INP(ind);
   DAT(i).ci_Tf=ci_Tf(ind);
   DAT(i).INPair=INPair(ind);
   DAT(i).ci_Tf2=ci_Tf2(ind);
   ind=find(ci_Tf==-9999);
   DAT(i).ci_Tf(ind)=NaN;
   ind=find(ci_Tf2==-9999);
   DAT(i).ci_Tf2(ind)=NaN;

   ind=find(INP==-9999);
   DAT(i).INP(ind)=NaN;
   ind=find(INPair==-9999);
   DAT(i).INPair(ind)=NaN;
   DAT(i).Temp(ind)=NaN;
end
