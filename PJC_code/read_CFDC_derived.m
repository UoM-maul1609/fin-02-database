function dat=read_CFDC_derived(fn)

d1=dlmread(fn,' ',1,0);

dat.T=d1(:,1);
dat.ns=d1(:,2);

[r,c]=size(d1);

if c>2
    dat.ns_165=d1(:,3);
    dat.T=dat.T+273.15;
end
