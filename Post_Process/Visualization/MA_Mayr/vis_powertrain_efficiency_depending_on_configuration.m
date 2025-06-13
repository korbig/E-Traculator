function [] = vis_powertrain_efficiency_depending_on_configuration()    

% Calculate all efficiency values
[~, central_1_gear] = calculate_Efficiency(1, 'PSM', 75, 0, 1, 0, 'ReferenceCycle');
[~, central_2_gears] = calculate_Efficiency(1, 'PSM', 52.5, 0, 2, 1.51, 'ReferenceCycle');
[~, central_3_gears] = calculate_Efficiency(1, 'PSM', 52.5, 0, 3, 1.31, 'ReferenceCycle');
[~, axle_near_1_gear] = calculate_Efficiency(2, 'PSM', 50, 25, 1, 0, 'ReferenceCycle');
[~, axle_near_2_gears] = calculate_Efficiency(2, 'PSM', 35, 25, 2, 1.67, 'ReferenceCycle');
[~, axle_near_3_gears] = calculate_Efficiency(2, 'PSM', 35, 25, 3, 1.28, 'ReferenceCycle');
[~, wheel_near_1_gear] = calculate_Efficiency(4, 'PSM', 25, 12.5, 1, 0, 'ReferenceCycle');
[~, wheel_near_2_gears] = calculate_Efficiency(4, 'PSM', 17.5, 12.5, 2, 1.9, 'ReferenceCycle');
[~, wheel_near_3_gears] = calculate_Efficiency(4, 'PSM', 17.5, 12.5, 3, 1.34, 'ReferenceCycle');

% Create data arrays
central_data = [central_1_gear, central_2_gears, central_3_gears] * 100;
axle_data = [axle_near_1_gear, axle_near_2_gears, axle_near_3_gears] * 100;
wheel_data = [wheel_near_1_gear, wheel_near_2_gears, wheel_near_3_gears] * 100;

% Create tiled layout
figure('Position', [100 100 1200 400]);
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
colors = colororder; % Get MATLAB's standard colors

% Common settings
marker_size = 100;
edge_color = 'k';

% Central Motor Plot
nexttile;
hold on;
for i = 1:3
    scatter(i, central_data(i), marker_size, 'o',...
            'MarkerEdgeColor', edge_color,...
            'MarkerFaceColor', colors(i,:));
end
title('Central Motor');
xlabel('Number of Gears');
ylabel('Efficiency (%)');
grid on;
set(gca, 'XTick', 1:3, 'YTick', 0:10:100, 'XLim', [0.5 3.5]);
ylim([0 100]);

% Axle Individual Motors Plot
nexttile;
hold on;
for i = 1:3
    scatter(i, axle_data(i), marker_size, 'o',...
            'MarkerEdgeColor', edge_color,...
            'MarkerFaceColor', colors(i,:));
end
title('Axle Individual Motors');
xlabel('Number of Gears');
grid on;
set(gca, 'XTick', 1:3, 'YTick', 0:10:100, 'XLim', [0.5 3.5]);
ylim([0 100]);

% Wheel Individual Motors Plot
nexttile;
hold on;
h = gobjects(1,3); % Handles for legend
for i = 1:3
    h(i) = scatter(i, wheel_data(i), marker_size, 'o',...
            'MarkerEdgeColor', edge_color,...
            'MarkerFaceColor', colors(i,:));
end
title('Wheel Individual Motors');
xlabel('Number of Gears');
grid on;
set(gca, 'XTick', 1:3, 'YTick', 0:10:100, 'XLim', [0.5 3.5]);
ylim([0 100]);






% Create power range from 55 kW to 120 kW in 5 kW steps
power_values = 55:5:120;

% Preallocate array for efficiencies
efficiencies = zeros(size(power_values));

% Calculate efficiency for each power value
for i = 1:length(power_values)
    [~, eff] = calculate_Efficiency(1, 'PSM', power_values(i), 0, 2, 1.51, 'ReferenceCycle');
    efficiencies(i) = eff * 100;  % Convert to percentage
end

% Create the plot
figure;
scatter(power_values, efficiencies, 80, 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'b');

grid on;

% Add labels and title
xlabel('Motor Power (kW)', 'FontSize', 12);
ylabel('Efficiency (%)', 'FontSize', 12);
title('Motor Efficiency vs. Power', 'FontSize', 14);
xlim([50 125])
ylim([74 82])

end
