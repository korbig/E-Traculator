% List of struct names
DiscHarrow = load('Load_Points\Disc_Harrow_ftm.mat').cycle;
Fertilizing = load('Load_Points\Fertilizer_ftm.mat').cycle;
Seeder = load('Load_Points\Seeder_ftm.mat').cycle;
Mower = load('Load_Points\Mower_ftm.mat').cycle;
Transport = load('Load_Points\Transport_ftm.mat').cycle;
ReferenceCycle = load('Load_Points\ReferenceCycle.mat').cycle;

cycleNames = {'DiscHarrow', 'Fertilizing', 'Seeder', 'Mower', 'Transport', 'ReferenceCycle'};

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


% Create violin plot for speeds
% Initialize a cell array to store speed data for each cycle
speedData = cell(1, length(cycleNames));

% Gather speed data for each cycle
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i}); % Access the struct dynamically
    speedData{i} = cycleData.speed;  % Store speed data
end

% Violin plot that takes into account different lengths of cycles

% Target number of data points for each group
targetLength = 20000;

% Initialize a cell array to store normalized speed data for each cycle
normalizedSpeedData = cell(1, length(cycleNames));

% Normalize the length of each cycle's speed data
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i}); % Access the struct dynamically
    originalData = cycleData.speed;  % Extract original speed data
    nPoints = length(originalData);

    if nPoints >= targetLength
        % Trim to the first 20,000 points if longer
        normalizedSpeedData{i} = originalData(1:targetLength);
    else
        % Repeat the data to reach 20,000 points if shorter
        repeatFactor = ceil(targetLength / nPoints);
        extendedData = repmat(originalData, repeatFactor, 1); % Repeat the data
        normalizedSpeedData{i} = extendedData(1:targetLength); % Trim to 20,000 points
    end
end

% Prepare data for plotting
allSpeeds = cell2mat(normalizedSpeedData'); % Combine normalized speed data
groupLabels = repelem(1:length(cycleNames), targetLength); % Group labels for each cycle

% Calculate average speed for each cycle
averageSpeeds = cellfun(@mean, normalizedSpeedData);

% Create the swarm plot
figure;
swarmchart(groupLabels, allSpeeds, 10, 'filled', 'MarkerFaceAlpha', 0.6);

% Overlay lines for average speed
hold on;
for i = 1:length(cycleNames)
    % Draw a horizontal line at the average speed for each cycle
    line([i - 0.4, i + 0.4], [averageSpeeds(i), averageSpeeds(i)], ...
         'Color', 'black');
end
hold off;

% Customize the plot
xticks(1:length(cycleNames));
xticklabels(cycleNames);
ylabel('Speed (km/h)');
grid on;




% Violin plot that takes into account different lengths of cycles, power

% Target number of data points for each group
targetLength = 20000;

% Initialize a cell array to store normalized speed data for each cycle
normalizedPowerData = cell(1, length(cycleNames));

% Normalize the length of each cycle's speed data
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i}); % Access the struct dynamically
    originalData = cycleData.power;  % Extract original speed data
    nPoints = length(originalData);

    if nPoints >= targetLength
        % Trim to the first 20,000 points if longer
        normalizedPowerData{i} = originalData(1:targetLength);
    else
        % Repeat the data to reach 20,000 points if shorter
        repeatFactor = ceil(targetLength / nPoints);
        extendedData = repmat(originalData, repeatFactor, 1); % Repeat the data
        normalizedPowerData{i} = extendedData(1:targetLength); % Trim to 20,000 points
    end
end

% Prepare data for plotting
allPowers = cell2mat(normalizedPowerData'); % Combine normalized speed data
groupLabels = repelem(1:length(cycleNames), targetLength); % Group labels for each cycle

% Calculate average speed for each cycle
averagePowers = cellfun(@nanmean, normalizedPowerData);

% Create the swarm plot
figure;
swarmchart(groupLabels, allPowers, 10, 'filled', 'MarkerFaceAlpha', 0.6);

% Overlay lines for average speed
hold on;
for i = 1:length(cycleNames)
    % Draw a horizontal line at the average speed for each cycle
    line([i - 0.4, i + 0.4], [averagePowers(i), averagePowers(i)], ...
         'Color', 'black');
end
hold off;

% Customize the plot
xticks(1:length(cycleNames));
xticklabels(cycleNames);
ylabel('Power (kW)');
grid on;




% Violin plot that takes into account different lengths of cycles, PTO power

% Target number of data points for each group
targetLength = 20000;

% Initialize a cell array to store normalized PTO power data for each cycle
normalizedPTOPowerData = cell(1, length(cycleNames));

% Normalize the length of each cycle's PTO power data
for i = 1:length(cycleNames)
    cycleData = eval(cycleNames{i}); % Access the struct dynamically
    originalData = cycleData.PTO_power;  % Extract original PTO power data
    nPoints = length(originalData);

    if nPoints >= targetLength
        % Trim to the first 20,000 points if longer
        normalizedPTOPowerData{i} = originalData(1:targetLength);
    else
        % Repeat the data to reach 20,000 points if shorter
        repeatFactor = ceil(targetLength / nPoints);
        extendedData = repmat(originalData, repeatFactor, 1); % Repeat the data
        normalizedPTOPowerData{i} = extendedData(1:targetLength); % Trim to 20,000 points
    end
end

% Prepare data for plotting
allPTOPowers = cell2mat(normalizedPTOPowerData'); % Combine normalized PTO power data
groupLabels = repelem(1:length(cycleNames), targetLength); % Group labels for each cycle

% Calculate average PTO power for each cycle
averagePTOPowers = cellfun(@nanmean, normalizedPTOPowerData);

% Create the swarm plot
figure;
swarmchart(groupLabels, allPTOPowers, 10, 'filled', 'MarkerFaceAlpha', 0.6);

% Overlay lines for average PTO power
hold on;
for i = 1:length(cycleNames)
    % Draw a horizontal line at the average PTO power for each cycle
    line([i - 0.4, i + 0.4], [averagePTOPowers(i), averagePTOPowers(i)], ...
         'Color', 'black');
end
hold off;

% Customize the plot
xticks(1:length(cycleNames));
xticklabels(cycleNames);
ylabel('PTO Power (kW)');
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
segments = {'Disc Harrow', 'Transport', 'Fertilizing', 'Seeding', 'Mowing'};
segmentIndices = [1, 801, 1734, 2934, 4001, 5000]; 
%Samples 1 to 800: Disc Harrow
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
    plot(time(startIdx:endIdx), speed(startIdx:endIdx), ...
         'Color', colors(i, :), 'DisplayName', segments{i});
end

% Add labels and legend
xlabel('Time (s)');
ylabel('Speed (km/h)');
legend('show', 'Location', 'northeast');
grid on;

hold off;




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

% Data from the Reference Cycle
time = 1:length(ReferenceCycle.speed);

% Variables for PTO and non-PTO
nonPTO_variables = {'speed', 'power', 'traction_power', 'force'};
nonPTO_titles = {'Speed (km/h)', 'Power (kW)', 'Traction Power (kW)', 'Force (kN)'}; 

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
    
    % Convert force from N to kN if the variable is 'force'
    if strcmp(nonPTO_variables{v}, 'force')
        data = data / 1000; % Convert N to kN
    end
    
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
        plot(time(startIdx:endIdx), data(startIdx:endIdx), ...
             'Color', colors(i, :), 'DisplayName', segments{i});
        xlim([0 5000]);
        ylim([0 max(data)]);
    end
    
    % Add labels and titles
    ylabel(nonPTO_titles{v});
    if v == 1
        legend('show', 'Location', 'northeast'); % Show legend only on the first plot
    end
    if v == length(nonPTO_variables)
        xlabel('Time (s)');
    end
        % Set y-axis limit for speed to 40 km/h
    if strcmp(nonPTO_variables{v}, 'speed')
        ylim([0 40]); % Limit speed to 40 km/h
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
        plot(time(startIdx:endIdx), data(startIdx:endIdx), ...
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
force = ReferenceCycle.force/1000; % in kN

% Sample indices for each operation
operations = {
    'Disc Harrow', 1, 800, 'o';     % Circle for Disc Harrow
    'Transport', 801, 1734, 's';     % Square for Transport
    'Fertilizing', 1735, 2933, 'd';  % Diamond for Fertilizing
    'Seeding', 2934, 4000, '^';      % Triangle for Seeding
    'Mowing', 4001, 5000, '+';       % Cross for Mowing
};

%Samples 1 to 800: Disc Harrow
%Samples 801 to 1733: Transport
%Samples 1734 to 2933: Fertilizing
%Samples 2934 to 4000: Seeding
%Samples 4001 to 5000: Mowing



% Colors for each operation
% colors = [
%     [0, 0, 1];    % Blue for Disc Harrow
%     [0, 1, 0];    % Green for Transport
%     [1, 0.5, 0];  % Orange for Fertilizing
%     [0.5, 0, 0.5];% Purple for Seeding
%     [1, 0, 0]     % Red for Mowing
% ];
colors = lines(5); % Standard colors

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

% Define the speed and force ranges for plot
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
    force_curve(force_curve > force_max * 1000) = NaN; % Cap force curves at 35 kN (convert to N)
    plot(speed_range, force_curve / 1000, 'k', 'LineStyle', line_styles{i}, ...
        'DisplayName', sprintf('%d kW', P)); % Black lines with specified styles
end
hold off;

% Customize plot
xlabel('Speed (km/h)', 'FontSize', 11);
ylabel('Force (kN)', 'FontSize', 11);
legend('show', 'Location', 'best');
grid on;


% Calculate the mean PTO power share for Fertilizing
fertilizing_pto_share = nanmean(Fertilizing.PTO_power ./ Fertilizing.power);
fprintf('Fertilizing PTO power share: %.4f\n', fertilizing_pto_share);

% Calculate the mean PTO power share for Mower
mower_pto_share = nanmean(Mower.PTO_power ./ Mower.power);
fprintf('Mower PTO power share: %.4f\n', mower_pto_share);

% Calculate the mean PTO power share for Seeder
seeder_pto_share = nanmean(Seeder.PTO_power ./ Seeder.power);
fprintf('Seeder PTO power share: %.4f\n', seeder_pto_share);