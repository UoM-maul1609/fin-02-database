function DAT=readfrankfurt_FRIDGE_wet01(filename)
% read in the data for fin02 / Frankfurt FRIDGE wet suspension instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Temp,INPair,ciINPair] =...
    textread(filename,'%f %f %f',...
    'headerlines',l1(1));
% [a,ind]=unique(Scan);


for i=1:1
    ind=1:length(Temp);
    DAT(i).Temp=Temp(ind);
    DAT(i).INPair=INPair(ind);
    DAT(i).ciINPair=ciINPair(ind);
end
