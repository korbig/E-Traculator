% Data for plotting (https://dieselnet.com/standards/eu/nonroad.php)

stages = {'Stage I', 'Stage II', 'Stage IIIA', 'Stage IIIB', 'Stage IV', 'Stage V'};
HC_NOx = [10.5, 7, 4, 2.19, 0.59, 0.59]; % HC+NOx values in g/kWh
PM = [0.54, 0.2, 0.2, 0.025, 0.025, 0.015]; % PM values in g/kWh

% Create figure
figure;
hold on;
grid on;

% Plot HC+NOx on the primary y-axis
yyaxis left;
plot(HC_NOx, '-o', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'HC+NOx (g/kWh)');
ylabel('HC+NOx (g/kWh)', 'Color', 'k'); % Make left y-axis label black
ylim([0 12]); % Adjust y-axis limits for HC+NOx
set(gca, 'YColor', 'k'); % Make left y-axis ticks black

% Plot PM on the secondary y-axis
yyaxis right;
plot(PM, '-s', 'Color', 'k', 'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', 'PM (g/kWh)');
ylabel('PM (g/kWh)', 'Color', 'k'); % Make right y-axis label black
ylim([0 0.6]); % Adjust y-axis limits for PM
set(gca, 'YColor', 'k'); % Make right y-axis ticks black

% Customize x-axis
xticks(1:length(stages));
xticklabels(stages);
xlim([0.5 6.5])

% Add title and legend
%title('HC+NOx and PM Emission Limits Across EU Stages');
legend('HC+NOx (g/kWh)', 'PM (g/kWh)', 'Location', 'northeast');

hold off;