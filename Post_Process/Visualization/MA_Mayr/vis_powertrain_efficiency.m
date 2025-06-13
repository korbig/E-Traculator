function [] = vis_powertrain_efficiency()    

% Compute efficiency distributions for different powertrain configurations
central = calculate_Efficiency(1, 'PSM', 52.5, 0, 2, 1.51, 'ReferenceCycle'); % Best central motor configuration
axle_near = calculate_Efficiency(2, 'PSM', 35, 25, 2, 1.67, 'ReferenceCycle'); % Best axle individual motor configuration
wheel_near = calculate_Efficiency(4, 'PSM', 25, 12.5, 1, 0, 'ReferenceCycle'); % Best wheel individual motor configuration

% Define bin edges from 50% to 95% efficiency
bin_edges = linspace(0.5, 0.95, 10); % 10 bins from 0.5 to 0.95
bin_centers = (bin_edges(1:end-1) + bin_edges(2:end)) / 2; % Compute bin centers
bin_centers_scaled = bin_centers * 100; % Scale to percentage

% Compute histogram counts for each dataset
counts_central = histcounts(central, bin_edges);
counts_axle_near = histcounts(axle_near, bin_edges);
counts_wheel_near = histcounts(wheel_near, bin_edges);

% Normalize counts to percentage
total_central = sum(counts_central);
total_axle_near = sum(counts_axle_near);
total_wheel_near = sum(counts_wheel_near);

if total_central > 0
    counts_central = (counts_central / total_central) * 100;
end
if total_axle_near > 0
    counts_axle_near = (counts_axle_near / total_axle_near) * 100;
end
if total_wheel_near > 0
    counts_wheel_near = (counts_wheel_near / total_wheel_near) * 100;
end

% Combine counts into a matrix for grouped bar plot
counts_matrix = [counts_central; counts_axle_near; counts_wheel_near]';

% Create grouped bar plot
figure;
bar(bin_centers_scaled, counts_matrix, 'grouped');

% Customize x-axis ticks and labels
xticks(50:5:95); % Set x-axis ticks at 50, 55, 60, ..., 95
xlabel('Efficiency (%)');
ylabel('Percentage (%)');
%title('Efficiency Distribution for Different Powertrain Configurations', 'FontSize', 14);

% Add legend
legend({'Central', 'Axle Near', 'Wheel Near'}, 'Location', 'best');

% Grid and display
grid on;

% Define threshold
threshold = 0.5;

% Compute percentage of points below 50% efficiency
perc_below_50_central = (sum(central < threshold) / length(central)) * 100;
perc_below_50_axle = (sum(axle_near < threshold) / length(axle_near)) * 100;
perc_below_50_wheel = (sum(wheel_near < threshold) / length(wheel_near)) * 100;

% Display results
fprintf('Percentage of points below 50%% efficiency:\n');
fprintf('Central Motor: %.2f%%\n', perc_below_50_central);
fprintf('Axle Individual: %.2f%%\n', perc_below_50_axle);
fprintf('Wheel Individual: %.2f%%\n', perc_below_50_wheel);

figure;
hold on;

% Plot the different architectures with distinct colors and line styles
plot(central);       % Central Motor 
plot(axle_near);     % Axle Individual Motors 
plot(wheel_near);    % Wheel Individual Motors 

% Set x-axis limits
xlim([500 1500]);

% Adjust x-ticks to show time in seconds
xticks(500:100:1500);      % Keep tick positions in deciseconds
xticklabels(50:10:150);    % Convert to seconds

% Add labels and title
xlabel('Time (s)');
ylabel('Efficiency');
%title('Efficiency Over Time for Different Architectures');

% Add a legend
legend({'Central Motor', 'Axle Individual Motors', 'Wheel Individual Motors'}, 'Location', 'best');

grid on;




% Define the working cycles
cycles = {'ReferenceCycle_DiscHarrow', 'ReferenceCycle_Fertilizing', ...
          'ReferenceCycle_Mowing', 'ReferenceCycle_Seeding', 'ReferenceCycle_Transport'};

% Initialize efficiency storage
efficiencies = struct();

for i = 1:length(cycles)
    cycle_name = cycles{i}; % Get the current cycle name
    
    % Compute average efficiencies for each configuration
    [~, efficiencies.central(i)] = calculate_Efficiency(1, 'PSM', 52.5, 0, 2, 1.51, cycle_name);
    [~, efficiencies.axle_near(i)] = calculate_Efficiency(2, 'PSM', 35, 25, 2, 1.67, cycle_name);
    [~, efficiencies.wheel_near(i)] = calculate_Efficiency(4, 'PSM', 25, 12.5, 1, 0, cycle_name);
end

% Convert to table for better readability 
% efficiency_table = struct2table(efficiencies);
% disp(efficiency_table);


% Define the cycles
cycles = {'Disc Harrow', 'Fertilizing', 'Mowing', 'Seeding', 'Transport'};

% Use the efficiencies struct for calculated values
efficiency_data = struct();

% Efficiencies for each motor type and cycle (taken from the calculated values)
efficiency_data.central_motor = efficiencies.central;  % Central motor efficiencies
efficiency_data.axle_individual_motor = efficiencies.axle_near;  % Axle individual motors
efficiency_data.wheel_individual_motor = efficiencies.wheel_near;  % Wheel individual motors

% Create a figure for the plot
figure;
hold on;

ax = gca;
colors = ax.ColorOrder; % Get the default ColorOrder

% Plot small balls for each motor architecture (central, axle, wheel)
% Central motor 
scatter(1:5, efficiency_data.central_motor, 100, 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', colors(1,:));

% Axle individual motor 
scatter(1:5 + 0.25, efficiency_data.axle_individual_motor, 100, 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', colors(2,:));

% Wheel individual motor
scatter(1:5 + 0.5, efficiency_data.wheel_individual_motor, 100, 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', colors(3,:));

% Add labels and title
set(gca, 'XTick', 1:5, 'XTickLabel', cycles, 'XTickLabelRotation', 45);
ylabel('Average Efficiency');
title('Efficiency Comparison for Different Cycles');
legend({'Central Motor', 'Axle Individual Motors', 'Wheel Individual Motors'});

% Adjust x-axis limits to add space on the left and right
xlim([0.5, 5.5]);
ylim([0.5, 1]);



end
