function [SAE,MAE]=calc_aerosol_naua(DATA2,NAUA,exp)

ind=find(DATA2.exp==exp);
[a,ind2]=sort(DATA2.TIME(ind));
ind3=ind(ind2);

ind4=find(cat(2,NAUA.exp)==exp);

SAE=nanmean(interp1(DATA2.TIME(ind3)./86400+NAUA(ind4).tref,...
    DATA2.SAE(ind3),...
    NAUA(ind4).times1)).*1e-12.*1e6; % m^2 m^-3;
MAE=nanmean(interp1(DATA2.TIME(ind3)./86400+NAUA(ind4).tref,...
    DATA2.MAE(ind3),...
    NAUA(ind4).times1)).*1e-6.*1e-3; % kg m^-3;
