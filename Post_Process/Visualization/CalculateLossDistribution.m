function [energy_battery, motor_r_energy_losses, motor_f_energy_losses, inv_r_energy_losses, inv_f_energy_losses, TM_r_energy_losses, TM_f_energy_losses, differential_energy_losses, FD_energy_losses] = CalculateLossDistribution(topo,mot_load_r,mot_r,mot_load_f,mot_f, inv_r, inv_f, TM_r, gear_select_r, TM_f, gear_select_f, eff_DT_weighted, timestep)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%% Energy taken out of Battery
energy_battery=mot_load_r.E+mot_load_f.E;

%% Calculate energy consumed by the rear motor 

% Extract the load point
n_r_load = mot_load_r.n;  % Speed at the load point
T_r_load = mot_load_r.T;  % Torque at the load point
n_r_load = min(max(n_r_load, min(mot_r.n)), max(mot_r.n)); % Clamp within bounds
T_r_load = min(max(T_r_load, min(mot_r.T)), max(mot_r.T)); % Clamp within bounds

% Interpolate to find the efficiency at the given load point
eff_mot_r = interp2(mot_r.n, mot_r.T, mot_r.eff, n_r_load, T_r_load);

motor_r_power = mot_load_r.P;
motor_r_energy_losses = sum(motor_r_power .* topo / 2 .* (1 - eff_mot_r) * timestep) / 3600; % Multiply by timestep

%% Calculate energy consumed by the front motor 

% Extract the load point
n_f_load = mot_load_f.n;  
T_f_load = mot_load_f.T;  
n_f_load = min(max(n_f_load, min(mot_f.n)), max(mot_f.n)); 
T_f_load = min(max(T_f_load, min(mot_f.T)), max(mot_f.T)); 

% Interpolate efficiency
eff_mot_f = interp2(mot_f.n, mot_f.T, mot_f.eff, n_f_load, T_f_load);

motor_f_power = mot_load_f.P;
motor_f_energy_losses = sum(motor_f_power .* topo / 2 .* (1 - eff_mot_f) * timestep) / 3600; % Multiply by timestep

%% Calculate energy consumed by the rear inverter 

eff_inv_r = interp2(mot_r.n, mot_r.T, inv_r.eff, n_r_load, T_r_load);
inv_r_energy_losses = sum(motor_r_power .* topo / 2 .* (1 - eff_inv_r) * timestep) / 3600; % Multiply by timestep

%% Calculate energy consumed by the front inverter 

eff_inv_f = interp2(mot_f.n, mot_f.T, inv_f.eff, n_f_load, T_f_load);
inv_f_energy_losses = sum(motor_f_power .* topo / 2 .* (1 - eff_inv_f) * timestep) / 3600; % Multiply by timestep

%% Calculate energy consumed by the rear transmission 

TM_r_energy_losses = 0;

for i = 1:length(gear_select_r)
    current_gear = gear_select_r(i);  
    eff_TM_r = interp2(mot_r.n, mot_r.T, TM_r.eff(:,:,current_gear), n_r_load(i), T_r_load(i));
    TM_r_energy_losses = TM_r_energy_losses + motor_r_power(i) * topo / 2 * (1 - eff_TM_r) * timestep;
end

TM_r_energy_losses = TM_r_energy_losses / 3600;

%% Calculate energy consumed by the front transmission 

TM_f_energy_losses = 0;

for i = 1:length(gear_select_f)
    current_gear = gear_select_f(i);  
    eff_TM_f = interp2(mot_f.n, mot_f.T, TM_f.eff(:,:,current_gear), n_f_load(i), T_f_load(i));
    TM_f_energy_losses = TM_f_energy_losses + motor_f_power(i) * topo / 2 * (1 - eff_TM_f) * timestep;
end

TM_f_energy_losses = TM_f_energy_losses / 3600;

%% Calculate the energy losses of the differential  

if topo == 4
    differential_energy_losses = 0;
end

if topo == 2
    energy_motor_f_output = sum(motor_f_power .* topo / 2 .* eff_mot_f * timestep) / 3600;
    energy_motor_r_output = sum(motor_r_power .* topo / 2 .* eff_mot_r * timestep) / 3600;

    differential_energy_losses_f = energy_motor_f_output * (1 - 0.97);
    differential_energy_losses_r = energy_motor_r_output * (1 - 0.97);

    differential_energy_losses = differential_energy_losses_f + differential_energy_losses_r;
end

%% Calculate the energy losses of the final drive

energy_to_final_drive_f = energy_motor_f_output - differential_energy_losses_f;
energy_to_final_drive_r = energy_motor_r_output - differential_energy_losses_r;

FD_energy_losses_f = energy_to_final_drive_f * (1 - 0.98);
FD_energy_losses_r = energy_to_final_drive_r * (1 - 0.98);

FD_energy_losses = FD_energy_losses_f + FD_energy_losses_r;

%% Create Plot

total_losses = motor_r_energy_losses + motor_f_energy_losses + ...
               inv_r_energy_losses + inv_f_energy_losses + ...
               TM_r_energy_losses + TM_f_energy_losses + ...
               differential_energy_losses + FD_energy_losses;

energy_to_wheels = energy_battery - total_losses;

energy_components = [TM_r_energy_losses, TM_f_energy_losses, ...
                     motor_r_energy_losses, motor_f_energy_losses, ...
                     inv_r_energy_losses, inv_f_energy_losses, ...
                     FD_energy_losses, differential_energy_losses, ...
                     energy_to_wheels];

component_labels = {'Rear Transmission', 'Front Transmission', 'Rear Motor', 'Front Motor', ...
                    'Rear Inverter', 'Front Inverter', 'Final Drive', 'Differential', ...
                    'Energy to Wheels'};

figure;
barh(1, energy_components, 'stacked');

title('Energy Distribution in Powertrain');
xlabel('Energy (kWh)');
ylabel('Powertrain Components');
set(gca, 'yticklabel', {'Total Energy Flow'});
legend(component_labels, 'Location', 'eastoutside');

grid on;
end






