function [energy_battery, motor_r_energy_losses, motor_f_energy_losses, inv_r_energy_losses, inv_f_energy_losses, TM_r_energy_losses, TM_f_energy_losses, differential_energy_losses, FD_energy_losses] = CalculateLossDistribution(topo,mot_load_r,mot_r,mot_load_f,mot_f, inv_r, inv_f, TM_r, gear_select_r, TM_f, gear_select_f, eff_DT_weighted)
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
eff_mot_r= interp2(mot_r.n, mot_r.T, mot_r.eff, n_r_load, T_r_load);

motor_r_power = mot_load_r.P;
motor_r_energy_losses = sum(motor_r_power.*topo/2.*(1-eff_mot_r))/3600; % Energy losses of the rear motor 

%% Calculate energy consumed by the front motor 

% Extract the load point
n_f_load = mot_load_f.n;  % Speed at the load point
T_f_load = mot_load_f.T;  % Torque at the load point
n_f_load = min(max(n_f_load, min(mot_f.n)), max(mot_f.n)); % Clamp within bounds
T_f_load = min(max(T_f_load, min(mot_f.T)), max(mot_f.T)); % Clamp within bounds

% Interpolate to find the efficiency at the given load point
eff_mot_f = interp2(mot_f.n, mot_f.T, mot_f.eff, n_f_load, T_f_load);

motor_f_power = mot_load_f.P;
motor_f_energy_losses = sum(motor_f_power.*topo/2.*(1-eff_mot_f))/3600; % Energy losses of the front motor 

%% Calculate energy consumed by the rear inverter 

% Interpolate to find the efficiency at the given load point
eff_inv_r = interp2(mot_r.n, mot_r.T, inv_r.eff, n_r_load, T_r_load);
inv_r_energy_losses = sum(motor_r_power.*topo/2.*(1-eff_inv_r))/3600; % Energy losses of the rear inverter 

%% Calculate energy consumed by the front inverter 

% Interpolate to find the efficiency at the given load point
eff_inv_f = interp2(mot_f.n, mot_f.T, inv_f.eff, n_f_load, T_f_load);
inv_f_energy_losses = sum(motor_f_power.*topo/2.*(1-eff_inv_f))/3600; % Energy losses of the front inverter in kWh 

%% Calculate energy consumed by the rear transmission 

TM_r_energy_losses = 0;  % Initialize total energy losses of transmission

for i = 1:length(gear_select_r)
    current_gear = gear_select_r(i);  % Select gear for this time step
    eff_TM_r = interp2(mot_r.n, mot_r.T, TM_r.eff(:,:,current_gear), n_r_load(i), T_r_load(i));
    TM_r_energy_losses = TM_r_energy_losses + motor_r_power(i) * topo / 2 * (1 - eff_TM_r);
end

TM_r_energy_losses = TM_r_energy_losses / 3600;  % Convert to kWh


%% Calculate energy consumed by the front transmission 

TM_f_energy_losses = 0;  % Initialize total energy losses of transmission

for i = 1:length(gear_select_f)
    current_gear = gear_select_f(i);  % Select gear for this time step
    eff_TM_f = interp2(mot_f.n, mot_f.T, TM_f.eff(:,:,current_gear), n_f_load(i), T_f_load(i));
    TM_f_energy_losses = TM_f_energy_losses + motor_f_power(i) * topo / 2 * (1 - eff_TM_f);
end

TM_f_energy_losses = TM_f_energy_losses / 3600;  % Convert to kWh



%% Calculate the energy losses of the differential  

if topo == 4
    differential_energy_losses=0;
end
if topo == 2
%     eff_map_diff=0.97*ones(60,100);
%     eff_diff_f = interp2(mot_f.n, mot_f.T, eff_map_diff, n_f_load, T_f_load);
%     eff_diff_f(isnan(eff_diff_f))=0.97;
%     differential_energy_losses_f = sum(motor_f_power.*topo/2.*(1-eff_diff_f))/3600;
%     eff_diff_r = interp2(mot_r.n, mot_r.T, eff_map_diff, n_r_load, T_r_load);
%     eff_diff_r(isnan(eff_diff_r))=0.97;
%     differential_energy_losses_r = sum(motor_r_power.*topo/2.*(1-eff_diff_r))/3600;
%     differential_energy_losses=differential_energy_losses_r+differential_energy_losses_f;
% Calculate the energy reaching the differential (motor output energy)
energy_motor_f_output = sum(motor_f_power .* topo / 2 .* eff_mot_f) / 3600; % Front motor output energy
energy_motor_r_output = sum(motor_r_power .* topo / 2 .* eff_mot_r) / 3600; % Rear motor output energy

% Differential losses
differential_energy_losses_f = energy_motor_f_output * (1 - 0.97); % 3% of front motor output energy
differential_energy_losses_r = energy_motor_r_output * (1 - 0.97); % 3% of rear motor output energy

% Combine differential losses
differential_energy_losses = differential_energy_losses_f + differential_energy_losses_r;
end

%% Calculate the energy losses of the final drive

%     eff_map_FD=0.98*ones(60,100);
%     eff_FD_f = interp2(mot_f.n, mot_f.T, eff_map_FD, n_f_load, T_f_load);
%     eff_FD_f(isnan(eff_FD_f))=0.98;
%     FD_energy_losses_f = sum(motor_f_power.*topo/2.*(1-eff_FD_f))/3600;
%     eff_FD_r = interp2(mot_r.n, mot_r.T, eff_map_FD, n_r_load, T_r_load);
%     eff_FD_r(isnan(eff_FD_r))=0.98;
%     FD_energy_losses_r = sum(motor_r_power.*topo/2.*(1-eff_FD_r))/3600;
%     FD_energy_losses=FD_energy_losses_r+FD_energy_losses_f;
% Energy reaching the final drive (motor output minus differential losses)
energy_to_final_drive_f = energy_motor_f_output - differential_energy_losses_f; % Front
energy_to_final_drive_r = energy_motor_r_output - differential_energy_losses_r; % Rear

% Final drive losses based on energy reaching the final drive
FD_energy_losses_f = energy_to_final_drive_f * (1 - 0.98); % 2% losses for front final drive
FD_energy_losses_r = energy_to_final_drive_r * (1 - 0.98); % 2% losses for rear final drive

% Combine final drive losses
FD_energy_losses = FD_energy_losses_f + FD_energy_losses_r;

%% Create Plot

% Summing up all energy losses
total_losses = motor_r_energy_losses + motor_f_energy_losses + ...
               inv_r_energy_losses + inv_f_energy_losses + ...
               TM_r_energy_losses + TM_f_energy_losses + ...
               differential_energy_losses + FD_energy_losses;

% Energy delivered to the wheels
energy_to_wheels = energy_battery - total_losses;
%energy_to_wheels = eff_DT_weighted*energy_battery;

% Data for the plot (including energy delivered to the wheels)
energy_components = [TM_r_energy_losses, TM_f_energy_losses, ...
                     motor_r_energy_losses, motor_f_energy_losses, ...
                     inv_r_energy_losses, inv_f_energy_losses, ...
                     FD_energy_losses, differential_energy_losses, ...
                     energy_to_wheels];

% Labels for each component (including the energy delivered to wheels)
component_labels = {'Rear Transmission', 'Front Transmission', 'Rear Motor', 'Front Motor', ...
                    'Rear Inverter', 'Front Inverter', 'Final Drive', 'Differential', ...
                    'Energy to Wheels'};

% Create a figure
figure;

% Horizontal stacked bar plot for all energy components (losses + energy to wheels)
barh(1, energy_components, 'stacked');

% Add title and labels
title('Energy Distribution in Powertrain');
xlabel('Energy (kWh)');
ylabel('Powertrain Components');
set(gca, 'yticklabel', {'Total Energy Flow'});

% Add legend for the components
legend(component_labels, 'Location', 'eastoutside');

grid on;

end






