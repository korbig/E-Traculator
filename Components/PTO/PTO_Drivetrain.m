function [TM_PTO, motor_PTO, inverter_PTO, mot_load, eff_DT, stop] = PTO_Drivetrain(n_load, T_load, PTO_pwr, i_PTO, mot_type) 

%% 1. Definition of design properties (selection of motor size and gear ratio)
%Constraint: At maximum motor speed at least 1100 rpm (e.g. Renius p. 117)
% --> i_max = max(n_mot)/1100; 
TM_PTO.i = i_PTO;   % Transmission gear ratio

%% 2. PTO drivetrain design (Load motor and design transmission)
[motor_PTO] = load_motor(PTO_pwr, mot_type);
[inverter_PTO] = load_inverter(PTO_pwr, mot_type);

% Second transmission stage if gear ratio is too high
if TM_PTO.i > 6  % Roloff Maschinenelemente p. 722, NWH p. 261: i <= 6 
    ratio_stage1 = 0.8*TM_PTO.i^(2/3);  %nach NWH S.261
    TM_PTO.i2 = TM_PTO.i/ratio_stage1; 
else
    TM_PTO.i2 = 1;
end

%% Efficiency calculation according to Seeger
% Initialization
eff_n_min = 0.95; %speed dependend min efficiency
eff_n_max = 1; %speed dependend max efficiency
eff_T_min = 0; %torque dependend min efficiency
eff_T_max = 1; %torque dependend max efficiency
T_border = 0.1; %percent of torque where efficiency reaches its max

% Maximum gear efficiency
vzks; %Initialize the vzks struct (parameters from Seeger/Krapf necessary for transmission design)

% Caclulate efficiency, mass and dimension of transmission
[TM_PTO.dim_m, ~, ~ ,~, ~, ~, eff_gears, ~, ~, TM_PTO.dim_V, TM_PTO.dim_d1, TM_PTO.dim_d2, TM_PTO.dim_L, TM_PTO.dim_x] = Transmission_Mass_Inertia_Efficiency ...
    (TM_PTO.i, length(TM_PTO.i), max(motor_PTO.T_max), 4000, TM_PTO.i2, 1, vzkonst);
% Transmission Volume in l, mass in kg

% Define grid size
n_grid = 100; 
T_grid = 60; 

%efficiency depending on speed
eff_n = eff_n_min:(eff_n_max-eff_n_min)/(n_grid-1):eff_n_max;
eff_n = fliplr(eff_n);

%efficiency depending on torque

load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Drivetrain\Transmission_Design_Seeger,_Eroglu_&_Krapf\90_Bibliothek_Koch\LIB\Gearbox\Multi_Stage_Multi_Gear_Transmission\DATA\MSMGT_Eff_Load.mat');
eff_T = interp1(1:length(Eff_Load),Eff_Load,1:length(Eff_Load)/T_grid:length(Eff_Load));

%overall transmission efficiency
TM_PTO.eff = eff_n .* eff_T' * eff_gears;
    
n_max_mot = max(motor_PTO.n); %maximum motor speed in rad/s
motor_PTO.T_max = max(motor_PTO.T_max); %maximum motor torque in Nm

TM_PTO.n = 0:n_max_mot/(n_grid-1):n_max_mot;
TM_PTO.T = 0:motor_PTO.T_max/(T_grid-1):motor_PTO.T_max;

%% Continue with drivetrain design
% Calculate overall Drivetrain efficiency and transfer to drivetrain output
% (this is the PTO shaft)
motor_PTO.eff(motor_PTO.eff == 0) = 0.01;   %Exchange all zeros in motor efficiency map by 0.01
TM_PTO.T_matrix_out = zeros(60,100);
TM_PTO.eff_DT = zeros(60,100); 
TM_PTO.n_shaft = TM_PTO.n/TM_PTO.i;   %Transfer speed to PTO shaft (TM output)
TM_PTO.eff_DT = inverter_PTO.eff .* motor_PTO.eff .* TM_PTO.eff;  % Calculate overall drivetrain efficiency at TM input 
for i = 1:100   % for all speeds
    for j = 1:60   % for all torques
        TM_PTO.T_matrix_out(j,i) = TM_PTO.T(j) * TM_PTO.i * TM_PTO.eff(j,i);  %Tranfer in transmission to TM output (only happens with TM efficiency)
    end
end
TM_PTO.T_shaft = linspace(0, max(max(TM_PTO.T_matrix_out)), 60);  % Calculate new y-axis (torque) with maximum value of transmission output

% Transmission Cost in €
%TM_PTO.i2 = 1;
[TM_PTO.C] = Mass_Cost_Transmission(TM_PTO, motor_PTO.n_nom, motor_PTO.T_max, 0, 1);  

%% 3. PTO Efficiency calculation

%Efficiency through drivetrain during cycle
b=length(T_load);
mot_load.T = zeros(b,1);
mot_load.n = zeros(b,1);
eff_DT = zeros(b,1);
stop = 0;

for j=1:b   % for all time stamps of cycle (none of the cycles has a zero power time stamp)
    %Ratio & Efficiency Drivetrain
    eff = interp2(TM_PTO.n_shaft, TM_PTO.T_shaft, TM_PTO.eff_DT, n_load(j), T_load(j));
    if eff == 0
        eff = 0.01; %Efficiency 0 is not valid for mathematical reasons
    elseif isnan(eff)
        stop = 1;
        break
    end
    mot_load.T(j) = T_load(j) / (TM_PTO.i * eff);  % Calculate load torque at motor side (go through transmission with load), /Lukas: contains the efficiency of Inverter and Motor, therefore can be used for calculation of Energy of whole Powertrain
    mot_load.n(j) = n_load(j) * TM_PTO.i;  % Calculate load speed at motor side (go through transmission with load)
    eff_DT(j) = eff;  % safe efficiency in current timestamp
end

%Calculate motor power at every time step
mot_load.P = mot_load.T.* mot_load.n*2*pi/(60*1000);

%Calculate energy consumption of motor(s) at one axle
mot_load.E = sum(mot_load.P)/3600;

end