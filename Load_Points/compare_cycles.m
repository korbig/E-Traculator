% List of struct names
PowerHarrow = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\PowerHarrow_ftm.mat').cycle;
Fertilizing = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Fertilizing_ftm.mat').cycle;
Seeder = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Seeder_ftm.mat').cycle;
Mower = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Mower_cycle.mat').cycle;
Transport = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Transport_ftm.mat').cycle;
ReferenceCycle = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\ReferenceCycle.mat').cycle;


cycleNames = {'PowerHarrow', 'Fertilizing', 'Seeder', 'Mower', 'Transport', 'ReferenceCycle'};

% Initialize arrays to store average and maximum speeds
averageSpeeds = zeros(1, length(cycleNames));
maximumSpeeds = zeros(1, length(cycleNames));

% Calculate average and maximum speeds for each cycle
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i}); % Access the struct dynamically
    averageSpeeds(i) = mean(cycleData.speed);
    maximumSpeeds(i) = max(cycleData.speed);
    averagePowers(i) = mean(cycleData.power);
    maximumPowers(i) = max(cycleData.power);
end

% Create a grouped bar plot for speeds
figure;
barData = [averageSpeeds; maximumSpeeds]';
bar(barData);
legend({'Average Speed', 'Maximum Speed'}, 'Location', 'northwest');
set(gca, 'XTickLabel', cycleNames);
ylabel('Speed (km/h)');
ylim([0 42]);
grid on;

% Create a grouped bar plot for powers
figure;
barData = [averagePowers; maximumPowers]';
bar(barData);
legend({'Average Power', 'Maximum Power'}, 'Location', 'northwest');
set(gca, 'XTickLabel', cycleNames);
ylabel('Power (kW)');
ylim([0 55]);
grid on;





figure;
allSpeeds = [];
groupLabels = [];
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i});
    allSpeeds = [allSpeeds; cycleData.speed];
    groupLabels = [groupLabels; repmat(categorical(cycleNames(i)), length(cycleData.speed), 1)];
end
boxplot(allSpeeds, groupLabels);
xlabel('Cycle');
ylabel('Speed (km/h)');
grid on;



% Define the working segments and their indices
segments = {'Power Harrow', 'Transport', 'Fertilizing', 'Sowing', 'Mowing'};
segmentIndices = [1, 800, 1733, 2933, 4000, 5000]; 
%Samples 1 to 800: PowerHarrow
%Samples 801 to 1733: Transport
%Samples 1734 to 2933: Fertilizing
%Samples 2934 to 4000: Seeding
%Samples 4001 to 5000: Mowing


% Data from the Reference Cycle
time = 1:length(ReferenceCycle.speed); 
speed = ReferenceCycle.speed;
power = ReferenceCycle.power;

% Create a plot
figure;
hold on;

% Define colors for each segment
colors = lines(length(segments));

% Plot each segment with different colors
for i = 1:length(segments)
    % Define segment range
    startIdx = segmentIndices(i);
    if i < length(segments)
        endIdx = segmentIndices(i + 1) - 1;
    else
        endIdx = length(time); % Last segment goes to the end
    end
    
    % Plot the segment
    plot(time(startIdx:endIdx), speed(startIdx:endIdx), 'LineWidth', 1.5, ...
         'Color', colors(i, :), 'DisplayName', segments{i});
end

% Add labels and legend
xlabel('Time (s)');
ylabel('Speed (km/h)');
legend('show', 'Location', 'northeast');
grid on;

hold off;



% Define the working segments and their indices
segments = {'Power Harrow', 'Transport', 'Fertilizing', 'Sowing', 'Mowing'};
segmentIndices = [1, 801, 1734, 2935, 4001, 5000]; 
% Samples 1 to 800: PowerHarrow
% Samples 801 to 1733: Transport
% Samples 1734 to 2933: Fertilizing
% Samples 2934 to 4000: Seeding
% Samples 4001 to 5000: Mowing

% Data from the Reference Cycle
time = 1:length(ReferenceCycle.speed);
variables = {'speed', 'power', 'PTO_speed', 'PTO_power', 'PTO_torque', 'traction_power', 'force'};
titles = {'Speed (km/h)', 'Power (kW)', 'PTO Speed (rpm)', 'PTO Power (kW)', ...
          'PTO Torque (Nm)', 'Traction Power (kW)', 'Force (N)'};

% Create a figure with subplots
figure;

% Define colors for each segment
colors = lines(length(segments));

% Loop through each variable to create subplots
for v = 1:length(variables)
    subplot(length(variables), 1, v); % Create a subplot for each variable
    hold on;
    
    % Get the variable data dynamically
    data = ReferenceCycle.(variables{v});
    
    % Plot each segment with different colors
    for i = 1:length(segments)
        % Define segment range
        startIdx = segmentIndices(i);
        if i < length(segments)
            endIdx = segmentIndices(i + 1) - 1;
        else
            endIdx = length(time); % Last segment goes to the end
        end
        
        % Plot the segment
        plot(time(startIdx:endIdx), data(startIdx:endIdx), 'LineWidth', 1.5, ...
             'Color', colors(i, :), 'DisplayName', segments{i});
        xlim([0 5000]);
    end
    
    % Add labels and titles
    ylabel(titles{v});
    if v == 1
        legend('show', 'Location', 'northeast'); % Show legend only on the first plot
    end
    if v == length(variables)
        xlabel('Time (s)');
    end
    grid on;
    hold off;
end

%% Divided in PTO and Traction power
% Define the working segments and their indices
segments = {'Power Harrow', 'Transport', 'Fertilizing', 'Sowing', 'Mowing'};
segmentIndices = [1, 801, 1734, 2935, 4001, 5000]; 
% Samples 1 to 800: PowerHarrow
% Samples 801 to 1733: Transport
% Samples 1734 to 2933: Fertilizing
% Samples 2934 to 4000: Seeding
% Samples 4001 to 5000: Mowing

% Data from the Reference Cycle
time = 1:length(ReferenceCycle.speed);

% Variables for PTO and non-PTO
nonPTO_variables = {'speed', 'power', 'traction_power', 'force'};
nonPTO_titles = {'Speed (km/h)', 'Power (kW)', 'Traction Power (kW)', 'Force (N)'};

PTO_variables = {'PTO_speed', 'PTO_power', 'PTO_torque'};
PTO_titles = {'PTO Speed (rpm)', 'PTO Power (kW)', 'PTO Torque (Nm)'};

% Create a figure for non-PTO variables
figure;

% Define colors for each segment
colors = lines(length(segments));

% Loop through non-PTO variables to create subplots
for v = 1:length(nonPTO_variables)
    subplot(length(nonPTO_variables), 1, v); % Create a subplot for each non-PTO variable
    hold on;
    
    % Get the variable data dynamically
    data = ReferenceCycle.(nonPTO_variables{v});
    
    % Plot each segment with different colors
    for i = 1:length(segments)
        % Define segment range
        startIdx = segmentIndices(i);
        if i < length(segments)
            endIdx = segmentIndices(i + 1) - 1;
        else
            endIdx = length(time); % Last segment goes to the end
        end
        
        % Plot the segment
        plot(time(startIdx:endIdx), data(startIdx:endIdx), 'LineWidth', 1.5, ...
             'Color', colors(i, :), 'DisplayName', segments{i});
        xlim([0 5000]);
    end
    
    % Add labels and titles
    ylabel(nonPTO_titles{v});
    if v == 1
        legend('show', 'Location', 'northeast'); % Show legend only on the first plot
    end
    if v == length(nonPTO_variables)
        xlabel('Time (s)');
    end
    grid on;
    hold off;
end

% Create a figure for PTO variables
figure;

% Loop through PTO variables to create subplots
for v = 1:length(PTO_variables)
    subplot(length(PTO_variables), 1, v); % Create a subplot for each PTO variable
    hold on;
    
    % Get the variable data dynamically
    data = ReferenceCycle.(PTO_variables{v});
    
    % Plot each segment with different colors
    for i = 1:length(segments)
        % Define segment range
        startIdx = segmentIndices(i);
        if i < length(segments)
            endIdx = segmentIndices(i + 1) - 1;
        else
            endIdx = length(time); % Last segment goes to the end
        end
        
        % Plot the segment
        plot(time(startIdx:endIdx), data(startIdx:endIdx), 'LineWidth', 1.5, ...
             'Color', colors(i, :), 'DisplayName', segments{i});
        xlim([0 5000]);
    end
    
    % Add labels and titles
    ylabel(PTO_titles{v});
    if v == 1
        legend('show', 'Location', 'northeast'); % Show legend only on the first plot
    end
    if v == length(PTO_variables)
        xlabel('Time (s)');
    end
    grid on;
    hold off;
end

%% Speed and force of the different operations in the reference cycle
speed = ReferenceCycle.speed;
force = ReferenceCycle.force/1000;

% Sample indices for each operation
operations = {
    'Power Harrow', 1, 800, 'o';     % Circle for Power Harrow
    'Transport', 801, 1733, 's';     % Square for Transport
    'Fertilizing', 1734, 2933, 'd';  % Diamond for Fertilizing
    'Seeding', 2934, 4000, '^';      % Triangle for Seeding
    'Mowing', 4001, 5000, 's';       % Cross for Mowing
};

% Colors for each operation
colors = [
    [0, 0, 1];    % Blue for Power Harrow
    [0, 1, 0];    % Green for Transport
    [1, 0.5, 0];  % Orange for Fertilizing
    [0.5, 0, 0.5];% Purple for Seeding
    [1, 0, 0]     % Red for Mowing
];

% Create scatter plot
figure;
hold on;
for i = 1:size(operations, 1)
    operation_name = operations{i, 1};
    start_idx = operations{i, 2};
    end_idx = operations{i, 3};
    symbol = operations{i, 4}; % Symbol for the operation
    scatter(speed(start_idx:end_idx), force(start_idx:end_idx), ...
        25, colors(i, :), symbol, 'DisplayName', operation_name);
end

% Define the speed and force ranges
speed_range = linspace(0.1, 40, 100); % Speed range in km/h (avoid 0 to prevent division by zero)
speed_m_s = speed_range / 3.6;        % Convert speed to m/s
force_max = 35;                      % Maximum force in kN

% Power levels in kW
power_levels = [20, 40, 50];
line_styles = {'-', '--', '-.'}; % Line styles for each power level

% Plot power curves
hold on;
for i = 1:length(power_levels)
    P = power_levels(i);
    force_curve = (P * 1000) ./ speed_m_s; % F = P / v (force in N)
    force_curve(force_curve > force_max * 1000) = NaN; % Cap force at 35 kN (convert to N)
    plot(speed_range, force_curve / 1000, 'k', 'LineStyle', line_styles{i}, ...
        'DisplayName', sprintf('%d kW', P)); % Black lines with specified styles
end
hold off;

% Customize plot
xlabel('Speed (km/h)', 'FontSize', 12);
ylabel('Force (kN)', 'FontSize', 12);
legend('show', 'Location', 'best');
grid on;
