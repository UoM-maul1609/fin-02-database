function DAT=readleeds_nipi01(filename)
% read in the data for fin02 / leeds nipi instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Temp,TimeInt,INP,ci_INP,INPair,ci_INPair] =...
    textread(filename,'%f %f %f %f %f %f',...
    'headerlines',l1(1));


for i=1:1
   
   ind=1:length(Temp);
   DAT(i).Temp=Temp(ind);
   DAT(i).TimeInt=TimeInt(ind);
   DAT(i).INP=INP(ind);
   DAT(i).ci_INP=ci_INP(ind);
   DAT(i).INPair=INPair(ind);
   DAT(i).ci_INPair=ci_INPair(ind);
   
end
