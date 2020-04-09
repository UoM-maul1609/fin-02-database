function DAT=readfrankfurt_FRIDGE_dep02(filename)
% read in the data for fin02 / Frankfurt FRIDGE deposition instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

%line 19: sampling time
%"Aerosol was collected from ... to ..." 
dummy=textread(filename,'%s',8,'headerlines',18);
sampling_start=dummy{5};
sampling_stop=dummy{7};

[Temp,SSw,INPair,ciINPair] =...
    textread(filename,'%f %f %f %f',...
    'headerlines',l1(1));
% [a,ind]=unique(Scan);


for i=1:1
    ind=1:length(Temp);
    DAT(i).Temp=Temp(ind);
    DAT(i).SSw=SSw(ind);
    DAT(i).INPair=INPair(ind);
    DAT(i).ciINPair=ciINPair(ind);
    %convert times to seconds since midnight
    DAT(i).sampling_start=86400*mod(datenum(sampling_start,'HH:MM:SS'),1);
    DAT(i).sampling_stop=86400*mod(datenum(sampling_stop,'HH:MM:SS'),1);
end
