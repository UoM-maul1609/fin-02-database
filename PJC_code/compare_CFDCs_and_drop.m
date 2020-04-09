function compare_CFDCs_and_drop(P_imping,CSU_CFDC_p,ETH_INC_p,KIT_INKA_p,Leipzig_SPIN_p,MIT_SPIN_p,PNNL_CFDC_p,TAMU_CFDC_p,KIT_AIDA_p,text1)
                            
                            
figure;
dat=CSU_CFDC_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'rx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=ETH_INC_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'gx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=KIT_INKA_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'bx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=Leipzig_SPIN_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'mx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=MIT_SPIN_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'cx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=PNNL_CFDC_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'kx','linewidth',3,'markersize',10);hold on;
clear ns;


dat=TAMU_CFDC_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
end
errorbar(ns,mean(dat.ns(:,:),2), ...
    mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'yx','linewidth',3,'markersize',10);hold on;
clear ns;

dat=KIT_AIDA_p;
for i=1:length(dat.T)
    ns(i)=exp(P_imping(1).*dat.T(i)+P_imping(2));
%     plot([ns ns],[dat.ns(:,2) dat.ns(i,3)],'color',[0.5 0.5 0.5],'linewidth',2,'linewidth',3,'markersize',10);hold on;
end
errorbar(ns,dat.ns(:,1), ...
    dat.ns(:,2),dat.ns(:,3),'color',[0.5 0.5 0.5],'linewidth',2,'linestyle','none','marker','x');hold on;
clear ns;

% errorbar(ns,mean(dat.ns(:,:),2), ...
%     mean(dat.ns(:,:),2)-dat.ns(:,1),dat.ns(:,2)-mean(dat.ns(:,:),2),'k')
% clear ns;


set(gca,'xscale','log','yscale','log')
ax=axis;
axis([min(ax) max(ax) min(ax) max(ax)]);

legend([text1,{'AIDA'}],'location','best');

