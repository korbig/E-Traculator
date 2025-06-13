%% E-Tractolator Single Calculation
% In this function, one drivetrain with one operation can be calculated. In
% the end, the data can be plotted.

% Get the full path of the current script
currentScriptPath = fileparts(mfilename('fullpath'));
% Add the folder and its subfolders to the MATLAB path
addpath(genpath(currentScriptPath));
%% Longitudinal Simulation
start_sim=0; % Simulate Simulink
PostP=0; % Post Process 
%% CYCLE
operation="ReferenceCycle_DiscHarrow_110_kW";
load(operation) 
%% Tractor configuration
tractor_config;
Opt_Config_CM_1G_2405; % Optimized Config
%% Drivetrain Design PreProcess
% PTO topology
mot_pwr_PTO = 80;
timestep = 0.1; % For PTO Design, NOT for Simulink model
% Select shift mode
shift_mode = "Hys-Band";  % For Drivetrain Design, Simulink model uses different shift strategy

%Vehicle parameter
tau = tire_diam_f/tire_diam_r;  % tire size ratio

% Calculate overall tractor power
if topo == 1 
    mot_pwr = mot_pwr_central;
else % for axle-individual and wheel-individual motors
    mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
end

% Maximum tire speed
n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]

%% Drivetrain Design

if topo == 1 % Central motor configuration
    [motor_central] = load_motor(mot_pwr_central, mot_type);
    [inverter_central] = load_inverter(mot_pwr_central, mot_type);
    [FD, TM, shift_map, eff_map] = Drivetrain_Design(motor_central, inverter_central, n_r_max, n_i, topo, phi, 'central', shift_mode);

else % Axle-near motor or wheel-near motor configuration

% Load motor maps
[motor_r] = load_motor(mot_pwr_r, mot_type);

% Design Inverter
[inverter_r] = load_inverter(mot_pwr_r, mot_type);

%Call Drivetrain Design function
[FD_r, TM_r, shift_map_r, eff_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);

% Calculate front motor if 4WD architecture
    [motor_f] = load_motor(mot_pwr_f, mot_type);
    [inverter_f] = load_inverter(mot_pwr_f, mot_type);
    % Front axle in axle individual and wheel individual architecture can only have one gear
    [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, 1, topo, phi, 'front', shift_mode);
end

% Calculate PTO if implement needs PTO
if length(fieldnames(cycle)) > 4
    [motor_PTO, TM_PTO, motor_load_PTO, eff_PTO] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, mot_type, timestep); 
end
%% Longitudinal Simulation 
Longitudinal_init; % init simulation

if start_sim==1
    out=sim(Longitudinal_sim); % Simulate System
end
%% Post Process
if PostP==1
    LDS_PostP
end












