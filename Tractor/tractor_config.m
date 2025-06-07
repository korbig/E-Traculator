%% Tractor Parameters
% Set all tractor parameter
%% Tractor dimensions
split_r_f=4060/6380;
VEH.m_kg=6380;%4280;%7500;%
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; % Fendt 211 (https://api.fendt.com/techdata/AU/en/1152980/Fendt-200-Vario) Leergewicht
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000;
VEH.multi_pass_factor = 2320/4060 * 1.312/1.742; % measured weight distribution of Fendt 314;: mf/mr *df/dr
VEH.lead_fw=1.00;%1.0369; % Matteti

VEH.WB_m= 2.42; % Wheelbase
VEH.x_COG_HA_m = (1-split_r_f)*VEH.WB_m; % Distance COG to RA
VEH.h_COG_m = 0.5;

v_max = 50;
v_max_gear1_kmIh=15;% shifting in 2. gear over 15 km/h
%% Central Motor
VEH.eff_transfercase = 0.98- 0.02; % NWH p. 6, additional losses for clutch
%% Evironment
rho_air=1.225; % air density
cw_A= 5.6*0.9; % Lagnelöv
g=9.81;
%% Soil
if ~exist('CI_f', 'var')
    CI_f = 450; % if not defined outside script, set to seeding value
    disp('Attention: Default CI=450')
end
%% Wheel Parameters
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
CI_r=CI_f*(1+1.8*exp(-0.11*Tire_f(6))); % Multi Pass Brixius
Tire_r=VF650I60R38(CI_r);
tire_diam_r=Tire_r(2);
tire_diam_f=Tire_f(2);
VEH.Inertia_f=0.5*(tire_diam_f/2)^2*(106+65); % Cylinder intertia formular weight: https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl
VEH.Inertia_r=0.5*(tire_diam_r/2)^2*(201+65); % weight: https://www.heuver.de/webshop/product/b65060038midxeo00/vf-650-60r38-michelin-xeobib-155d-tl

%% Fendt E100
VEH.e100.active=0;
VEH.e100.eta=0; % 0 if not active
if VEH.e100.active==1
    VEH.e100.eta=0.665; % assume constant 
end
    
