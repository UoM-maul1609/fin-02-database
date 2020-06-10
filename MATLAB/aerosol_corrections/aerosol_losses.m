function frac=aerosol_losses(varargin)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% set switches here                                                       %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
GRAVITATIONAL_LOSSES_INLET=1; % 686  -done
INERTIAL_LOSSES_SHARP_EDGED=2; % 709
INCLINED_TUBE_LAMINAR_AND_TURBULENT_GRAVITY=3; % 754
TURBULENT_TUBE=4; % 778
DIFFUSION_LOSSES=5; % 796
TURBULENT_INERTIAL_DEPOSITION=6; % 819
TURBULENT_DIFFUSIONAL_LOSSES=7; % 840
BENT_SECTION_LOSSES=8; % 858
BENT_SECTION_TURBULENT=9; % 877
ABRUPT_CONTRACTION=10; % 901
THERMOPHORETIC_LOSSES=11; % 924
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% switches=[GRAVITATIONAL_LOSSES_INLET ...
%     INERTIAL_LOSSES_SHARP_EDGED ...
%     INCLINED_TUBE_LAMINAR_AND_TURBULENT_GRAVITY ...
%     TURBULENT_TUBE ...
%     DIFFUSION_LOSSES ...
%     TURBULENT_INERTIAL_DEPOSITION ...
%     TURBULENT_DIFFUSIONAL_LOSSES ...
%     BENT_SECTION_LOSSES ...
%     THERMOPHORETIC_LOSSES];


switches=[GRAVITATIONAL_LOSSES_INLET ...
    DIFFUSION_LOSSES ...
    TURBULENT_TUBE ...
    TURBULENT_TUBE ...
    TURBULENT_TUBE ...
    TURBULENT_TUBE ...
    BENT_SECTION_LOSSES ...
    TURBULENT_INERTIAL_DEPOSITION];

fraction_penetrating=zeros(size(switches));

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% constants                                                               %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
R_gas=8.314;
M_air=29.e-3;
R_air=R_gas./M_air;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% set environmental conditions and variables                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
T=243.15;  % K
P=101.3e3; % Pa
D_p=0.4e-6; % microns
rho_p=2600;% kg /m-3
D_inlet=1.27e-2; % inlet diameter, m
D_inlet=0.025;
L_inlet=0.05; % length of inlet, m
D_tube=0.004;
L_tube=5;

theta1=0; % degrees - 90 is normal to ground.
angle_of_bend=90;
flow_rate=1e-3./60; % m^3/s
vel = flow_rate./(pi./4.*D_tube.^2);
%vel=6.25;
vel_ratio = 1.0; % R=U0/U
if nargin==1
    D_p=varargin{1};
end

air_flow_direction_into_inlet='down'; % 'up'
flow='turbulent'; % 'turbulent'

particle_thermal_conductivity=0.27; % W/m*K
air_thermal_conductivity=0.026;
thermal_gradient=(30)./D_tube; %K/m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


for i=1:length(switches)
   rho_air=P./T./R_air; % density of air
   eta_air=0.00001708*((T/273.15)^1.5)*((393.396)/(T+120.246)); % viscosity
   NRe    = rho_air.*D_inlet.*vel./eta_air; % Reynolds number
   slip_correction=1+(2/(P./1e3*D_p.*1e6*0.752))*(6.32+2.01*exp(-0.1095*P./1e3*0.752*D_p.*1e6));
   settling_velocity = rho_p.*D_p.^2.*9.81.*slip_correction./(18.*eta_air);
   stokes_number=settling_velocity.*vel.*vel_ratio./D_inlet./9.81;

   if switches(i)==GRAVITATIONAL_LOSSES_INLET
       gravitational_dep_parameter=L_inlet.*settling_velocity./(vel.*D_inlet);
       k_theta=(sqrt(gravitational_dep_parameter.*stokes_number).*NRe.^-0.25).*sqrt(cos( theta1.*pi./180));
       fraction_penetrating(i)=exp(-4.7.*k_theta.^0.75);
   end
   
   if switches(i)==INERTIAL_LOSSES_SHARP_EDGED
       if vel_ratio<1.
           ivena_contracta=0.09*(stokes_number.*cos(theta1.*pi./180).*(vel-vel_ratio.*vel)./(vel_ratio.*vel)).*0.3;
       else
           ivena_contracta=0;
       end
       alpha1=12.*(1-(theta1./90)-exp(-theta1));
       
       if strcmp(air_flow_direction_into_inlet,'down')==1
           iwall_impaction=stokes_number.*sqrt(vel_ratio) ...
               .*sin((theta1-alpha1).*pi./180).*sin((-alpha1+theta1)./2.*pi./180);
       else
           iwall_impaction=stokes_number.*sqrt(vel_ratio) ...
               .*sin((theta1+alpha1).*pi./180).*sin((alpha1+theta1)./2.*pi./180);           
       end
       fraction_penetrating(i)=exp(-75.*(ivena_contracta+iwall_impaction).^2);
       
   end
   
   if switches(i)==INCLINED_TUBE_LAMINAR_AND_TURBULENT_GRAVITY

       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number
       stokes_number=settling_velocity.*vel.*vel_ratio./D_tube./9.81;

       must_be_less_than_one=settling_velocity.*sin(pi./180.*theta1)./vel;
       intermediate_k=cos(pi./180.*theta1) ...
           .*3.*settling_velocity.*L_tube./(4.*D_tube.*vel);
       if intermediate_k.^(2./3)>1
           intermediate1=0;
       else
           intermediate1=asin(intermediate_k.^(1./3));
       end
       
       intermediate2=(1-(2./pi).*(2.*intermediate_k.*sqrt(1-intermediate_k.^(2./3)) ...
           +intermediate1-(intermediate_k.^(1./3.).*sqrt(1-intermediate_k.^(2./3)))));
       
       if strcmp(flow,'laminar')==1
           if intermediate_k.^(2./3)>1
               fraction_penetrating(i)=0; 
           else
               if intermediate2<0
                   fraction_penetrating(i)=0;
               else
                   fraction_penetrating(i)=intermediate2;
               end
           end
       else
           fraction_penetrating(i)=...
               exp(-L_tube.*settling_velocity.* ...
               4.*cos(theta1.*pi./180)./(pi.*vel.*D_tube));           
       end
   end
   
   if switches(i)==TURBULENT_TUBE
       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number
       stokes_number=settling_velocity.*vel.*vel_ratio./D_tube./9.81;

       fraction_penetrating(i)= ...
           exp(-4.*settling_velocity.*L_tube.*cos(theta1.*pi./180)./(pi.*vel.*D_tube));
   end
   
   if switches(i)==DIFFUSION_LOSSES
       diffusion_coeff=1.38E-023.*T.*slip_correction./(3.*pi.*eta_air.*D_p);
       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number

       NSchmidt=eta_air./(rho_air.*diffusion_coeff);
       if strcmp(flow,'laminar')==1
           NSher=3.66+(0.0668.*D_tube.*NRe.*NSchmidt)./ ...
               (L_tube.*(1+0.04.*(D_tube.*NRe.*NSchmidt./L_tube).^(2./3.)));
       else
           NSher=0.01188.*NRe^(7./8.).*NSchmidt.^(1./3.);  
       end
       mu=pi.*diffusion_coeff.*L_tube./flow_rate;
       
       fraction_penetrating(i)=exp(-mu.*NSher); % there is another method for laminar - see spreadsheet
   end
   
   if switches(i)==TURBULENT_INERTIAL_DEPOSITION
       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number
       stokes_number=settling_velocity.*vel.*vel_ratio./D_tube./9.81;

       taup=0.0395*stokes_number.*NRe.^(3/4);
       if(taup>12.9)
           vp=0.1;
       else
           vp=0.0006.*taup.^2;
       end
       vt=vp.*vel./(5.03.*NRe.^(1./8.));
       
       fraction_penetrating(i)=exp(-4.*L_tube*vt./(D_tube.*vel));
   end
   
   if switches(i)==TURBULENT_DIFFUSIONAL_LOSSES
       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number
       diffusion_coeff=1.38E-023.*T.*slip_correction./(3.*pi.*eta_air.*D_p);
       deposition_velocity=0.04.*vel./NRe.^0.25.*(rho_air.*diffusion_coeff./eta_air).^(2/3);
       
       fraction_penetrating(i)=exp(-4.*L_tube*deposition_velocity./(D_tube.*vel));
   end
   
   if switches(i)==BENT_SECTION_LOSSES
       NRe    = rho_air.*D_tube.*vel./eta_air; % Reynolds number
       stokes_number=settling_velocity.*vel.*vel_ratio./D_tube./9.81;
       diffusion_coeff=1.38E-023.*T.*slip_correction./(3.*pi.*eta_air.*D_p);
       deposition_velocity=0.04.*vel./NRe.^0.25.*(rho_air.*diffusion_coeff./eta_air).^(2/3);
       if strcmp(flow,'laminar')==1
           fraction_penetrating(i)=1-stokes_number.*angle_of_bend.*pi./180;
       else
           fraction_penetrating(i)=exp(-2.823.*stokes_number.*angle_of_bend.*pi./180);           
       end
   end
   
   if switches(i)==THERMOPHORETIC_LOSSES
       % other stuff before if want
       mfp=0.000674*0.0001*(T/296.15)*(101.3/(P./1e3))*(1+(110.4/296.15))/(1+(110.4/T));
       thermophoretic_velocity=2*eta_air*slip_correction*thermal_gradient*1.17* ...
           (air_thermal_conductivity/particle_thermal_conductivity+2.18*(2*mfp/(D_p)))/ ...
           ((T*rho_air)*(1+3*1.14*(2*mfp/(D_p))) ...
           *(1+2*(air_thermal_conductivity/particle_thermal_conductivity)+2*2.18*(2*mfp/(D_p))));
       fraction_penetrating(i)=exp(-pi*D_tube*L_tube*thermophoretic_velocity/flow_rate);
   end
   
end
frac=fraction_penetrating;

