function [Dm,lnsigma]=distribution_parameters(NAE,SAE,MAE,RHOE)

lnsigma = 2./3.*log(6.*MAE/(NAE*pi*RHOE))-log(SAE/(NAE*pi));
lnsigma = sqrt(lnsigma);

lnDm = 0.5.*log(SAE/(NAE*pi))-lnsigma.^2;
Dm=exp(lnDm);
