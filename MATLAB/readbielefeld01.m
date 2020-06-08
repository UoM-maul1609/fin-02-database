function DAT=readbielefeld01(filename)
% read in the data for fin02 / bielefeld instrument

fid=fopen(filename,'r');
l1=fscanf(fid,'%d %d',[2 1]);
fclose(fid);

[Time,Temp,Timeint,INP_wat,ci_INP_wat,...
    INP_air, ci_INP_air, conc_fac,exp1] =...
    textread(filename,'%d %f %d %f %f %f %f %f %d',...
    'headerlines',l1(1));

[a,ind]=unique(exp1);

for i=1:length(a)
   DAT(i).exp1=a(i);
   
   ind=find(exp1==a(i));
   DAT(i).Time=Time(ind);
   DAT(i).Temp=Temp(ind);
   DAT(i).Timeint=Timeint(ind);
   DAT(i).INP_wat=INP_wat(ind);
   DAT(i).ci_INP_wat=ci_INP_wat(ind);
   DAT(i).INP_air=INP_air(ind);
   DAT(i).ci_INP_air=ci_INP_air(ind);
   DAT(i).conc_fac=conc_fac(ind);
   
end
