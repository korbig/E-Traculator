%% Tractor Parameters
% Set all tractor parameter
%% Tractor dimensions
split_r_f=4060/6380;
VEH.m_kg=6380;%4280;%7500;%
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; % Fendt 211 (https://api.fendt.com/techdata/AU/en/1152980/Fendt-200-Vario) Leergewicht
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000;
VEH.multi_pass_factor = 2320/4060 * 1.312/1.742; % measured weight distribution of Fendt 314;: mf/mr *df/dr
VEH.lead_fw=1.0369; % Matteti
v_max = 50;
%% Evironment
rho_air=1.225; % air density
cw_A= 2*0.9; % Lagnelöv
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
VEH.Inertia_f=0.5*(tire_diam_f/2)^2*(120+65); % Cylinder intertia formular
VEH.Inertia_r=0.5*(tire_diam_r/2)^2*(120+65);