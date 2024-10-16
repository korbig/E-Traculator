% This is the main function of the drivetrain simulation pipeline. Here,
% the solution space is defined, the according drivetrains are designed and
% every drivetrain is simulated for the desired cycles. In the end, the
% data is saved in databases. Many of the tasks within this function are 
% carried out by sub-functions. For the full solution space, this function
% has a runtime of 3 to 4 hours. 
% 3h 40 min
% 3h 58 min
% 4h 4 min

% Simon Mailhammer
% 25.01.2024
% Updated by Lukas Mayr
% 05.07.2024

%% Initialization
addpath(genpath('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\')) %add Subfolders to Matlab path
clear all
DT_num = 1;  % Start the counter to monitor how many individual drivetrains have been simulated

%% Define empty database matrices for saving the data
DB_mot_type = [];
DB_mot_pwr_r = [];
DB_mot_pwr_f = [];
DB_mot_prop_r = [];
DB_mot_prop_f = [];
DB_inv_prop_r = [];
DB_inv_prop_f = [];
DB_split_r_f = [];
DB_E_r = [];
DB_E_f = [];
DB_eff_r = [];
DB_eff_f = [];
DB_num_shifts_r = [];
DB_num_shifts_f = [];
DB_numb_gears = [];
DB_topo = [];
DB_TM_prop_r = [];
DB_TM_prop_f = [];
DB_FD_prop_r = [];
DB_FD_prop_f = [];
DB_gear_ratio_r = [];
DB_gear_ratio_f = [];
DB_phi = [];
DB_operation = [];
DB_shift_mode = [];
DB_DT_num = [];
DB_eff_DT_max = [];


%% Agricultural load cycles
% Define all cycles that should be simulated

% Possible cycles: Plow, Cultivator, Transport, Mower, PowerHarrow, Seeder
operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
%operation = ["Transport"]; %, "PowerHarrow"];

%% !!!
% Select a shift mode here
shift_mode = "Hys-Band";  % Possible shift mode: "Hys-Band"; "Hys-Area"; "Minimum_shift"; 
%% !!! 

%% Definition of the Solution space
motor_types = ["PSM", "IM"];
gear_step = 1.3 : 0.4 : 2.5;  

for mot_type = motor_types(1:2)  % variate motor type according to definition above
for topo = 2:2:4  % variate architecture: 2 motors (axle individual), 4 motors (wheel individual) 2:2:4
for mot_pwr_r = 10:2.5:150  % variate rear motor power
for mot_pwr_f = 0:2.5:75  % variate front motor power
mot_pwr = (mot_pwr_r + mot_pwr_f) * topo/2;
if (mot_pwr >= 40 && mot_pwr <= 150 && mot_pwr_f <= mot_pwr_r)  % limit to 40 <= P <= 150 kW, motor in front not bigger than in rear
if (mot_pwr < 70) || (mot_pwr >= 70 && mod(mot_pwr,10) == 0)  % if motor power > 70 kW only simulate less variants (only in steps of 10 kW)
if topo == 4 || topo == 2 && (mod(mot_pwr_r,5) == 0 && mod(mot_pwr_f,5) == 0) % For axle near topology, limit motor power to steps of 5 kW
for n_i = 1:3   % variate number of gears, currently not more than 3 possible
for phi = gear_step(1:length(gear_step))  % variate gear step according to definition above
if (n_i > 1) ||  (n_i == 1 && phi == gear_step(1))  % Gear step is not relevant for single-speed transmissions 

    
%% Define & calculate vehicle parameter
%Vehicle parameter
tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
tire_diam_r = 1.5;  % in m.   
tire_diam_f = tau * tire_diam_r; % in m.    
v_max = 40;  % in km/h

% Calculate torque distribution between front and rear 
rear_axle_load = 0.6;  % Value based on Fendt 718 Vario from Ettl (Axle load derived from DLG Test Fendt 724 Vario)
if mot_pwr_f > 0  % for 4WD
    split_r_f = ((1- rear_axle_load) / (rear_axle_load) * tau + 1)^(-1);
    eff_diff_2WD = 1;
else   % for 2WD
    split_r_f = 1;
    eff_diff_2WD = 1.187;  % the cycles are adjusted for 2WD
end

% Maximum tire speed
n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);
n_f_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_f/2);


%% Drivetrain Design 
% Load motor map rear
[motor_r] = load_motor(mot_pwr_r, mot_type);

% Design Inverter rear
[inverter_r] = load_inverter(mot_pwr_r, mot_type);

%Call Drivetrain Design function rear
[FD_r, TM_r, shift_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);

% Design front drivetrain if 4WD architecture
if mot_pwr_f > 0  % for 4WD
    [motor_f] = load_motor(mot_pwr_f, mot_type);
    [inverter_f] = load_inverter(mot_pwr_f, mot_type);
    [FD_f, TM_f, shift_map_f] = Drivetrain_Design(motor_f, inverter_f, n_f_max, n_i, topo, phi, 'front', shift_mode);
    % Calculate maximum drivetrain efficiency (weighted efficiency for front and rear)
    eff_DT_max = (1-split_r_f) * max(max(max(TM_f.eff_DT))) + split_r_f * max(max(max(TM_r.eff_DT)));
else    % for 2WD
    FD_f.i_diff  = 0;
    FD_f.pwr = 0;  % WH weight is necessary for calculation
    [FD_f] = Final_Drive(FD_f, topo, 'front');
    % Calculate maximum drivetrain efficiency (only rear for 2WD)
    eff_DT_max = max(max(max(TM_r.eff_DT)));
end


% Give every drivetrain configuration a number in order to make data analysis easy
if isempty(DB_DT_num) == 0
    if DB_DT_num(end) == DT_num
        DT_num = DT_num + 1;
    end
end

%% Drivetrain simulation with different operations
% Calculate the designed drivetrain for all agricultural load cycles defined above

for cyc = 1:length(operation) 
    % Load cycle
    [cycle] = load_cycle(operation(cyc)); 
    
    % Calculate Wheel-hub speed and torque based on cycle
    T_r_load = split_r_f * eff_diff_2WD * cycle.force/2 * tire_diam_r/2;
    T_f_load = (1-split_r_f) * cycle.force/2 * tire_diam_f/2;
    n_r_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_r/2);
    n_f_load = cycle.speed * 60 /(3.6 * 2 * pi * tire_diam_f/2);
    
    %Call drivetrain function with gear shift algorithm rear
    [motor_load_r, eff_DT_r, gear_select_r, stop_r, num_shifts_r, eff_DT_r_weighted] = Drivetrain_with_shift(T_r_load, n_r_load, FD_r.i, TM_r, topo, shift_map_r);
    

    
    % Call drivetrain function with gear shift front (if 4WD)
    if mot_pwr_f > 0
        [motor_load_f, eff_DT_f, gear_select_f, stop_f, num_shifts_f, eff_DT_f_weighted] = Drivetrain_with_shift(T_f_load, n_f_load, FD_f.i, TM_f, topo, shift_map_f);
    else
        stop_f = 0;
    end
    
    %Stop current iteration if load point cannot be reached in any of the gears
    if stop_r == 1 || stop_f == 1
        continue
    end 

    
%% Save Data
if any(isnan(motor_load_r.E(1))) == false && any(isnan(motor_load_f.E(1))) == false
    DB_mot_type = [DB_mot_type, mot_type];
    DB_mot_pwr_r = [DB_mot_pwr_r, mot_pwr_r];
    DB_mot_pwr_f = [DB_mot_pwr_f, mot_pwr_f];
    DB_mot_prop_r = [DB_mot_prop_r, [motor_r.pwr, motor_r.dim_m, motor_r.dim_V, motor_r.dim_L, motor_r.dim_d, motor_r.C]'];
    DB_inv_prop_r = [DB_inv_prop_r, [inverter_r.m, inverter_r.C]'];
    DB_split_r_f = [DB_split_r_f, split_r_f];
    % DB_eff_r = [DB_eff_r, mean(eff_DT_r(eff_DT_r > 0))]; %this value does not
    % contain information about the delivered power
    DB_eff_r = [DB_eff_r, eff_DT_r_weighted]; % new value
    DB_numb_gears = [DB_numb_gears, n_i];
    DB_topo = [DB_topo, topo];
    DB_TM_prop_r = [DB_TM_prop_r [TM_r.i2, TM_r.dim_m, TM_r.dim_V, TM_r.dim_L, TM_r.dim_d1, TM_r.dim_d2, TM_r.dim_x, TM_r.C]'];
    DB_FD_prop_r = [DB_FD_prop_r [FD_r.i, FD_r.m, FD_r.C]'];
    if n_i < 3
        x = zeros(1, 3-n_i);
        TM_r_temp.i = [TM_r.i, x];
        TM_f_temp.i = [TM_f.i, x];
    else
        TM_r_temp.i = TM_r.i;
        TM_f_temp.i = TM_f.i;
    end
    DB_E_r = [DB_E_r, motor_load_r.E];
    DB_gear_ratio_r = [DB_gear_ratio_r, TM_r_temp.i'];
    DB_num_shifts_r = [DB_num_shifts_r, num_shifts_r];
    DB_phi = [DB_phi, phi];
    DB_operation = [DB_operation, operation(cyc)];
    DB_shift_mode = [DB_shift_mode, shift_mode];
    DB_DT_num = [DB_DT_num, DT_num];
    DB_eff_DT_max = [DB_eff_DT_max, eff_DT_max];
    DB_FD_prop_f = [DB_FD_prop_f [FD_f.i, FD_f.m, FD_f.C]'];
    if mot_pwr_f == 0
        DB_mot_prop_f = [DB_mot_prop_f, zeros(6,1)];
        DB_inv_prop_f = [DB_inv_prop_f, zeros(2,1)];
        DB_eff_f = [DB_eff_f, 0];
        DB_TM_prop_f = [DB_TM_prop_f zeros(8,1)];
        DB_E_f = [DB_E_f, 0];
        DB_gear_ratio_f = [DB_gear_ratio_f, zeros(3,1)];
        DB_num_shifts_f = [DB_num_shifts_f, 0];
    else
        DB_mot_prop_f = [DB_mot_prop_f, [motor_f.pwr, motor_f.dim_m, motor_f.dim_V, motor_f.dim_L, motor_f.dim_d, motor_f.C]'];
        DB_inv_prop_f = [DB_inv_prop_f, [inverter_f.m, inverter_f.C]'];
        %DB_eff_f = [DB_eff_f, mean(eff_DT_f(eff_DT_f > 0))]; %this value does not
         % contain information about the delivered power
        DB_eff_f = [DB_eff_f, eff_DT_f_weighted]; %corrected efficiency value
        DB_TM_prop_f = [DB_TM_prop_f [TM_f.i2, TM_f.dim_m, TM_f.dim_V, TM_f.dim_L, TM_f.dim_d1, TM_f.dim_d2, TM_f.dim_x, TM_f.C]'];
        DB_E_f = [DB_E_f, motor_load_f.E];
        DB_gear_ratio_f = [DB_gear_ratio_f, TM_f_temp.i'];
        DB_num_shifts_f = [DB_num_shifts_f, num_shifts_f]; 
    end
end
end
end
end
end
end
end
end
end
end
end
end