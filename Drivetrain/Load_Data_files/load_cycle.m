function [cycle] = load_cycle(operation)
%% Information
% This function can be used to load implement cycles from .mat files into
% the Matlab Workspace. Before running the script, a specific cycle name
% has to be defined in the way: operation = 'Plow'
% The possible cycles (for now) are:
% 'Plow', 'Cultivator', 'Transport', 'Mower', 'PowerHarrow', 'Seeder'

% Simon Mailhammer
% 29.08.2023

%% Function for sorting out high force values at low speeds (v <= 0.6 km/h) 
    function [cycle] = sort_out_force(cycle)
        for i = 1:length(cycle.speed)
            if cycle.speed(i) <= 0.6
                cycle.force(i) = 0;
            end
        end
    end

%% Loading process
P_max_tractor = 93.7;  %Maximum power of tractor used in cycle from Ettl (from Transport) [kW]
P_target = 50; % Target tractor power [kW]
eff_pto = 0.95;  % values derived from tractor power balance in Renius p. 139
eff_transmission = 0.85; % values derived from tractor power balance in Renius p. 139 


Task = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\' + string(operation) + '.mat');  % Load raw data

n = Task.(operation)(:,2);  % load engine speed
T = Task.(operation)(:,3);  % load engine torque
%v_gps = Task.(operation)(:,4);
cycle.speed = Task.(operation)(:,5);  % load tractor front axle speed
%slip = Task.(operation)(:,6);
P = (T.* n.* (2*pi)/(60*1000));    % Calculate originial power from torque and speed at PTO shaft
cycle.power = P/P_max_tractor * P_target;  % Scale power  

%% Only for PTO Operations
if size(Task.(operation), 2) > 8
    PTO_P_max = max(Task.(operation)(:,9));   % Determine static PTO power
    cycle.PTO_speed = Task.(operation)(:,10);  % Enter PTO speed values from table 
    P_max = max(P);   % Calculate maximum power within cycle
    cycle.PTO_power = PTO_P_max/P_max * cycle.power;   % Scale PTO power with the assumption that the PTO power always has the same share of the total power
    cycle.PTO_torque = cycle.PTO_power ./ cycle.PTO_speed * 60*1000/(2*pi);  % Calculate PTO torque from power and speed 
    cycle.force = (cycle.power - cycle.PTO_power) .*eff_transmission/eff_pto .* 3.6 * 1000 ./ cycle.speed;  % Calculate Pull force: The power which is not needed for PTO goes into pull force
    cycle.traction_power = (cycle.power - cycle.PTO_power) .*eff_transmission/eff_pto;  % Traction power at wheel hub
else
    cycle.force = cycle.power .* eff_transmission/eff_pto .* 3.6 * 1000 ./ cycle.speed;  % Caclculate pull force if no PTO needed
    cycle.traction_power = cycle.power .*eff_transmission/eff_pto;  % Traction power at wheel hub
end

%% Cleaning of force values
[cycle]=sort_out_force(cycle);

max_force = 32623.2;  % Maximum transmittable tire force based on Fendt 718

% Cut off values that are higher as maximum traction force of tractor
for j =1 : length(cycle.force)
    if cycle.force(j) > max_force
        cycle.force(j) = max_force;
    end
end

end