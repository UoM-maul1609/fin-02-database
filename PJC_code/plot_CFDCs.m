function [CSU_CFDC_p,ETH_INC_p,KIT_INKA_p,Leipzig_SPIN_p,...
    MIT_SPIN_p,PNNL_CFDC_p,TAMU_CFDC_p]=...
        plot_CFDCs(flag,CSU_CFDC,ETH_INC,KIT_INKA,Leipzig_SPIN,MIT_SPIN,...
        PNNL_CFDC,TAMU_CFDC,SAE1,SAE2,SAEn1,SAEn2)


    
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

switch flag
    case 'atd'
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
                    times1=mean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
%                         plot([T T], [min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
%                             max(CSU_CFDC(i).DAT(j).INP(ind))./SA1],'r')
                        % save the data:
                        CSU_CFDC_p.T(k)=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        CSU_CFDC_p.ns(k,:)=[min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
                            max(CSU_CFDC(i).DAT(j).INP(ind))./SA1];
                        k=k+1;
                    end
                end
            end
            
            if(length(find(i==naua_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=mean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
%                         plot([T T], [min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
%                             max(CSU_CFDC(i).DAT(j).INP(ind))./SA1],'r')
                        % save the data:
                        CSU_CFDC_p.T(k)=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        CSU_CFDC_p.ns(k,:)=[min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
                            max(CSU_CFDC(i).DAT(j).INP(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end



        % ETH:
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
                T=mean(ETH_INC(i).DAT(j).Temp(ind));
%                 plot([T T], [min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
%                     max(ETH_INC(i).DAT(j).INPconc(ind))./SA1],'b')
                 % save the data:
                ETH_INC_p.T(k)=mean(ETH_INC(i).DAT(j).Temp(ind));
                ETH_INC_p.ns(k,:)=[min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
                    max(ETH_INC(i).DAT(j).INPconc(ind))./SA1];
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
                T=mean(ETH_INC(i).DAT(j).Temp(ind));
%                 plot([T T], [min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
%                     max(ETH_INC(i).DAT(j).INPconc(ind))./SA1],'b')
                % save the data:
                ETH_INC_p.T(k)=mean(ETH_INC(i).DAT(j).Temp(ind));
                ETH_INC_p.ns(k,:)=[min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
                    max(ETH_INC(i).DAT(j).INPconc(ind))./SA1];
                k=k+1;
            end
        end

        % Leipzig Spin:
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
                    times1=mean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end
                        ind=find(Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1],'g')
                        % save the data:
                        Leipzig_SPIN_p.T(k)=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        Leipzig_SPIN_p.ns(k,:)=[min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=mean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find( Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1],'g')
                        % save the data:
                        Leipzig_SPIN_p.T(k)=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        Leipzig_SPIN_p.ns(k,:)=[min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end


        % MIT:
        aida_flag=[1 2];
        naua_flag=[3 4];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25)  ];
        k=1;
        for i=1:length(MIT_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=mean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(MIT_SPIN(i).DAT(j).SSw>0& MIT_SPIN(i).DAT(j).INPconc>0);
                        T=mean(MIT_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1],'m')
                        % save the data:
                        MIT_SPIN_p.T(k)=mean(MIT_SPIN(i).DAT(j).Temp(ind));
                        MIT_SPIN_p.ns(k,:)=[min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=mean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(MIT_SPIN(i).DAT(j).SSw>0 & MIT_SPIN(i).DAT(j).INPconc>0);
                        T=mean(MIT_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1],'m')
                        % save the data:
                        MIT_SPIN_p.T(k)=mean(MIT_SPIN(i).DAT(j).Temp(ind));
                        MIT_SPIN_p.ns(k,:)=[min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end

        % KIT INKA:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(KIT_INKA)
            if(length(find(i==aida_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=mean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=mean(KIT_INKA(i).DAT(j).Temp(ind));
%                         plot([T T], [min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1],'c')
                        % save the data:
                        KIT_INKA_p.T(k)=mean(KIT_INKA(i).DAT(j).Temp(ind));
                        KIT_INKA_p.ns(k,:)=[min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
                            max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=mean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=mean(KIT_INKA(i).DAT(j).Temp(ind));
%                         plot([T T], [min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1],'c')
                        % save the data:
                        KIT_INKA_p.T(k)=mean(KIT_INKA(i).DAT(j).Temp(ind));
                        KIT_INKA_p.ns(k,:)=[min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
                            max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end


        % TAMU:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(TAMU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=mean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
%                         plot([T T], [min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
%                             max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1],'k')
                        % save the data:
                        TAMU_CFDC_p.T(k)=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        TAMU_CFDC_p.ns(k,:)=[min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
                            max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=mean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
%                         plot([T T], [min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
%                             max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1],'k')
                        % save the data:
                        TAMU_CFDC_p.T(k)=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        TAMU_CFDC_p.ns(k,:)=[min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
                            max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end

        % PNNL:
        aida_flag=[1 3 4 6];
        naua_flag=[2 5];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(PNNL_CFDC)
            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==aida_flag)))
                    times1=mean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=atd_aida_times(:,1) & times1<=atd_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==17)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        T=mean(PNNL_CFDC(i).DAT.Temp(j));
%                         plot([T T], [(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
%                             (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1],'color',[0.5 0.5 0.5])
                        % save the data:
                        PNNL_CFDC_p.T(k)=mean(PNNL_CFDC(i).DAT.Temp(j));
                        PNNL_CFDC_p.ns(k,:)=[(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
                            (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1];
                        k=k+1;
                    end
                end
            end

            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==naua_flag)))
                    times1=mean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=atd_naua_times(:,1) & times1<=atd_naua_times(:,2));
                    if(length(ind_exp))
                        if(atd_naua_exps(ind_exp)==22)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        T=mean(PNNL_CFDC(i).DAT.Temp(j));
%                         plot([T T], [(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
%                             (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1],'color',[0.5 0.5 0.5])
                        % save the data:
                        PNNL_CFDC_p.T(k)=mean(PNNL_CFDC(i).DAT.Temp(j));
                        PNNL_CFDC_p.ns(k,:)=[(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
                            (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1];
                        k=k+1;
                    end
                end
            end
        end

        
        errorbar(CSU_CFDC_p.T,nanmean(CSU_CFDC_p.ns,2),nanmean(CSU_CFDC_p.ns,2)-CSU_CFDC_p.ns(:,1),'.');
        errorbar(ETH_INC_p.T,nanmean(ETH_INC_p.ns,2),nanmean(ETH_INC_p.ns,2)-ETH_INC_p.ns(:,1),'.');
        errorbar(Leipzig_SPIN_p.T,nanmean(Leipzig_SPIN_p.ns,2),nanmean(Leipzig_SPIN_p.ns,2)-Leipzig_SPIN_p.ns(:,1),'.');
        errorbar(MIT_SPIN_p.T,nanmean(MIT_SPIN_p.ns,2),nanmean(MIT_SPIN_p.ns,2)-MIT_SPIN_p.ns(:,1),'.');
        errorbar(KIT_INKA_p.T,nanmean(KIT_INKA_p.ns,2),nanmean(KIT_INKA_p.ns,2)-KIT_INKA_p.ns(:,1),'.');
        errorbar(TAMU_CFDC_p.T,nanmean(TAMU_CFDC_p.ns,2),nanmean(TAMU_CFDC_p.ns,2)-TAMU_CFDC_p.ns(:,1),'.');
        errorbar(PNNL_CFDC_p.T,nanmean(PNNL_CFDC_p.ns,2),nanmean(PNNL_CFDC_p.ns,2)-PNNL_CFDC_p.ns(:,1),'.');
        
        
        
    case 'ad'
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
                    times1=mean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end

                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
%                         plot([T T], [min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
%                             max(CSU_CFDC(i).DAT(j).INP(ind))./SA1],'r')
                        % save the data:
                        CSU_CFDC_p.T(k)=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        CSU_CFDC_p.ns(k,:)=[min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
                            max(CSU_CFDC(i).DAT(j).INP(ind))./SA1];
                        CSU_CFDC_p.aida_flag(k)=1;
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(CSU_CFDC(i).DAT)
                    times1=mean(CSU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(CSU_CFDC(i).DAT(j).Break_Flag==0 & CSU_CFDC(i).DAT(j).SSw>0 ...
                            & CSU_CFDC(i).DAT(j).INP>0);
                        T=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
%                         plot([T T], [min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
%                             max(CSU_CFDC(i).DAT(j).INP(ind))./SA1],'r')
                        % save the data:
                        CSU_CFDC_p.T(k)=mean(CSU_CFDC(i).DAT(j).Temp(ind))+273.15;
                        CSU_CFDC_p.ns(k,:)=[min(CSU_CFDC(i).DAT(j).INP(ind))./SA1 ...
                            max(CSU_CFDC(i).DAT(j).INP(ind))./SA1];
                        CSU_CFDC_p.aida_flag(k)=0;
                        k=k+1;
                    end
                end
            end
        end



        % ETH:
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
                T=mean(ETH_INC(i).DAT(j).Temp(ind));
%                 plot([T T], [min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
%                     max(ETH_INC(i).DAT(j).INPconc(ind))./SA1],'b')
                 % save the data:
                ETH_INC_p.T(k)=mean(ETH_INC(i).DAT(j).Temp(ind));
                ETH_INC_p.ns(k,:)=[min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
                    max(ETH_INC(i).DAT(j).INPconc(ind))./SA1];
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
                T=mean(ETH_INC(i).DAT(j).Temp(ind));
%                 plot([T T], [min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
%                     max(ETH_INC(i).DAT(j).INPconc(ind))./SA1],'b')
                 % save the data:
                ETH_INC_p.T(k)=mean(ETH_INC(i).DAT(j).Temp(ind));
                ETH_INC_p.ns(k,:)=[min(ETH_INC(i).DAT(j).INPconc(ind))./SA1 ...
                    max(ETH_INC(i).DAT(j).INPconc(ind))./SA1];
                k=k+1;
            end
        end

        % Leipzig Spin:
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
                    times1=mean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end
                        ind=find(Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1],'g')
                        % save the data:
                        Leipzig_SPIN_p.T(k)=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        Leipzig_SPIN_p.ns(k,:)=[min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(Leipzig_SPIN(i).DAT)
                    times1=mean(Leipzig_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find( Leipzig_SPIN(i).DAT(j).SSw>0 & Leipzig_SPIN(i).DAT(j).INPconc>0);
                        T=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1],'g')
                        % save the data:
                        Leipzig_SPIN_p.T(k)=mean(Leipzig_SPIN(i).DAT(j).Temp(ind));
                        Leipzig_SPIN_p.ns(k,:)=[min(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(Leipzig_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end


        % MIT:
        aida_flag=[1 2];
        naua_flag=[3 4];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25)  ];
        k=1;
        for i=1:length(MIT_SPIN)
            if(length(find(i==aida_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=mean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(MIT_SPIN(i).DAT(j).SSw>0& MIT_SPIN(i).DAT(j).INPconc>0);
                        T=mean(MIT_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1],'m')
                        % save the data:
                        MIT_SPIN_p.T(k)=mean(MIT_SPIN(i).DAT(j).Temp(ind));
                        MIT_SPIN_p.ns(k,:)=[min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(MIT_SPIN(i).DAT)
                    times1=mean(MIT_SPIN(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(MIT_SPIN(i).DAT(j).SSw>0 & MIT_SPIN(i).DAT(j).INPconc>0);
                        T=mean(MIT_SPIN(i).DAT(j).Temp(ind));
%                         plot([T T], [min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1],'m')
                        % save the data:
                        MIT_SPIN_p.T(k)=mean(MIT_SPIN(i).DAT(j).Temp(ind));
                        MIT_SPIN_p.ns(k,:)=[min(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1 ...
                            max(MIT_SPIN(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end

        % KIT INKA:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(KIT_INKA)
            if(length(find(i==aida_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=mean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=mean(KIT_INKA(i).DAT(j).Temp(ind));
%                         plot([T T], [min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1],'c')
                        % save the data:
                        KIT_INKA_p.T(k)=mean(KIT_INKA(i).DAT(j).Temp(ind));
                        KIT_INKA_p.ns(k,:)=[min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
                            max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(KIT_INKA(i).DAT)
                    times1=mean(KIT_INKA(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(KIT_INKA(i).DAT(j).SSw>0 ...
                            & KIT_INKA(i).DAT(j).INPconc>0);
                        T=mean(KIT_INKA(i).DAT(j).Temp(ind));
%                         plot([T T], [min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
%                             max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1],'c')
                        % save the data:
                        KIT_INKA_p.T(k)=mean(KIT_INKA(i).DAT(j).Temp(ind));
                        KIT_INKA_p.ns(k,:)=[min(KIT_INKA(i).DAT(j).INPconc(ind))./SA1 ...
                            max(KIT_INKA(i).DAT(j).INPconc(ind))./SA1];
                        k=k+1;
                    end
                end
            end
        end


        % TAMU:
        aida_flag=[1 2 4 5];
        naua_flag=[3 6];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(TAMU_CFDC)
            if(length(find(i==aida_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=mean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(atd_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
%                         plot([T T], [min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
%                             max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1],'k')
                        % save the data:
                        TAMU_CFDC_p.ns(k,:)=[min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
                            max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1];
                        TAMU_CFDC_p.T(k)=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        k=k+1;
                    end
                end
            end

            if(length(find(i==naua_flag)))
                for j=1:length(TAMU_CFDC(i).DAT)
                    times1=mean(TAMU_CFDC(i).DAT(j).Time(:))./86400+file_dates(i);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        ind=find(TAMU_CFDC(i).DAT(j).Break_Flag==0 & TAMU_CFDC(i).DAT(j).SSw>0 ...
                            & TAMU_CFDC(i).DAT(j).INPconc_2mu>0);
                        T=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
                        try
%                             plot([T T], [min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
%                                 max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1],'k')
                            % save the data:
                            TAMU_CFDC_p.ns(k,:)=[min(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1 ...
                                max(TAMU_CFDC(i).DAT(j).INPconc_2mu(ind))./SA1];
                            TAMU_CFDC_p.T(k)=mean(TAMU_CFDC(i).DAT(j).Temp(ind));
                            k=k+1;
                        catch
                        end
                    end
                end
            end
        end

        % PNNL:
        aida_flag=[1 3 4 6];
        naua_flag=[2 5];
        file_dates=[datenum(2015,3,24) datenum(2015,3,24) datenum(2015,3,24) ...
            datenum(2015,3,25) datenum(2015,3,25) datenum(2015,3,25) ];
        k=1;
        for i=1:length(PNNL_CFDC)
            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==aida_flag)))
                    times1=mean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=ad_aida_times(:,1) & times1<=ad_aida_times(:,2));
                    if(length(ind_exp))
                        if(ad_aida_exps(ind_exp)==18)
                            SA1=SAE1;
                        else
                            SA1=SAE2;
                        end

                        T=mean(PNNL_CFDC(i).DAT.Temp(j));
%                         plot([T T], [(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
%                             (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1],'color',[0.5 0.5 0.5])
                        % save the data:
                        PNNL_CFDC_p.T(k)=mean(PNNL_CFDC(i).DAT.Temp(j));
                        PNNL_CFDC_p.ns(k,:)=[(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
                            (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1];
                        k=k+1;                        
                    end
                end
            end

            for j=1:length(PNNL_CFDC(i).DAT.Time)
                if(length(find(j==naua_flag)))
                    times1=mean(PNNL_CFDC(i).DAT.Time(j))./86400+file_dates(j);
                    ind_exp=find(times1>=ad_naua_times(:,1) & times1<=ad_naua_times(:,2));
                    if(length(ind_exp))
                        if(ad_naua_exps(ind_exp)==24)
                            SA1=SAEn1;
                        else
                            SA1=SAEn2;
                        end
                        T=mean(PNNL_CFDC(i).DAT.Temp(j));
%                         plot([T T], [(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
%                             (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1],'color',[0.5 0.5 0.5])
                        % save the data:
                        PNNL_CFDC_p.T(k)=mean(PNNL_CFDC(i).DAT.Temp(j));
                        PNNL_CFDC_p.ns(k,:)=[(PNNL_CFDC(i).DAT.INPconc(j)-PNNL_CFDC(i).DAT.ciINPconc(j))./SA1 ...
                            (PNNL_CFDC(i).DAT.INPconc(j)+PNNL_CFDC(i).DAT.ciINPconc(j))./SA1];
                        k=k+1;
                    end
                end
            end
        end

        errorbar(CSU_CFDC_p.T,nanmean(CSU_CFDC_p.ns,2),nanmean(CSU_CFDC_p.ns,2)-CSU_CFDC_p.ns(:,1),'.');
        errorbar(ETH_INC_p.T,nanmean(ETH_INC_p.ns,2),nanmean(ETH_INC_p.ns,2)-ETH_INC_p.ns(:,1),'.');
        errorbar(Leipzig_SPIN_p.T,nanmean(Leipzig_SPIN_p.ns,2),nanmean(Leipzig_SPIN_p.ns,2)-Leipzig_SPIN_p.ns(:,1),'.');
        errorbar(MIT_SPIN_p.T,nanmean(MIT_SPIN_p.ns,2),nanmean(MIT_SPIN_p.ns,2)-MIT_SPIN_p.ns(:,1),'.');
        errorbar(KIT_INKA_p.T,nanmean(KIT_INKA_p.ns,2),nanmean(KIT_INKA_p.ns,2)-KIT_INKA_p.ns(:,1),'.');
        errorbar(TAMU_CFDC_p.T,nanmean(TAMU_CFDC_p.ns,2),nanmean(TAMU_CFDC_p.ns,2)-TAMU_CFDC_p.ns(:,1),'.');
        errorbar(PNNL_CFDC_p.T,nanmean(PNNL_CFDC_p.ns,2),nanmean(PNNL_CFDC_p.ns,2)-PNNL_CFDC_p.ns(:,1),'.');
        
    otherwise
        disp('problem');
        return;
        
end

