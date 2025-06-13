% This script compares the load points of the analyzed cycles
clear
%% plot settings
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 20]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
%% Plot
% List of struct names
DiscHarrow = load('Load_Points/Disc_Harrow_ftm.mat').cycle;
Fertilizing = load('Load_Points/Fertilizer_ftm.mat').cycle;
Seeder = load('Load_Points/Seeder_ftm.mat').cycle;
Mower = load('Load_Points/Mower_ftm.mat').cycle;
Transport = load('Load_Points/Transport_ftm.mat').cycle;
ReferenceCycle = load('Load_Points/ReferenceCycle.mat').cycle;

cycleNames = {'DiscHarrow', 'Fertilizing', 'Seeder', 'Mower', 'Transport', 'ReferenceCycle'};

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



%% Divided in PTO and Traction power

% Data from the Reference Cycle
time = (1:length(ReferenceCycle.speed))/10; % measured in 0.1s steps

% Variables for PTO and non-PTO
nonPTO_variables = {'speed', 'altitude_m', 'rear_hitch_working_numeric', 'RearDraft_N'};
nonPTO_titles = {'Speed in km/h', 'Altitude in m', 'Working status', 'Rear draft in N'}; 
% 
PTO_variables = {'PTO_speed', 'PTO_power', 'PTO_torque'};
PTO_titles = {'PTO Speed (rpm)', 'PTO Power (kW)', 'PTO Torque (Nm)'};
% 
% % Create a figure for non-PTO variables
figure;

% Define colors for each segment
colors = hex2rgb({akz_orange,sek_grey_middle,'#7030A0',akz_green,prim_blue});
% 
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
    if strcmp(nonPTO_variables{v}, 'RearDraft_N')
        ylim([-25000 35000]); % Limit speed to 40 km/h
    end
    if strcmp(nonPTO_variables{v}, 'altitude_m')
        ylim([450 600]); % Limit speed to 40 km/h
    end
    if strcmp(nonPTO_variables{v}, 'rear_hitch_working_numeric')
        ylim([-0.1 1.1]); % Limit speed to 40 km/h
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
        ylim([0 50]); % Limit speed to 40 km/h
    end
    grid on; box on;
    hold off;
end


exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250512_LDS_input.pdf', 'ContentType', 'vector','Resolution', 300)

