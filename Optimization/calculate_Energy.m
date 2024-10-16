% Function that calculates the used energy of the configuration for the
% desired working cycle

function Energy_Consumed = calculate_Energy(Motor_Type, Motor_Power_Rear, Motor_Power_Front, Number_Gears, Gearstep)
    %% CYCLE
close all;
% Load Cycle
% Possible cycles: Plow, Cultivator, Transport, Mower, PowerHarrow, Seeder
%operation = 'Transport';
operation = "Plow";
%operation = cyc(i);
[cycle] = load_cycle(operation);


%% Simulation parameter

%% !!!
% Definition of the desired drivetrain configuration
topo = 2; % Drivetrain architecture: 2 motors (axle individual), 4 motors (wheel individual)
mot_type = Motor_Type;   % PSM, IM
mot_pwr_r = Motor_Power_Rear; % Rear motor power in kW
mot_pwr_f = Motor_Power_Front; % Front motor power in kW
n_i = Number_Gears; %number of gears
phi = Gearstep; % gear step

% Select shift mode
shift_mode = "Hys-Band";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 
%% !!!

%Vehicle parameter
tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
tire_diam_r = 1.5;  % in m.   
tire_diam_f = tau * tire_diam_r; % in m.    
v_max = 40;  % in km/h

% Calculate overall tractor power
mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;

% Calculate torque distribution between front and rear 
rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
if mot_pwr_f > 0  % for 4WD
    split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1);
    eff_diff_2WD = 1;
else   % for 2WD
    split_r_f = 1;
    eff_diff_2WD = 1.187;  % See appendix F for more information
end

% PTO topology
mot_pwr_PTO = 60;
i_PTO = 2;

% Maximum tire speed
n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]

% Calculate Wheel-hub speed and torque based on cycle
T_r_load = split_r_f * eff_diff_2WD * cycle.force/2 * tire_diam_r/2;
T_f_load = (1-split_r_f) * cycle.force/2 * tire_diam_f/2;
n_r_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_r/2);  % [rpm]
n_f_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_f/2);  % [rpm]

%% Run Simulation

% Load motor maps
[motor_r] = load_motor(mot_pwr_r, mot_type);

% Design Inverter
[inverter_r] = load_inverter(mot_pwr_r, mot_type);

%Call Drivetrain Design function
[FD_r, TM_r, shift_map_r, eff_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);

%Call drivetrain function with gear shift algorithm
[motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r);

% Calculate front motor if 4WD architecture
if mot_pwr_f > 0  % for 4WD
    [motor_f] = load_motor(mot_pwr_f, mot_type);
    [inverter_f] = load_inverter(mot_pwr_f, mot_type);
    [FD_f, TM_f, shift_map_f, eff_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, n_i, topo, phi, 'front', shift_mode);
    [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f);
    % Calculate maximum drivetrain efficiency (weighted efficiency for front and rear)
    eff_DT_max = (1-split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
else   % for 2WD
    FD_f.i_diff  = 0;
    FD_f.pwr = 0; 
    [FD_f] = Final_Drive(FD_f, topo, 'front');
    stop_f = 0;
    % Calculate maximum drivetrain efficiency (only rear for 2WD)
    eff_DT_max = max(max(max(TM_r.eff_DT)));
end

%Stop current iteration if load point cannot be reached in any of the gears
if stop_r == 1 || stop_f == 1
   %disp('Drivetrain configuration not possible')
   eff_DT_r(eff_DT_r>0)=0.01;
   eff_DT_f(eff_DT_f>0)=0.01;
end

% Calculate PTO if implement needs PTO
if length(fieldnames(cycle)) > 4
    [motor_PTO, TM_PTO, motor_load_PTO, eff_PTO] = PTO_Drivetrain(cycle.PTO_speed, cycle.PTO_torque, mot_pwr_PTO, i_PTO, mot_type); 
end


Energy_Consumed = motor_load_r.E+motor_load_f.E;

if stop_r == 1 || stop_f == 1
   Energy_Consumed=100000; %Assign Consumed Energy = 100000 if load point cannot be reached in any of the gears, Drivetrain configuration not possible
end





end


