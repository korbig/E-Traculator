%% Tractor Parameters
% Set all tractor parameter
%% Tractor dimensions
split_r_f=4060/6380;
VEH.m_kg=6380;
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; 
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000;
VEH.lead_fw=1.00;
VEH.WB_m= 2.42; % Wheelbase
VEH.x_COG_HA_m = (1-split_r_f)*VEH.WB_m; % Distance COG to RA
VEH.h_COG_m = 0.5;
v_max = 50;
v_max_gear1_kmIh=15;% shifting in 2. gear over 15 km/h
%% Central Motor
VEH.eff_transfercase = 0.98- 0.02; % NWH p. 6, additional losses for clutch
%% Evironment
rho_air=1.225; % air density
cw_A= 5.6*0.9; % 
g=9.81;
%% Soil
if ~exist('CI_f', 'var')
    CI_f = 450; % if not defined outside script, set to seeding value
end
%% Wheel Parameters
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
CI_r=CI_f*(1+1.8*exp(-0.11*Tire_f(6))); % Multi Pass Brixius
Tire_r=VF650I60R38(CI_r);
tire_diam_r=Tire_r(2);
tire_diam_f=Tire_f(2);
VEH.Inertia_f=0.5*(tire_diam_f/2)^2*(106+65); % Cylinder intertia formular, weight: https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl
VEH.Inertia_r=0.5*(tire_diam_r/2)^2*(201+65); % weight: https://www.heuver.de/webshop/product/b65060038midxeo00/vf-650-60r38-michelin-xeobib-155d-tl

%% ONLY for drivetrain design, no simulation impact
shift_mode = "Hys-Band";  % For Drivetrain Design, Simulink model uses different shift strategy
    
