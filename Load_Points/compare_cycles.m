% This script compares the load points of the analyzed cycles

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
time = (1:length(ReferenceCycle.speed))/10;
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
time = (1:length(ReferenceCycle.speed))/10; % measured in 0.1s steps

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
        xlim([0 500]);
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
        xlim([0 500]);
    end
    
    % Add labels and titles
    % Add labels and titles
    ylabel(PTO_titles{v});
    
    % Adjust ylabel position for alignment
    ylab = ylabel(PTO_titles{v});

    set(ylab, 'Units', 'Normalized', 'Position', [-0.1, 0.5, 0]);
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
force_max = 20;                      % Maximum force in kN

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

%% Histogram of power in Reference working cycle
figure
% Define the number of bins for the histogram
numBins = 100; % Adjust the number of bins as needed

% Compute the bin edges and counts
[counts, edges] = histcounts(ReferenceCycle.power, numBins);

% Calculate the bin centers for the x-axis
binCenters = edges(1:end-1) + diff(edges)/2;

% Plot the histogram as a line
plot(binCenters *2, counts/length(ReferenceCycle.power)); % Power in %
xlabel('Percentage Engine Power (%)');
xlim([-10 100])
ylabel('Probability Density');
grid on;



%% Histogram of speed in Reference working cycle
figure;

% Define the number of bins for the histogram
numBins = 50; % Adjust the number of bins as needed

% Compute the bin edges and counts
[counts, edges] = histcounts(ReferenceCycle.speed, numBins);

% Calculate the bin centers for the x-axis
binCenters = edges(1:end-1) + diff(edges)/2;

% Calculate the bin width
binWidth = diff(edges(1:2)); % Assumes uniform bin widths

% Normalize the counts to get probability density
probabilityDensity = counts / (length(ReferenceCycle.speed) * binWidth);

% Plot the histogram as a line
plot(binCenters, probabilityDensity*100); % in Percent
xlabel('Speed (km/h)');
xlim([-0.1 50.1])
ylabel('Weight (%)');
grid on;
percentage_4_12 = sum(ReferenceCycle.speed >= 4 & ReferenceCycle.speed <= 12) / length(ReferenceCycle.speed) * 100;

%% Load point distribution
SeederEttl = load_cycle('Seeder');

% Define the operations to process
operations = {'SeederEttl', 'Seeder', 'Mower', 'Fertilizing', 'Transport', 'DiscHarrow'};

ReferenceCycle_Seeding = load("ReferenceCycle_Seeding.mat").cycle;
ReferenceCycle_Mowing = load("ReferenceCycle_Mowing.mat").cycle;
ReferenceCycle_Fertilizing = load("ReferenceCycle_Fertilizing.mat").cycle;
ReferenceCycle_Transport = load("ReferenceCycle_Transport.mat").cycle;
ReferenceCycle_DiscHarrow = load("ReferenceCycle_DiscHarrow.mat").cycle;

operations = {'ReferenceCycle_Seeding', 'ReferenceCycle_Mowing', 'ReferenceCycle_Fertilizing', 'ReferenceCycle_Transport', 'ReferenceCycle_DiscHarrow'};

% Define bin edges for histograms
speed_bin_edges = 0:1:40;  % Bins for speed (one bin per km/h from 0 to 40)
force_bin_edges = 0:1:25;  % Bins for force (one bin per kN from 0 to 25)

% Define layout parameters
heatmap_width = 0.6; % Width of the heatmap
heatmap_height = 0.5; % Height of the heatmap (reduced to make space for colorbar)
speed_hist_height = 0.15; % Height of the speed histogram
force_hist_width = 0.1; % Width of the force histogram (reduced to fit better)
left_margin = 0.1; % Left margin for the heatmap and histograms
bottom_margin = 0.34; % Bottom margin for the heatmap and histograms (increased for colorbar)
colorbar_height = 0.03; % Height of colorbar

% Loop through each operation
for op = 1:length(operations)
    % Extract the current operation's speed and force data
    operation_name = operations{op};
    operation_speed = eval([operation_name '.speed']); % Speed in km/h
    operation_force = eval([operation_name '.force']); % Force in N

    % Convert force to kN for better readability
    operation_force_kN = operation_force / 1000;

    % Create a figure for the current operation
    figure('Units', 'centimeters', 'Position', [2, 2, 12, 8]);

    % Plot the speed histogram (above the heatmap)
    ax1 = subplot('Position', [left_margin, bottom_margin + heatmap_height, heatmap_width, speed_hist_height]);
    histogram(operation_speed, 'BinEdges', speed_bin_edges, 'Normalization', 'pdf', 'FaceColor', 'b');
    xlim([0 40]);
    ax1.XTick = []; % Remove x-axis ticks for the speed histogram
    ax1.YTick = []; % Remove y-axis ticks for the speed histogram
    set(ax1, 'FontSize', 11); % Set font size to 9 pt

    % Plot the heatmap (center)
    ax2 = subplot('Position', [left_margin, bottom_margin, heatmap_width, heatmap_height]);

    % Define grid for load points in speed-force-plane
    x_length = 40; % Number of speed bins
    y_length = 25; % Number of force bins
    v = linspace(0, 40, x_length); % Speed range (0 to 40 km/h)
    F = linspace(0, 25000, y_length); % Force range (0 to 25000 N)

    % Initialize frequency map
    frq_combined = zeros(y_length, x_length);

    % Populate the frequency map
    for i = 1:length(operation_speed)
        [~, i_v] = min(abs(v - operation_speed(i))); % Find closest speed bin
        [~, i_F] = min(abs(F - operation_force(i))); % Find closest force bin
        frq_combined(i_F, i_v) = frq_combined(i_F, i_v) + 1; % Increment frequency
    end

    % Apply logarithmic scale to the frequency map
    frq_combined_log = log(frq_combined + 1); % Add 1 to avoid log(0)
    frq_combined_log(frq_combined_log == -Inf) = 0;

    % Plot the heatmap
    contourf(v, F / 1000, frq_combined_log);
    colormap(jet);
    xlabel('Speed (km/h)', 'FontSize', 11);
    ylabel('Force (kN)', 'FontSize', 11);
    title(operation_name, 'FontSize', 11);
    set(ax2, 'FontSize', 11);

    % Plot the force histogram (to the right of the heatmap)
    ax3 = subplot('Position', [left_margin + heatmap_width, bottom_margin, force_hist_width, heatmap_height]);
    histogram(operation_force_kN, 'BinEdges', force_bin_edges, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
    ylim([0 25]); % Adjusted to match the force bin edges
    ax3.YTick = []; % Remove y-axis ticks for the force histogram
    ax3.XTick = []; % Remove x-axis ticks for the force histogram
    set(ax3, 'FontSize', 11);

    % Add a horizontal colorbar below the heatmap
    c = colorbar('Location', 'southoutside');
    set(c, 'Position', [left_margin, bottom_margin - colorbar_height - 0.17, heatmap_width, colorbar_height]);
    c.Ticks = [0, 0.5, 1]; % Set ticks at low, medium, and high
    c.TickLabels = {'low', 'medium', 'high'}; % Custom labels
    set(c, 'FontSize', 11);
end

%% Violin plot of FTM and Ettl Seeder data

% Define the target length for normalization
targetLength = 20000;

% Initialize a cell array to store normalized power data for each cycle
normalizedPowerData = cell(1, 2);

% Extract and normalize the power data for Seeder
cycleData = Seeder; % Access the Seeder struct
originalData = cycleData.power;  % Extract original power data
nPoints = length(originalData);

if nPoints >= targetLength
    % Trim to the first 20,000 points if longer
    normalizedPowerData{1} = originalData(1:targetLength);
else
    % Repeat the data to reach 20,000 points if shorter
    repeatFactor = ceil(targetLength / nPoints);
    extendedData = repmat(originalData, repeatFactor, 1); % Repeat the data
    normalizedPowerData{1} = extendedData(1:targetLength); % Trim to 20,000 points
end

% Extract and normalize the power data for SeederEttl
cycleData = SeederEttl; % Access the SeederEttl struct
originalData = cycleData.power;  % Extract original power data
nPoints = length(originalData);

if nPoints >= targetLength
    % Trim to the first 20,000 points if longer
    normalizedPowerData{2} = originalData(1:targetLength);
else
    % Repeat the data to reach 20,000 points if shorter
    repeatFactor = ceil(targetLength / nPoints);
    extendedData = repmat(originalData, repeatFactor, 1); % Repeat the data
    normalizedPowerData{2} = extendedData(1:targetLength); % Trim to 20,000 points
end

% Prepare data for plotting
allPowers = cell2mat(normalizedPowerData'); % Combine normalized power data
groupLabels = repelem(1:2, targetLength); % Group labels for each cycle

% Calculate average power for each cycle
averagePowers = cellfun(@nanmean, normalizedPowerData);

% Create the swarm plot
figure;
swarmchart(groupLabels, allPowers, 10, 'filled', 'MarkerFaceAlpha', 0.6);

% Overlay lines for average power
hold on;
for i = 1:2
    % Draw a horizontal line at the average power for each cycle
    line([i - 0.4, i + 0.4], [averagePowers(i), averagePowers(i)], ...
         'Color', 'black');
end
hold off;

% Customize the plot
xticks(1:2);
xticklabels({'Seeder (FTM data)', 'Seeder (Ettl et al. data)'});
ylabel('Power (kW)');
ylim([0 50])
grid on;


%% Create histogram comparison
% Define bin edges based on the combined range of both datasets
minPower = min([normalizedPowerData{1}; normalizedPowerData{2}]);
maxPower = max([normalizedPowerData{1}; normalizedPowerData{2}]);
numBins = 50; % Define the number of bins
binEdges = linspace(minPower, maxPower, numBins + 1); % Create uniform bin edges

% Create a figure with two subplots for histograms
figure;

% Histogram for Seeder (FTM data)
subplot(1,2,1);
histogram(normalizedPowerData{1}, binEdges, 'FaceColor', 'b', 'Normalization', 'probability');
xlabel('Power (kW)');
ylabel('Probability');
title('Seeder (FTM data)');
grid on;
xlim([minPower, maxPower+0.5]); % Set the same x-axis limits
ylim([0, 0.5]); % Adjust as needed for visibility

% Histogram for SeederEttl (Ettl et al. data)
subplot(1,2,2);
histogram(normalizedPowerData{2}, binEdges, 'FaceColor', 'r', 'Normalization', 'probability');
xlabel('Power (kW)');
ylabel('Probability');
title('Seeder (Ettl et al. data)');
grid on;
xlim([minPower, maxPower+0.5]); % Keep x-axis limits the same
ylim([0, 0.5]); % Ensure the y-axis is also the same


