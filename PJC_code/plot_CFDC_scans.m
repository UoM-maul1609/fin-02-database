function [CSU_CFDC_p,ETH_INC_p,KIT_INKA_p,Leipzig_SPIN_p,...
    MIT_SPIN_p,PNNL_CFDC_p,TAMU_CFDC_p]=...
        plot_CFDC_scans(flag,CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
        PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2,text1)

sp_flag=true;

Tcols=linspace(240,255,64);
map1=hot(64)
map1=map1(end:-1:1,:);
SSw_bins=-20:5:25;
% ATD- NAUA22, NAUA23, AIDA17, AIDA20
atd_aida_exps=[17 20];
atd_aida_times=[datenum(2015,3,24,9,17,0) datenum(2015,3,24,12,43,0);
    datenum(2015,3,25,15,35,0) datenum(2015,3,25,19,14,0)];
atd_naua_exps=[22 23];
atd_naua_times=[datenum(2015,3,24,7,30,0) datenum(2015,3,24,11,40,0);
    datenum(2015,3,24,11,40,0) datenum(2015,3,24,19,30,0)];
% Argentina - NAUA24, NAUA25, AIDA18, AIDA19, 
ad_aida_exps=[18 19];
ad_aida_times=[datenum(2015,3,24,16,25,0) datenum(2015,3,24,19,40,0);
    datenum(2015,3,25,8,15,0) datenum(2015,3,25,12,29,0)];
ad_naua_exps=[24 25];
ad_naua_times=[datenum(2015,3,25,7,35,0) datenum(2015,3,25,11,30,0);
    datenum(2015,3,25,11,30,0) datenum(2015,3,25,19,00,0)];
figure;

switch flag
    case 'atd'
        if sp_flag
            subplot(421)
        end
        % CFDCs
        % CSU:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(CSU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=nanmean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=nanmean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        % save the data:
                        CSU_CFDC_p.SSw(k,:)=SSw_bins;
                        CSU_CFDC_p.ns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        CSU_CFDC_p.stdns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(CSU_CFDC_p.SSw(k,:))-1
                            ind=find(CSU_CFDC_p.SSw(k,l)<=CSU_CFDC(i).DAT(j).SSw(:) & CSU_CFDC_p.SSw(k,l+1)>CSU_CFDC(i).DAT(j).SSw(:));
                            CSU_CFDC_p.ns(k,l)=nanmean(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                            CSU_CFDC_p.stdns(k,l)=nanstd(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                        end
                        errorbar(CSU_CFDC_p.SSw(k,:),CSU_CFDC_p.ns(k,:),CSU_CFDC_p.stdns(k,:) ,'.','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        k=k+1;
                    end
                end
            end
            
            if(length(find(i==naua_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=nanmean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=nanmean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        
                        % save the data:
                        CSU_CFDC_p.SSw(k,:)=SSw_bins;
                        CSU_CFDC_p.ns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        CSU_CFDC_p.stdns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(CSU_CFDC_p.SSw(k,:))-1
                            ind=find(CSU_CFDC_p.SSw(k,l)<=CSU_CFDC(i).DAT(j).SSw(:) & CSU_CFDC_p.SSw(k,l+1)>CSU_CFDC(i).DAT(j).SSw(:));
                            CSU_CFDC_p.ns(k,l)=nanmean(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                            CSU_CFDC_p.stdns(k,l)=nanstd(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                        end
                        errorbar(CSU_CFDC_p.SSw(k,:),CSU_CFDC_p.ns(k,:),CSU_CFDC_p.stdns(k,:) ,'.','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;

                        
                        k=k+1;
                    end
                end
            end
        end
        h1=title('ATD')
%        set(h1,'position',[25.9647 1.0593e+38 17.3205])

        % ETH:
        if sp_flag
            subplot(422)
        end
        aida_flag=[1 6];
        naua_flag=[2];
        k=1;
        for i=aida_flag
            for j=1:length(ETH_INC(i).DAT)
                if(i==1)
                    SA1=SAE1;
                else
                    SA1=SAE2;
                end

                ind=find(ETH_INC(i).DAT(j).SSw>0 & ETH_INC(i).DAT(j).INPconc>0);
                T=nanmean(ETH_INC(i).DAT(j).Temp(ind));
                
                
                % save the data:
                ETH_INC_p.SSw(k,:)=SSw_bins;
                ETH_INC_p.ns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));
                ETH_INC_p.stdns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));

                for l=1:length(ETH_INC_p.SSw(k,:))-1
                    ind=find(ETH_INC_p.SSw(k,l)<=ETH_INC(i).DAT(j).SSw(:) & ETH_INC_p.SSw(k,l+1)>ETH_INC(i).DAT(j).SSw(:));
                    ETH_INC_p.ns(k,l)=nanmean(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                    ETH_INC_p.stdns(k,l)=nanstd(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                end
                errorbar(ETH_INC_p.SSw(k,:),ETH_INC_p.ns(k,:),ETH_INC_p.stdns(k,:) ,'s','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                k=k+1;
           end
        end
        for i=naua_flag
            for j=1:length(ETH_INC(i).DAT)
                if(i~=2)
                    SA1=SAEn1;
                else
                    SA1=SAEn2;
                end
                ind=find(ETH_INC(i).DAT(j).SSw>0 & ETH_INC(i).DAT(j).INPconc>0);
                T=nanmean(ETH_INC(i).DAT(j).Temp(ind));
                
                % save the data:
                ETH_INC_p.SSw(k,:)=SSw_bins;
                ETH_INC_p.ns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));
                ETH_INC_p.stdns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));

                for l=1:length(ETH_INC_p.SSw(k,:))-1
                    ind=find(ETH_INC_p.SSw(k,l)<=ETH_INC(i).DAT(j).SSw(:) & ETH_INC_p.SSw(k,l+1)>ETH_INC(i).DAT(j).SSw(:));
                    ETH_INC_p.ns(k,l)=nanmean(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                    ETH_INC_p.stdns(k,l)=nanstd(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                end
                errorbar(ETH_INC_p.SSw(k,:),ETH_INC_p.ns(k,:),ETH_INC_p.stdns(k,:) ,'s','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                k=k+1;
            end
        end

        % Leipzig Spin:
        if sp_flag
            subplot(423)
        end
        aida_flag=[1 2 3 4 10 11 12 13];
        naua_flag=[5 6 7 8 9 14 15 16 17];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,25) ...
            datenum(2015,3,25) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,25)...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ...
            datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(Leipzig_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=nanmean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end
                        ind=find(Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        
                        
                        % save the data:
                        Leipzig_SPIN_p.SSw(k,:)=SSw_bins;
                        Leipzig_SPIN_p.ns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        Leipzig_SPIN_p.stdns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(Leipzig_SPIN_p.SSw(k,:))-1
                            ind=find(Leipzig_SPIN_p.SSw(k,l)<=Leipzig_SPIN(i).DAT(j).SSw(:) & Leipzig_SPIN_p.SSw(k,l+1)>Leipzig_SPIN(i).DAT(j).SSw(:));
                            Leipzig_SPIN_p.ns(k,l)=nanmean(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            Leipzig_SPIN_p.stdns(k,l)=nanstd(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(Leipzig_SPIN_p.SSw(k,:),Leipzig_SPIN_p.ns(k,:),Leipzig_SPIN_p.stdns(k,:) ,'^','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;

                        
                        
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=nanmean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find( Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        
                        
                        % save the data:
                        Leipzig_SPIN_p.SSw(k,:)=SSw_bins;
                        Leipzig_SPIN_p.ns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        Leipzig_SPIN_p.stdns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(Leipzig_SPIN_p.SSw(k,:))-1
                            ind=find(Leipzig_SPIN_p.SSw(k,l)<=Leipzig_SPIN(i).DAT(j).SSw(:) & Leipzig_SPIN_p.SSw(k,l+1)>Leipzig_SPIN(i).DAT(j).SSw(:));
                            Leipzig_SPIN_p.ns(k,l)=nanmean(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            Leipzig_SPIN_p.stdns(k,l)=nanstd(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(Leipzig_SPIN_p.SSw(k,:),Leipzig_SPIN_p.ns(k,:),Leipzig_SPIN_p.stdns(k,:) ,'^','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;

                        k=k+1;
                    end
                end
            end
        end


        % MIT:
        if sp_flag
            subplot(424)
        end
        aida_flag=[1 2];
        naua_flag=[3 4];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25)  ];
        k=1;
        for i=1:length(MIT_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=nanmean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(MIT_SPIN(i).DAT(j).SSw>0& MIT_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(MIT_SPIN(i).DAT(j).Temp(ind));
                        
                        % save the data:
                        MIT_SPIN_p.SSw(k,:)=SSw_bins;
                        MIT_SPIN_p.ns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        MIT_SPIN_p.stdns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(MIT_SPIN_p.SSw(k,:))-1
                            ind=find(MIT_SPIN_p.SSw(k,l)<=MIT_SPIN(i).DAT(j).SSw(:) & MIT_SPIN_p.SSw(k,l+1)>MIT_SPIN(i).DAT(j).SSw(:));
                            MIT_SPIN_p.ns(k,l)=nanmean(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            MIT_SPIN_p.stdns(k,l)=nanstd(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(MIT_SPIN_p.SSw(k,:),MIT_SPIN_p.ns(k,:),MIT_SPIN_p.stdns(k,:) ,'x','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        
                        
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=nanmean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(MIT_SPIN(i).DAT(j).SSw>0 & MIT_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(MIT_SPIN(i).DAT(j).Temp(ind));
                        % save the data:
                        MIT_SPIN_p.SSw(k,:)=SSw_bins;
                        MIT_SPIN_p.ns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        MIT_SPIN_p.stdns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(MIT_SPIN_p.SSw(k,:))-1
                            ind=find(MIT_SPIN_p.SSw(k,l)<=MIT_SPIN(i).DAT(j).SSw(:) & MIT_SPIN_p.SSw(k,l+1)>MIT_SPIN(i).DAT(j).SSw(:));
                            MIT_SPIN_p.ns(k,l)=nanmean(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            MIT_SPIN_p.stdns(k,l)=nanstd(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(MIT_SPIN_p.SSw(k,:),MIT_SPIN_p.ns(k,:),MIT_SPIN_p.stdns(k,:) ,'x','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end

        % KIT INKA:
        if sp_flag
            subplot(425)
        end
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(KIT_INKA)
            if(length(find(i==aida_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=nanmean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=nanmean(KIT_INKA(i).DAT(j).Temp(ind));
                        % save the data:
                        KIT_INKA_p.SSw(k,:)=SSw_bins;
                        KIT_INKA_p.ns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        KIT_INKA_p.stdns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        
                        for l=1:length(KIT_INKA_p.SSw(k,:))-1
                            ind=find(KIT_INKA_p.SSw(k,l)<=KIT_INKA(i).DAT(j).SSw(:) & KIT_INKA_p.SSw(k,l+1)>KIT_INKA(i).DAT(j).SSw(:));
                            KIT_INKA_p.ns(k,l)=nanmean(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                            KIT_INKA_p.stdns(k,l)=nanstd(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(KIT_INKA_p.SSw(k,:),KIT_INKA_p.ns(k,:),KIT_INKA_p.stdns(k,:) ,'p','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;

                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=nanmean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=nanmean(KIT_INKA(i).DAT(j).Temp(ind));
                        % save the data:
                        KIT_INKA_p.SSw(k,:)=SSw_bins;
                        KIT_INKA_p.ns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        KIT_INKA_p.stdns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        
                        for l=1:length(KIT_INKA_p.SSw(k,:))-1
                            ind=find(KIT_INKA_p.SSw(k,l)<=KIT_INKA(i).DAT(j).SSw(:) & KIT_INKA_p.SSw(k,l+1)>KIT_INKA(i).DAT(j).SSw(:));
                            KIT_INKA_p.ns(k,l)=nanmean(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                            KIT_INKA_p.stdns(k,l)=nanstd(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(KIT_INKA_p.SSw(k,:),KIT_INKA_p.ns(k,:),KIT_INKA_p.stdns(k,:) ,'p','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;

                        k=k+1;
                    end
                end
            end
        end


        % TAMU:
        if sp_flag
            subplot(426)
        end
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(TAMU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=nanmean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=nanmean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        
                        % save the data:
                        TAMU_CFDC_p.SSw(k,:)=SSw_bins;
                        TAMU_CFDC_p.ns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        TAMU_CFDC_p.stdns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(TAMU_CFDC_p.SSw(k,:))-1
                            ind=find(TAMU_CFDC_p.SSw(k,l)<=TAMU_CFDC(i).DAT(j).SSw(:) & TAMU_CFDC_p.SSw(k,l+1)>TAMU_CFDC(i).DAT(j).SSw(:));
                            TAMU_CFDC_p.ns(k,l)=nanmean(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                            TAMU_CFDC_p.stdns(k,l)=nanstd(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                        end
                        errorbar(TAMU_CFDC_p.SSw(k,:),TAMU_CFDC_p.ns(k,:),TAMU_CFDC_p.stdns(k,:) ,'o','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;

                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=nanmean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=nanmean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        % save the data:
                        TAMU_CFDC_p.SSw(k,:)=SSw_bins;
                        TAMU_CFDC_p.ns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        TAMU_CFDC_p.stdns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(TAMU_CFDC_p.SSw(k,:))-1
                            ind=find(TAMU_CFDC_p.SSw(k,l)<=TAMU_CFDC(i).DAT(j).SSw(:) & TAMU_CFDC_p.SSw(k,l+1)>TAMU_CFDC(i).DAT(j).SSw(:));
                            TAMU_CFDC_p.ns(k,l)=nanmean(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                            TAMU_CFDC_p.stdns(k,l)=nanstd(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                        end
                        errorbar(TAMU_CFDC_p.SSw(k,:),TAMU_CFDC_p.ns(k,:),TAMU_CFDC_p.stdns(k,:) ,'o','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end

        % PNNL:
        if sp_flag
            subplot(427)
        end
        aida_flag=[1 3 4 6];
        naua_flag=[2 5];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(PNNL_CFDC)
            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==aida_flag)))
                    times1=nanmean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        T=nanmean(PNNL_CFDC(i).DAT.Temp(j));
                        % save the data:
                        PNNL_CFDC_p.SSw(k,:)=PNNL_CFDC(i).DAT.SSw;
                        PNNL_CFDC_p.ns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        PNNL_CFDC_p.stdns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(PNNL_CFDC_p.SSw(k,:))
                            PNNL_CFDC_p.ns(k,l)=PNNL_CFDC(i).DAT.INPconc(l)./SA1;
                            PNNL_CFDC_p.stdns(k,l)=PNNL_CFDC(i).DAT.ciINPconc(l)./SA1;
                        end
                        errorbar(PNNL_CFDC_p.SSw(k,:),PNNL_CFDC_p.ns(k,:),PNNL_CFDC_p.stdns(k,:) ,'+','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;

                        k=k+1;
                    end
                end
            end

            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==naua_flag)))
                    times1=nanmean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        T=nanmean(PNNL_CFDC(i).DAT.Temp(j));
                        % save the data:
                        PNNL_CFDC_p.SSw(k,:)=PNNL_CFDC(i).DAT.SSw;
                        PNNL_CFDC_p.ns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        PNNL_CFDC_p.stdns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(PNNL_CFDC_p.SSw(k,:))
                            PNNL_CFDC_p.ns(k,l)=PNNL_CFDC(i).DAT.INPconc(l)./SA1;
                            PNNL_CFDC_p.stdns(k,l)=PNNL_CFDC(i).DAT.ciINPconc(l)./SA1;
                        end
                        errorbar(PNNL_CFDC_p.SSw(k,:),PNNL_CFDC_p.ns(k,:),PNNL_CFDC_p.stdns(k,:) ,'+','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end
        
        
        
    case 'ad'
        if sp_flag
            subplot(421)
        end
        % CFDCs
        % CSU:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(CSU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=nanmean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end

                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=nanmean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        % save the data:
                        CSU_CFDC_p.SSw(k,:)=SSw_bins;
                        CSU_CFDC_p.ns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        CSU_CFDC_p.stdns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(CSU_CFDC_p.SSw(k,:))-1
                            ind=find(CSU_CFDC_p.SSw(k,l)<=CSU_CFDC(i).DAT(j).SSw(:) & CSU_CFDC_p.SSw(k,l+1)>CSU_CFDC(i).DAT(j).SSw(:));
                            CSU_CFDC_p.ns(k,l)=nanmean(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                            CSU_CFDC_p.stdns(k,l)=nanstd(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                        end
                        errorbar(CSU_CFDC_p.SSw(k,:),CSU_CFDC_p.ns(k,:),CSU_CFDC_p.stdns(k,:) ,'.','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=nanmean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=nanmean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        % save the data:
                        CSU_CFDC_p.SSw(k,:)=SSw_bins;
                        CSU_CFDC_p.ns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        CSU_CFDC_p.stdns(k,:)=zeros(1,length(CSU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(CSU_CFDC_p.SSw(k,:))-1
                            ind=find(CSU_CFDC_p.SSw(k,l)<=CSU_CFDC(i).DAT(j).SSw(:) & CSU_CFDC_p.SSw(k,l+1)>CSU_CFDC(i).DAT(j).SSw(:));
                            CSU_CFDC_p.ns(k,l)=nanmean(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                            CSU_CFDC_p.stdns(k,l)=nanstd(CSU_CFDC(i).DAT(j).INP(ind))./SA1;
                        end
                        errorbar(CSU_CFDC_p.SSw(k,:),CSU_CFDC_p.ns(k,:),CSU_CFDC_p.stdns(k,:) ,'.','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end
        h1=title('AD')



        % ETH:
        if sp_flag
            subplot(422)
        end
        aida_flag=[3 4];
        naua_flag=[5];
        k=1;
        for i=aida_flag
            for j=1:length(ETH_INC(i).DAT)
                if(i==1)
                    SA1=SAE1;
                else
                    SA1=SAE2;
                end

                ind=find(ETH_INC(i).DAT(j).SSw>0 & ETH_INC(i).DAT(j).INPconc>0);
                T=nanmean(ETH_INC(i).DAT(j).Temp(ind));
                % save the data:
                ETH_INC_p.SSw(k,:)=SSw_bins;
                ETH_INC_p.ns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));
                ETH_INC_p.stdns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));

                for l=1:length(ETH_INC_p.SSw(k,:))-1
                    ind=find(ETH_INC_p.SSw(k,l)<=ETH_INC(i).DAT(j).SSw(:) & ETH_INC_p.SSw(k,l+1)>ETH_INC(i).DAT(j).SSw(:));
                    ETH_INC_p.ns(k,l)=nanmean(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                    ETH_INC_p.stdns(k,l)=nanstd(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                end
                errorbar(ETH_INC_p.SSw(k,:),ETH_INC_p.ns(k,:),ETH_INC_p.stdns(k,:) ,'s','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                k=k+1;
            end
        end
        for i=naua_flag
            for j=1:length(ETH_INC(i).DAT)
                if(i~=5)
                    SA1=SAEn1;
                else
                    SA1=SAEn2;
                end
                ind=find(ETH_INC(i).DAT(j).SSw>0 & ETH_INC(i).DAT(j).INPconc>0);
                T=nanmean(ETH_INC(i).DAT(j).Temp(ind));
                % save the data:
                ETH_INC_p.SSw(k,:)=SSw_bins;
                ETH_INC_p.ns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));
                ETH_INC_p.stdns(k,:)=zeros(1,length(ETH_INC_p.SSw(k,:)));

                for l=1:length(ETH_INC_p.SSw(k,:))-1
                    ind=find(ETH_INC_p.SSw(k,l)<=ETH_INC(i).DAT(j).SSw(:) & ETH_INC_p.SSw(k,l+1)>ETH_INC(i).DAT(j).SSw(:));
                    ETH_INC_p.ns(k,l)=nanmean(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                    ETH_INC_p.stdns(k,l)=nanstd(ETH_INC(i).DAT(j).INPconc(ind))./SA1;
                end
                errorbar(ETH_INC_p.SSw(k,:),ETH_INC_p.ns(k,:),ETH_INC_p.stdns(k,:) ,'s','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                k=k+1;
            end
        end

        % Leipzig Spin:
        if sp_flag
            subplot(423)
        end
        aida_flag=[1 2 3 4 10 11 12 13];
        naua_flag=[5 6 7 8 9 14 15 16 17];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,25) ...
            datenum(2015,3,25) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,25)...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ...
            datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(Leipzig_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=nanmean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end
                        ind=find(Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        % save the data:
                        Leipzig_SPIN_p.SSw(k,:)=SSw_bins;
                        Leipzig_SPIN_p.ns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        Leipzig_SPIN_p.stdns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(Leipzig_SPIN_p.SSw(k,:))-1
                            ind=find(Leipzig_SPIN_p.SSw(k,l)<=Leipzig_SPIN(i).DAT(j).SSw(:) & Leipzig_SPIN_p.SSw(k,l+1)>Leipzig_SPIN(i).DAT(j).SSw(:));
                            Leipzig_SPIN_p.ns(k,l)=nanmean(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            Leipzig_SPIN_p.stdns(k,l)=nanstd(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(Leipzig_SPIN_p.SSw(k,:),Leipzig_SPIN_p.ns(k,:),Leipzig_SPIN_p.stdns(k,:) ,'^','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;

                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=nanmean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find( Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        % save the data:
                        Leipzig_SPIN_p.SSw(k,:)=SSw_bins;
                        Leipzig_SPIN_p.ns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        Leipzig_SPIN_p.stdns(k,:)=zeros(1,length(Leipzig_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(Leipzig_SPIN_p.SSw(k,:))-1
                            ind=find(Leipzig_SPIN_p.SSw(k,l)<=Leipzig_SPIN(i).DAT(j).SSw(:) & Leipzig_SPIN_p.SSw(k,l+1)>Leipzig_SPIN(i).DAT(j).SSw(:));
                            Leipzig_SPIN_p.ns(k,l)=nanmean(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            Leipzig_SPIN_p.stdns(k,l)=nanstd(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(Leipzig_SPIN_p.SSw(k,:),Leipzig_SPIN_p.ns(k,:),Leipzig_SPIN_p.stdns(k,:) ,'^','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;

                        k=k+1;
                    end
                end
            end
        end


        % MIT:
        if sp_flag
            subplot(424)
        end
        aida_flag=[1 2];
        naua_flag=[3 4];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25)  ];
        k=1;
        for i=1:length(MIT_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=nanmean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(MIT_SPIN(i).DAT(j).SSw>0& MIT_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(MIT_SPIN(i).DAT(j).Temp(ind));
                        % save the data:
                        MIT_SPIN_p.SSw(k,:)=SSw_bins;
                        MIT_SPIN_p.ns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        MIT_SPIN_p.stdns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(MIT_SPIN_p.SSw(k,:))-1
                            ind=find(MIT_SPIN_p.SSw(k,l)<=MIT_SPIN(i).DAT(j).SSw(:) & MIT_SPIN_p.SSw(k,l+1)>MIT_SPIN(i).DAT(j).SSw(:));
                            MIT_SPIN_p.ns(k,l)=nanmean(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            MIT_SPIN_p.stdns(k,l)=nanstd(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(MIT_SPIN_p.SSw(k,:),MIT_SPIN_p.ns(k,:),MIT_SPIN_p.stdns(k,:) ,'x','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=nanmean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(MIT_SPIN(i).DAT(j).SSw>0 & MIT_SPIN(i).DAT(j).INPconc>0);
                        T=nanmean(MIT_SPIN(i).DAT(j).Temp(ind));
                        % save the data:
                        MIT_SPIN_p.SSw(k,:)=SSw_bins;
                        MIT_SPIN_p.ns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        MIT_SPIN_p.stdns(k,:)=zeros(1,length(MIT_SPIN_p.SSw(k,:)));
                        
                        for l=1:length(MIT_SPIN_p.SSw(k,:))-1
                            ind=find(MIT_SPIN_p.SSw(k,l)<=MIT_SPIN(i).DAT(j).SSw(:) & MIT_SPIN_p.SSw(k,l+1)>MIT_SPIN(i).DAT(j).SSw(:));
                            MIT_SPIN_p.ns(k,l)=nanmean(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                            MIT_SPIN_p.stdns(k,l)=nanstd(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(MIT_SPIN_p.SSw(k,:),MIT_SPIN_p.ns(k,:),MIT_SPIN_p.stdns(k,:) ,'x','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        
                        k=k+1;
                    end
                end
            end
        end

        % KIT INKA:
        if sp_flag
            subplot(425)
        end
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(KIT_INKA)
            if(length(find(i==aida_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=nanmean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=nanmean(KIT_INKA(i).DAT(j).Temp(ind));
                        % save the data:
                        KIT_INKA_p.SSw(k,:)=SSw_bins;
                        KIT_INKA_p.ns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        KIT_INKA_p.stdns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        
                        for l=1:length(KIT_INKA_p.SSw(k,:))-1
                            ind=find(KIT_INKA_p.SSw(k,l)<=KIT_INKA(i).DAT(j).SSw(:) & KIT_INKA_p.SSw(k,l+1)>KIT_INKA(i).DAT(j).SSw(:));
                            KIT_INKA_p.ns(k,l)=nanmean(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                            KIT_INKA_p.stdns(k,l)=nanstd(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(KIT_INKA_p.SSw(k,:),KIT_INKA_p.ns(k,:),KIT_INKA_p.stdns(k,:) ,'p','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=nanmean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=nanmean(KIT_INKA(i).DAT(j).Temp(ind));
                        % save the data:
                        KIT_INKA_p.SSw(k,:)=SSw_bins;
                        KIT_INKA_p.ns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        KIT_INKA_p.stdns(k,:)=zeros(1,length(KIT_INKA_p.SSw(k,:)));
                        
                        for l=1:length(KIT_INKA_p.SSw(k,:))-1
                            ind=find(KIT_INKA_p.SSw(k,l)<=KIT_INKA(i).DAT(j).SSw(:) & KIT_INKA_p.SSw(k,l+1)>KIT_INKA(i).DAT(j).SSw(:));
                            KIT_INKA_p.ns(k,l)=nanmean(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                            KIT_INKA_p.stdns(k,l)=nanstd(KIT_INKA(i).DAT(j).INPconc(ind))./SA1;
                        end
                        errorbar(KIT_INKA_p.SSw(k,:),KIT_INKA_p.ns(k,:),KIT_INKA_p.stdns(k,:) ,'p','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end


        % TAMU:
        if sp_flag
            subplot(426)
        end
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(TAMU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=nanmean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=nanmean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        % save the data:
                        TAMU_CFDC_p.SSw(k,:)=SSw_bins;
                        TAMU_CFDC_p.ns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        TAMU_CFDC_p.stdns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(TAMU_CFDC_p.SSw(k,:))-1
                            ind=find(TAMU_CFDC_p.SSw(k,l)<=TAMU_CFDC(i).DAT(j).SSw(:) & TAMU_CFDC_p.SSw(k,l+1)>TAMU_CFDC(i).DAT(j).SSw(:));
                            TAMU_CFDC_p.ns(k,l)=nanmean(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                            TAMU_CFDC_p.stdns(k,l)=nanstd(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                        end
                        errorbar(TAMU_CFDC_p.SSw(k,:),TAMU_CFDC_p.ns(k,:),TAMU_CFDC_p.stdns(k,:) ,'o','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=nanmean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=nanmean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        try
                            % save the data:
                            TAMU_CFDC_p.SSw(k,:)=SSw_bins;
                            TAMU_CFDC_p.ns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));
                            TAMU_CFDC_p.stdns(k,:)=zeros(1,length(TAMU_CFDC_p.SSw(k,:)));

                            for l=1:length(TAMU_CFDC_p.SSw(k,:))-1
                                ind=find(TAMU_CFDC_p.SSw(k,l)<=TAMU_CFDC(i).DAT(j).SSw(:) & TAMU_CFDC_p.SSw(k,l+1)>TAMU_CFDC(i).DAT(j).SSw(:));
                                TAMU_CFDC_p.ns(k,l)=nanmean(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                                TAMU_CFDC_p.stdns(k,l)=nanstd(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1;
                            end
                            errorbar(TAMU_CFDC_p.SSw(k,:),TAMU_CFDC_p.ns(k,:),TAMU_CFDC_p.stdns(k,:) ,'o','color',...
                                map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                            k=k+1;
                        catch
                        end
                    end
                end
            end
        end

        % PNNL:
        if sp_flag
            subplot(427)
        end
        aida_flag=[1 3 4 6];
        naua_flag=[2 5];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(PNNL_CFDC)
            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==aida_flag)))
                    times1=nanmean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        T=nanmean(PNNL_CFDC(i).DAT.Temp(j));
                        % save the data:
                        PNNL_CFDC_p.SSw(k,:)=PNNL_CFDC(i).DAT.SSw;
                        PNNL_CFDC_p.ns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        PNNL_CFDC_p.stdns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(PNNL_CFDC_p.SSw(k,:))
                            PNNL_CFDC_p.ns(k,l)=PNNL_CFDC(i).DAT.INPconc(l)./SA1;
                            PNNL_CFDC_p.stdns(k,l)=PNNL_CFDC(i).DAT.ciINPconc(l)./SA1;
                        end
                        errorbar(PNNL_CFDC_p.SSw(k,:),PNNL_CFDC_p.ns(k,:),PNNL_CFDC_p.stdns(k,:) ,'+','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:),'linewidth',1);hold on;
                        k=k+1;                        
                    end
                end
            end

            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==naua_flag)))
                    times1=nanmean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        T=nanmean(PNNL_CFDC(i).DAT.Temp(j));
                        % save the data:
                        PNNL_CFDC_p.SSw(k,:)=PNNL_CFDC(i).DAT.SSw;
                        PNNL_CFDC_p.ns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        PNNL_CFDC_p.stdns(k,:)=zeros(1,length(PNNL_CFDC_p.SSw(k,:)));
                        
                        for l=1:length(PNNL_CFDC_p.SSw(k,:))
                            PNNL_CFDC_p.ns(k,l)=PNNL_CFDC(i).DAT.INPconc(l)./SA1;
                            PNNL_CFDC_p.stdns(k,l)=PNNL_CFDC(i).DAT.ciINPconc(l)./SA1;
                        end
                        errorbar(PNNL_CFDC_p.SSw(k,:),PNNL_CFDC_p.ns(k,:),PNNL_CFDC_p.stdns(k,:) ,'+','color',...
                            map1(interp1(Tcols,1:64,T,'nearest'),:));hold on;
                        k=k+1;
                    end
                end
            end
        end

        
    otherwise
        disp('problem');
        return;
        
end

% text1={'CSU CFDC','ETH INC','Leipzig SPIN','MIT SPIN','KIT INKA','TAMU CFDC','PNNL CFDC'};
for i=1:7
    if sp_flag
        subplot(4,2,i)
    end
    xlim([-30 20]);
    set(gca,'yscale','log')
    ylim([1e6 1e13]);
    xlabel('SS_w (%)');
    ylabel('n_{s,BET} (m^{-2})')
    text(0.1,0.8,['(',char(96+i),') ',text1{i}],'units','normalized');
    set(gca,'ytick',10.^[6:13]);
    grid;
end

h=colorbar('eastoutside')
set(h,'position',[0.9243    0.1383    0.0109    0.7892],'units','normalized')
set(h,'yticklabel',interp1(linspace(0,1,64),linspace(230,260,64),get(h,'ytick')))
ylabel(h,'T (K)')
colormap(map1)
set(h,'yaxislocation','right')
