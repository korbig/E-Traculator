function [energy_battery, motor_r_energy_losses, motor_f_energy_losses, inv_r_energy_losses, inv_f_energy_losses, TM_r_energy_losses, TM_f_energy_losses, differential_energy_losses, FD_energy_losses] = CalculateLossDistribution(topo,mot_load_r,mot_r,mot_load_f,mot_f, inv_r, inv_f, TM_r, gear_select_r, TM_f, gear_select_f)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%% Energy taken out of Battery
energy_battery=mot_load_r.E+mot_load_f.E;

%% Calculate energy consumed by the rear motor 

% Extract the load point
n_r_load = mot_load_r.n;  % Speed at the load point
T_r_load = mot_load_r.T;  % Torque at the load point

% Interpolate to find the efficiency at the given load point
eff_mot_r= interp2(mot_r.n, mot_r.T, mot_r.eff, n_r_load, T_r_load);
eff_mot_r(isnan(eff_mot_r))=1;

motor_r_power = mot_load_r.P;
eff_motor_r_weighted = sum(eff_mot_r.* motor_r_power)/ sum(motor_r_power); % Weighted efficiency of rear motor
motor_r_energy_losses = sum(motor_r_power.*topo/2.*(1-eff_mot_r))/3600; % Energy losses of the rear motor 

%% Calculate energy consumed by the front motor 

% Extract the load point
n_f_load = mot_load_f.n;  % Speed at the load point
T_f_load = mot_load_f.T;  % Torque at the load point

% Interpolate to find the efficiency at the given load point
eff_mot_f= interp2(mot_f.n, mot_f.T, mot_f.eff, n_f_load, T_f_load);
eff_mot_f(isnan(eff_mot_f))=1;

motor_f_power = mot_load_f.P;
eff_motor_f_weighted = sum(eff_mot_f.* motor_f_power)/ sum(motor_f_power);
motor_f_energy_losses = sum(motor_f_power.*topo/2.*(1-eff_mot_f))/3600; % Energy losses of the front motor 



%% Calculate energy consumed by the rear inverter 

% Interpolate to find the efficiency at the given load point
eff_inv_r = interp2(mot_r.n, mot_r.T, inv_r.eff, n_r_load, T_r_load);
eff_inv_r(isnan(eff_inv_r))=1;

inv_r_energy_losses = sum(motor_r_power.*topo/2.*(1-eff_inv_r))/3600; % Energy losses of the rear inverter 

%% Calculate energy consumed by the front inverter 

% Interpolate to find the efficiency at the given load point
eff_inv_f = interp2(mot_f.n, mot_f.T, inv_f.eff, n_f_load, T_f_load);
eff_inv_f(isnan(eff_inv_f))=1;

inv_f_energy_losses = sum(motor_f_power.*topo/2.*(1-eff_inv_f))/3600; % Energy losses of the front inverter in kWh 

%% Calculate energy consumed by the rear transmission 

TM_r_energy_losses = 0;  % Initialize total energy losses of transmission

for i = 1:length(gear_select_r)
    current_gear = gear_select_r(i);  % Select gear for this time step
    eff_TM_r = interp2(mot_r.n, mot_r.T, TM_r.eff(:,:,current_gear), n_r_load(i), T_r_load(i));
    eff_TM_r(isnan(eff_TM_r)) = 1;  % Handle NaNs
    TM_r_energy_losses = TM_r_energy_losses + motor_r_power(i) * topo / 2 * (1 - eff_TM_r);
end

TM_r_energy_losses = TM_r_energy_losses / 3600;  % Convert to kWh


%% Calculate energy consumed by the front transmission 

TM_f_energy_losses = 0;  % Initialize total energy losses of transmission

for i = 1:length(gear_select_f)
    current_gear = gear_select_f(i);  % Select gear for this time step
    eff_TM_f = interp2(mot_f.n, mot_f.T, TM_f.eff(:,:,current_gear), n_f_load(i), T_f_load(i));
    eff_TM_f(isnan(eff_TM_f)) = 1;  % Handle NaNs
    TM_f_energy_losses = TM_f_energy_losses + motor_f_power(i) * topo / 2 * (1 - eff_TM_f);
end

TM_f_energy_losses = TM_f_energy_losses / 3600;  % Convert to kWh



%% Calculate the energy losses of the differential  

if topo == 4
    differential_energy_losses=0;
end
if topo == 2
    eff_map_diff=0.97*ones(60,100);
    eff_diff_f = interp2(mot_f.n, mot_f.T, eff_map_diff, n_f_load, T_f_load);
    eff_diff_f(isnan(eff_diff_f))=0.01;
    differential_energy_losses_f = sum(motor_f_power.*topo/2.*(1-eff_diff_f))/3600;
    eff_diff_r = interp2(mot_r.n, mot_r.T, eff_map_diff, n_r_load, T_r_load);
    eff_diff_r(isnan(eff_diff_r))=1;
    differential_energy_losses_r = sum(motor_r_power.*topo/2.*(1-eff_diff_r))/3600;
    differential_energy_losses=differential_energy_losses_r+differential_energy_losses_f;
end

%% Calculate the energy losses of the final drive

    eff_map_FD=0.98*ones(60,100);
    eff_FD_f = interp2(mot_f.n, mot_f.T, eff_map_FD, n_f_load, T_f_load);
    eff_FD_f(isnan(eff_FD_f))=1;
    FD_energy_losses_f = sum(motor_f_power.*topo/2.*(1-eff_FD_f))/3600;
    eff_FD_r = interp2(mot_r.n, mot_r.T, eff_map_FD, n_r_load, T_r_load);
    eff_FD_r(isnan(eff_FD_r))=1;
    FD_energy_losses_r = sum(motor_r_power.*topo/2.*(1-eff_FD_r))/3600;
    FD_energy_losses=FD_energy_losses_r+FD_energy_losses_f;


%% Create Plot

% Summing up all energy losses
total_losses = motor_r_energy_losses + motor_f_energy_losses + ...
               inv_r_energy_losses + inv_f_energy_losses + ...
               TM_r_energy_losses + TM_f_energy_losses + ...
               differential_energy_losses + FD_energy_losses;

% Energy delivered to the wheels
energy_to_wheels = energy_battery - total_losses;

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






