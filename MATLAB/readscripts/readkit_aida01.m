function DAT=readkit_aida01(filename)
% read in the data for fin02 / kit aida instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,Temp, Pres,SSw,INP,cilow_INP,cihigh_INP,...
    TimeInt,ciupper_Temp,cilower_Temp,UnTemp, ...
    ciupper_Pres, cilower_Pres,UnPres,UnSSw,ndrop,cpc,dilaer] =...
    textread(filename,'%f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   ind=1:length(Time);
   DAT(i).Time=Time(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).Pres=Pres(ind);
   DAT(i).SSw=SSw(ind);
   DAT(i).INP=INP(ind);
   DAT(i).cilow_INP=cilow_INP(ind);
   DAT(i).cihigh_INP=cihigh_INP(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).ciupper_Temp=ciupper_Temp(ind);
   DAT(i).cilower_Temp=cilower_Temp(ind);
   DAT(i).UnTemp=UnTemp(ind);
   DAT(i).ciupper_Pres=ciupper_Pres(ind);
   DAT(i).cilower_Pres=cilower_Pres(ind);
   DAT(i).UnPres=UnPres(ind);
   DAT(i).UnSSw=UnSSw(ind);
   DAT(i).ndrop=ndrop(ind);
   DAT(i).cpc=cpc(ind);
   DAT(i).dilaer=dilaer(ind);
   
end
