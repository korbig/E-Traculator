%%
%% Energy consumption cycles

%%
% The two scripts Analysis_all_DT.m and Analysis_PTO.m have to be runned
% before this script can be used.
%%

% operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];

% Calculate maximum and minimum time dependent energy consumption of traction
res_E_t = [];
for i = 1:6
    res_E_t(i,:) = res_E(i,:) ./ (times(i)/3600);
    res_max_E_t(i) = max(res_E_t(i,marker_DT_full));
    res_min_E_t(i) = min(res_E_t(i,marker_DT_full));
end

% Calculate maximum and minimum time dependent energy consumption of PTO
res_PTO_E_t = [];
for i = 1:3
    res_PTO_E_t(i,:) = res_PTO_E(i,:) ./ (times(3+i)/3600);
    res_max_PTO_E_t(i) = max(res_PTO_E_t(i,marker_PTO_DT_full));
    res_min_PTO_E_t(i) = min(res_PTO_E_t(i,marker_PTO_DT_full));
end

% Calculate overall maximum and minimum time dependent energy consumption
plot_max_E_t = res_max_E_t;
plot_min_E_t = res_min_E_t;
plot_max_E_t(4:6) = res_max_E_t(4:6) + res_max_PTO_E_t;
plot_min_E_t(4:6) = res_min_E_t(4:6) + res_min_PTO_E_t;

% Calulate area output 
A_t = width .* speed/10;  % determine here ha/h
A_t(3) = 3.6 / (times(3)/3600); % Calculate here km/h with distance determined from speed integration

% Calculate overall maximum and minimum area dependent energy consumption
for i = 1:6 
    plot_max_E_a(i) = plot_max_E_t(i) / A_t(i);
    plot_min_E_a(i) = plot_min_E_t(i) / A_t(i);
end

% Plot time dependent energy consumption
figure;
scatter(1:6, plot_max_E_t, 60, 'filled')
hold on
scatter(1:6, plot_min_E_t, 60, 'filled')
xlim([0.5 6.5])
xticks(1:6)
ylim([0 65])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder"];
xticklabels(operation)
grid on
ylabel('Energy consumption in kWh/h')
lgd = legend('Highest consumption', 'Lowest consumption');
lgd.Location = 'North';

% Plot area dependent energy consumption
figure
scatter(1:6, plot_max_E_a, 60, 'filled')
hold on
scatter(1:6, plot_min_E_a, 60, 'filled')
%xline(6.5)
xlim([0.5 6.5])
xticks(1:6)
%ylim([0 45])
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder"];
xticklabels(operation)
grid on
ylabel('Energy consumption in kWh/ha')
lgd = legend('Highest consumption', 'Lowest consumption');
lgd.Location = 'North';

% Necessary energy depending on time
t(1) = 0.1;
t(2:11) = 1:10;
figure
for i = 1:6
    p = plot(t,plot_min_E_t(i).*t);
    p.LineWidth = 2;
    hold on
end
grid on 
xlabel('Time in h')
ylabel('Energy demand in kWh')
operation = ["Plow", "Cultivator", "Transport", "Mower", "Power harrow", "Seeder"];
lgd = legend(operation);
title(lgd,'Implement')
lgd.Location='Northwest';

%% Lukas, find configurations with minimum Energy Consumptions for each operation

% % Initialize storage for the results
% min_energy_consumptions = inf(6, 1);  % Start with infinity to find the minimum
% best_energy_labels = strings(6, 1);
% best_energy_indices = zeros(6, 1);  % To store the index of the best drivetrain for energy consumption
% operation_labels = ["Plow", "Cultivator", "Transport", "Mower", "Power\newlineharrow", "Seeder"];
% pto_operations = ["Mower", "PowerHarrow", "Seeder"];
% 
% % Create an empty array for PTO energy that matches the size of res_E
% full_res_PTO_E = zeros(size(res_E));
% 
% % Map the PTO energy data to the corresponding drivetrain configurations in res_E
% for op = 1:length(pto_operations)
%     % Find the corresponding drivetrain indices in DB_DT_num that match the PTO operations
%     pto_indices = find(strcmp(DB_operation, pto_operations(op)));
% 
%     % Iterate over each drivetrain configuration
%     for i = 1:length(res_index)
%         % Check if the current drivetrain is part of the PTO indices
%         if any(DB_DT_num(pto_indices) == res_index(i))
%             % Assign the PTO energy to the corresponding position in full_res_PTO_E
%             full_res_PTO_E(op, i) = res_PTO_E(op, find(DB_DT_num(pto_indices) == res_index(i)));
%         end
%     end
% end
% 
% % Loop through all combinations and find the best drivetrain based on minimum energy consumption for each operation
% for mot_type = unique(res_mot_type)
%     for gear = unique(res_num_gears)
%         for phi = unique(res_phi)
%             % Generate logical arrays for the current combination
%             mot_type_array = (res_mot_type == mot_type);
%             gear_array = (res_num_gears == gear);
%             phi_array = (res_phi == phi);
%             topo_array = (res_topo == 2); % Filter for res_topo == 2
% 
%             % Find indices matching the current combination
%             a = find(marker_DT_full & mot_type_array & gear_array & phi_array & topo_array);
% 
%             if isempty(a)
%                 continue; % Skip to the next iteration if no indices found
%             end
% 
%             % Compute the minimum energy consumption values for this combination
%             for op = 1:length(operation_labels)
%                 operation_name = operation_labels(op);
% 
%                 % Check if the operation involves PTO
%                 if ismember(operation_name, pto_operations)
%                     % Combine traction and PTO energy consumptions
%                     energy_consumptions = res_E(op, a) + full_res_PTO_E(op, a);
%                 else
%                     % Use only traction energy consumption
%                     energy_consumptions = res_E(op, a);
%                 end
% 
%                 %Check if we found a new minimum energy consumption for this operation
%                 [min_energy, min_idx] = min(energy_consumptions);
% 
%                 if min_energy < min_energy_consumptions(op)
%                     min_energy_consumptions(op) = min_energy;
%                     best_energy_indices(op) = a(min_idx);  % Store the index of the best drivetrain
%                     motor_power = res_mot_pwr(best_energy_indices(op));
%                     topology = res_topo(best_energy_indices(op));
%                     best_energy_labels(op) = sprintf('%d kW, %d Gears, \\phi=%.1f, %s, Topo: %d', motor_power, gear, phi, char(mot_type), topology);
%                 end
%             end
%         end
%     end
% end
% 
% % Display the best drivetrain indices and details for each operation based on minimum energy consumption
% for op = 1:length(operation_labels)
%     fprintf('Operation: %s\n', operation_labels(op));
%     fprintf('Min Energy Consumption: %.2f kWh\n', min_energy_consumptions(op));
%     fprintf('Best Drivetrain Index for Energy Consumption: %d\n', best_energy_indices(op));
%     fprintf('Best Drivetrain for Energy Consumption: %s\n', best_energy_labels(op));
%     fprintf('----------------------------\n');
% end

