function DAT=readkit_coldstage01(filename)
% read in the data for fin02 / kit coldstage instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Temp,TimeInt,INP,ci_INP,sigmaINP,INPair,ci_INPair,sigmaINPair] =...
    textread(filename,'%f %f %f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   
   ind=1:length(Temp);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).INP=INP(ind);
   DAT(i).ci_INP=ci_INP(ind);
   DAT(i).sigmaINP=sigmaINP(ind);
   
   DAT(i).INPair=INPair(ind);
   DAT(i).ci_INPair=ci_INPair(ind);
   DAT(i).sigmaINPair=sigmaINPair(ind);
   
end
