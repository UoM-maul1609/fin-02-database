function plot_aerosol_and_correction(lnsigma,Dm,NAE,rho)

figure
dp=logspace(log10(10e-9),log10(10e-6),1000); % mid-points
plot(dp,NAE./(sqrt(2.*pi).*lnsigma).*exp(-log(dp./Dm).^2./(2.*lnsigma.^2)))
ylabel('dN/dlog D_p')
xlabel('D_p')
grid
set(gca,'xscale','log')


% split into bins
dedges=(dp(1:end-1)+dp(2:end))./2;
dedges=[dedges(1).*0.1 dedges dedges(end).*10];
dlogd=log(dedges(2:end))-log(dedges(1:end-1));
N=NAE.*0.5.*(erfc(-(log(dedges(2:end))-log(Dm) )./(lnsigma.*sqrt(2))) - ...
    erfc(-(log(dedges(1:end-1))-log(Dm) )./(lnsigma.*sqrt(2))));

hold on;
plot(dp,N./dlogd,'g--');



% calculate loss factors:
frac_loss=zeros(length(dp),8);
Nloss=N;
for i=1:length(dp)
    frac_loss(i,:)=aerosol_losses(dp(i));
    frac=prod(frac_loss(i,:)).*frac_loss(i,4).^4;
    Nloss(i)=Nloss(i).*frac;
end
plot(dp,Nloss./dlogd,'r--');

% calculate second moment:
S=NAE.*pi.*exp(2.*log(Dm)+2.*lnsigma.^2);
Scalc=sum(pi.*dp.^2.*N);
Scalc2=sum(pi.*dp.^2.*Nloss);

disp(['S,Scalc: ',num2str(S),' ',num2str(Scalc),' ',num2str(Scalc2)]);
