% In this function, one drivetrain with one operation can be calculated. In
% the end, the data can be plotted. The rest is similar to the function
% Run_simulation.m

% Get the full path of the current script
currentScriptPath = fileparts(mfilename('fullpath'));
% Add the folder and its subfolders to the MATLAB path
addpath(genpath(currentScriptPath));

%% CYCLE
% close all;
% Load Cycle
% Possible cycles: Plow, Cultivator, Transport, Mower, PowerHarrow, Seeder
% operation = 'Transport';
% operation = ['Transport'];
% operation = cyc(i);
% [cycle] = load_cycle(operation);
% % directly load the other cycles, example: load("ReferenceCycle.mat")
% operation="ReferenceCycle_Fertilizing_110_kW";
load(operation) 

%% Tractor configuration
tractor_config;
%% Simulation parameter
% Definition of the desired drivetrain configuration
timestep = 0.1; % Time step of recorded data in seconds (0.1s for ftm data, 1s for Ettl data)
% topo = 2; % Drivetrain architecture: 1 motor (central motor), 2 motors (axle individual), or 4 motors (wheel individual)
% mot_type = "IM"; % PSM, IM
% mot_pwr_r = 132.5; % Rear motor power in kW
% mot_pwr_f = 40; % Front motor power in kW
% mot_pwr_central = 110; % Central motor power in kW
% n_i = 1; % Number of gears
% phi = 2.29; % Gear step
% Opt_Config_RC_2402; % Optimized Config

% Select shift mode
shift_mode = "Hys-Band";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 
%% !!!

%Vehicle parameter
tau = tire_diam_f/tire_diam_r;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
%tire_diam_r = 1.5;  % in m.   
%tire_diam_f = tau * tire_diam_r; % in m.    
v_max = 40;  % in km/h

% Calculate overall tractor power
if topo == 1 
    mot_pwr = mot_pwr_central;
else % for axle-individual and wheel-individual motors
    mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
end

% Calculate torque distribution between front and rear 
rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
if topo == 1 % For central motor topology
    split_r_f = 1; 
    eff_diff_2WD = 1; % Only 4WD for Central Motor Architecture, for 2WD select axle near topology, as there is no difference
end

if topo == 2 || topo == 4
    if mot_pwr_f > 0  % for 4WD
        split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1); % This is a constant value that assigns ca. 2/3 of load to rear axle and 1/3 of load to front axle
        eff_diff_2WD = 1;
    else   % for 2WD
        split_r_f = 1;
        eff_diff_2WD = 1.187;  % See appendix F for more information
    end
end

% PTO topology
mot_pwr_PTO = 60;
i_PTO = 2;

% Initialize stop variables
stop = 0;
stop_r = 0;
stop_f = 0;

% Maximum tire speed
n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]

% Calculate Wheel-hub speed and torque based on cycle
T_r_load = split_r_f * eff_diff_2WD * cycle.force/2 * tire_diam_r/2;
T_f_load = (1-split_r_f) * cycle.force/2 * tire_diam_f/2;
n_r_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
n_f_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]

%% Run Simulation

if topo == 1 % Central motor configuration
    [motor_central] = load_motor(mot_pwr_central, mot_type);
    [inverter_central] = load_inverter(mot_pwr_central, mot_type);
    [FD, TM, shift_map, eff_map] = Drivetrain_Design(motor_central, inverter_central, n_r_max, n_i, topo, phi, 'central', shift_mode);
    
    % Calculate drivetrain efficiency with central motor
    [motor_load, eff_DT, gear_select, stop, num_shifts, eff_DT_weighted] = Drivetrain_with_shift(T_r_load, n_r_load, FD.i, TM, topo, shift_map, timestep);
    eff_DT_max = max(max(max(TM.eff_DT))); % Max efficiency for central motor

else % Axle-near motor or wheel-near motor configuration

% Load motor maps
[motor_r] = load_motor(mot_pwr_r, mot_type);

% Design Inverter
[inverter_r] = load_inverter(mot_pwr_r, mot_type);

%Call Drivetrain Design function
[FD_r, TM_r, shift_map_r, eff_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);

%Call drivetrain function with gear shift algorithm
[motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r, eff_DT_weighted_r] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r, timestep);

% Calculate front motor if 4WD architecture
if mot_pwr_f > 0  % for 4WD
    [motor_f] = load_motor(mot_pwr_f, mot_type);
    [inverter_f] = load_inverter(mot_pwr_f, mot_type);
    % Front axle in axle individual and wheel individual architecture can only have one gear
    [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, 1, topo, phi, 'front', shift_mode);
    % Calculate load points
    [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f, eff_DT_weighted_f] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f, timestep);
    % Calculate maximum drivetrain efficiency (weighted efficiency for front and rear)
    eff_DT_max = (1-split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
    % Calculate drivetrain efficiency weighted with delivered Power (weighted efficiency for front and rear, 4WD)
    eff_DT_weighted = (1-split_r_f) * eff_DT_weighted_f + split_r_f * eff_DT_weighted_r;
else   % for 2WD
    FD_f.i_diff  = 0;
    FD_f.pwr = 0; 
    [FD_f] = Final_Drive(FD_f, topo, 'front');
    stop_f = 0;
    % Calculate maximum drivetrain efficiency (only rear for 2WD)
    eff_DT_max = max(max(max(TM_r.eff_DT)));
    % Calculate drivetrain efficiency weighted with delivered Power (only rear for 2WD)
    eff_DT_weighted = eff_DT_weighted_r/eff_diff_2WD;

end
end

%Stop current iteration if load point cannot be reached in any of the gears
if stop == 1 || stop_r == 1 || stop_f == 1
   disp('Drivetrain configuration not possible')
end

% Calculate PTO if implement needs PTO
if length(fieldnames(cycle)) > 4
    [motor_PTO, TM_PTO, motor_load_PTO, eff_PTO] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, i_PTO, mot_type); 
end



%% VISUALIZE 
%%%
%  [energy_out_of_battery, energy_losses_motor_r, energy_losses_motor_f, energy_losses_inverter_r, energy_losses_inverter_f, energy_losses_TM_r, energy_losses_TM_f, energy_losses_differential, energy_losses_FD]=CalculateLossDistribution(topo, motor_load_r, motor_r, motor_load_f, motor_f, inverter_r, inverter_f, TM_r, gear_select_r, TM_f, gear_select_f, eff_DT_weighted);
% vis_load_cycle(cycle, operation)  
% vis_load_cycle_power_comparison(cycle, operation, T_r_load, T_f_load, n_r_load, n_f_load)
% vis_mot_eff(motor_r, 'rear')  
% vis_inv_eff(motor_r, inverter_r, 'rear') 
% vis_drivetrain_eff(motor_r, TM_r, 'rear')
% vis_transm_eff(TM_r, motor_r, 2)
% vis_gears_load_at_tire(motor_r, TM_r, FD_r.i, tire_diam_r, cycle.speed, T_r_load, topo, shift_map_r, 'rear')
% vis_motor_load(TM_r, motor_r, motor_load_r, 1, 'rear')  % Currently only available for "gear 1", because gear shift algorithm is implemented
% vis_DT_load(TM_r, motor_r, n_r_load, T_r_load, eff_map_r, 'rear', operation)
% vis_gear_selection(TM_r, tire_diam_r, shift_map_r, gear_select_r, 'rear')
% vis_PTO_load_at_shaft(TM_PTO, motor_PTO, cycle.PTO_speed, cycle.PTO_torque)











% %% BACKUP, without central Motor
% addpath(genpath('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\')) %add Subfolders to Matlab path
% %% CYCLE
% %close all;
% % Load Cycle
% % Possible cycles: Plow, Cultivator, Transport, Mower, PowerHarrow, Seeder
% %operation = 'Transport';
% %operation = ['Transport'];
% %operation = cyc(i);
% %[cycle] = load_cycle(operation);
% load("ReferenceCycle_Mowing.mat") 
% 
% %% Simulation parameter
% 
% %% !!!
% % Definition of the desired drivetrain configuration
% topo = 2; % Drivetrain architecture: 2 motors (axle individual), 4 motors (wheel individual)
% mot_type = "PSM";   % PSM, IM
% mot_pwr_r = 100; % Rear motor power in kW
% mot_pwr_f = 80; % Front motor power in kW
% n_i = 1; %number of gears
% phi = 2.1; % gear step
% 
% % Select shift mode
% shift_mode = "Hys-Band";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 
% %% !!!
% 
% %Vehicle parameter
% tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
% tire_diam_r = 1.5;  % in m.   
% tire_diam_f = tau * tire_diam_r; % in m.    
% v_max = 40;  % in km/h
% 
% % Calculate overall tractor power
% mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
% 
% % Calculate torque distribution between front and rear 
% rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
% if mot_pwr_f > 0  % for 4WD
%     split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1);
%     eff_diff_2WD = 1;
% else   % for 2WD
%     split_r_f = 1;
%     eff_diff_2WD = 1.187;  % See appendix F for more information
% end
% 
% % PTO topology
% mot_pwr_PTO = 60;
% i_PTO = 2;
% 
% % Maximum tire speed
% n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
% n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]
% 
% % Calculate Wheel-hub speed and torque based on cycle
% T_r_load = split_r_f * eff_diff_2WD * cycle.force/2 * tire_diam_r/2;
% T_f_load = (1-split_r_f) * cycle.force/2 * tire_diam_f/2;
% n_r_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
% n_f_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]
% 
% %% Run Simulation
% 
% % Load motor maps
% [motor_r] = load_motor(mot_pwr_r, mot_type);
% 
% % Design Inverter
% [inverter_r] = load_inverter(mot_pwr_r, mot_type);
% 
% %Call Drivetrain Design function
% [FD_r, TM_r, shift_map_r, eff_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);
% 
% %Call drivetrain function with gear shift algorithm
% [motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r, eff_DT_weighted_r] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r);
% 
% % Calculate front motor if 4WD architecture
% if mot_pwr_f > 0  % for 4WD
%     [motor_f] = load_motor(mot_pwr_f, mot_type);
%     [inverter_f] = load_inverter(mot_pwr_f, mot_type);
%     [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, n_i, topo, phi, 'front', shift_mode);
%     [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f, eff_DT_weighted_f] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f);
%     % Calculate maximum drivetrain efficiency (weighted efficiency for front and rear)
%     eff_DT_max = (1-split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
%     % Calculate drivetrain efficiency weighted with delivered Power (weighted efficiency for front and rear, 4WD)
%     eff_DT_weighted = (1-split_r_f) * eff_DT_weighted_f + split_r_f * eff_DT_weighted_r;
% else   % for 2WD
%     FD_f.i_diff  = 0;
%     FD_f.pwr = 0; 
%     [FD_f] = Final_Drive(FD_f, topo, 'front');
%     stop_f = 0;
%     % Calculate maximum drivetrain efficiency (only rear for 2WD)
%     eff_DT_max = max(max(max(TM_r.eff_DT)));
%     % Calculate drivetrain efficiency weighted with delivered Power (only rear for 2WD)
%     eff_DT_weighted = eff_DT_weighted_r/eff_diff_2WD;
% 
% end
% 
% %Stop current iteration if load point cannot be reached in any of the gears
% if stop_r == 1 || stop_f == 1
%    disp('Drivetrain configuration not possible')
% end
% 
% % Calculate PTO if implement needs PTO
% if length(fieldnames(cycle)) > 4
%     [motor_PTO, TM_PTO, motor_load_PTO, eff_PTO] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, i_PTO, mot_type); 
% end