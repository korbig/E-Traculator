% % first run single calc. with nr. 2413, 40 kW, 20kW 2 gears, 2.5 gear step,
% % IM
% eff_best_eff=split_r_f.*eff_DT_r+(1-split_r_f).*eff_DT_f
% % now run single calc. with nr. 397, 60 kW, 30kW 2 gears, 1.7 gear step,
% % PSM
% eff_best_energy=split_r_f.*eff_DT_r+(1-split_r_f).*eff_DT_f
% figure;
% 
% % Plot efficiency for both configurations
% yyaxis left;
% plot(eff_best_eff, 'b-', 'LineWidth', 1.5); % Blue solid line
% hold on;
% plot(eff_best_energy, 'r--', 'LineWidth', 1.5); % Red dashed line
% ylabel('Efficiency');
% ylim([0 1]);
% 
% % Add power plot
% yyaxis right;
% plot(cycle.power, 'k:', 'LineWidth', 1.5); % Black dotted line
% ylabel('Cycle Power (kW)');
% ylim([0 50]);
% 
% yyaxis left;
% hold on;
% 
% % Add title, grid, and legend
% title('Comparison of Efficiency for the two "best" Configurations with Cycle Power');
% legend({'Efficiency of Best Average Efficiency Configuration', 'Efficiency of Best Energy Configuration', 'Cycle Power'}, 'Location', 'Best');
% grid on;
% 
% % Enhance plot appearance
% set(gca, 'FontSize', 12);
% xlabel('Time (s)');



% Calculate efficiency for both configurations
eff = split_r_f .* eff_DT_r + (1 - split_r_f) .* eff_DT_f;

% Plot efficiency for the configuration
yyaxis left;
plot(eff, 'b-', 'LineWidth', 1.5); % Blue solid line for efficiency
hold on;
ylabel('Efficiency');
ylim([0 1]);

% Set left y-axis color to black
set(gca, 'YColor', 'k');

% Add cycle power plot on the right axis
yyaxis right;
plot(cycle.power, 'k:', 'LineWidth', 1.5); % Black dotted line for power
ylabel('Cycle Power (kW)');
ylim([0 50]);

% Add cycle speed on the same right axis with appropriate scaling
yyaxis right;
hold on;
plot(cycle.speed, 'r--', 'LineWidth', 1.5); % Red dashed line for speed (in km/h)
ylabel('Cycle Power (kW) / Speed (km/h)');

% Set right y-axis color to black
set(gca, 'YColor', 'k');

% Powertrain description 
motor_type = mot_type; % Motor type
num_gears = length(TM_r.i); % Number of gears
gear_step = TM_r.i(1) / TM_r.i(end); % Gear step (ratio of highest to lowest gear)
motor_power_front = mot_pwr_f; % Front motor power
motor_power_rear = mot_pwr_r; % Rear motor power

% Add powertrain info to the title
title_str = sprintf('Power, Speed, and Efficiency for %s cycle\n%s, %d Gears, Gear Step: %.2f, Front Motor: %d kW, Rear Motor: %d kW', ...
    operation, motor_type, num_gears, gear_step, motor_power_front, motor_power_rear);
% Add title, grid, and legend
title(title_str, 'FontSize', 14);
legend({'Efficiency of Configuration', 'Cycle Power (kW)', 'Cycle Speed (km/h)'}, 'Location', 'Best');
grid on;

% Enhance plot appearance
set(gca, 'FontSize', 12);
xlabel('Time (s)');

% Limit x axis to only Points with Data
xlim([0 length(eff_DT_r)]);

hold off;


%% Here only Power and Efficiency

% Calculate efficiency for both configurations
eff = split_r_f .* eff_DT_r + (1 - split_r_f) .* eff_DT_f;

% Plot efficiency for the configuration
yyaxis left;
plot(eff, 'b-', 'LineWidth', 1.5); % Blue solid line for efficiency
hold on;
ylabel('Efficiency');
ylim([0 1]);

% Set left y-axis color to black
set(gca, 'YColor', 'k');

% Add cycle power plot on the right axis
yyaxis right;
plot(cycle.power, 'r', 'LineWidth', 1); % Red line for power
ylabel('Cycle Power (kW)');
ylim([0 50]);

% Set right y-axis color to black
set(gca, 'YColor', 'k');

% Powertrain description 
motor_type = mot_type; % Motor type
num_gears = length(TM_r.i); % Number of gears
gear_step = TM_r.i(1) / TM_r.i(end); % Gear step (ratio of highest to lowest gear)
motor_power_front = mot_pwr_f; % Front motor power
motor_power_rear = mot_pwr_r; % Rear motor power

% Add powertrain info to the title
title_str = sprintf('Power and Efficiency for %s cycle\n%s, %d Gears, Gear Step: %.2f, Front Motor: %d kW, Rear Motor: %d kW', ...
    operation, motor_type, num_gears, gear_step, motor_power_front, motor_power_rear);
% Add title, grid, and legend
title(title_str, 'FontSize', 14);
legend({'Efficiency of Configuration', 'Cycle Power (kW)'}, 'Location', 'Best');
grid on;

% Enhance plot appearance
set(gca, 'FontSize', 12);
xlabel('Time (s)');

% Limit x axis to only points with data
xlim([0 length(eff_DT_r)]);

hold off;



