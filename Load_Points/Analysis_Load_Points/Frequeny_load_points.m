clear;
%% 0. Weight cycles
% ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];
 weight = [1/6, 1/6, 1/6, 1/6, 1/6, 1/6];  % even split of operations
% weight = [0.264, 0.226, 0.189, 0, 0.094, 0.226]; % Grain farm
% weight = [0.05, 0.1, 0.3, 0.4, 0.05, 0.1]; % Vineyard % Orchard 
% weight = [0.3, 0.3, 0.05, 0.1, 0.15, 0.1];  % heavy field work
% weight = [0.08, 0.08, 0.6, 0.08, 0.08, 0.08];  % high transport
% weight = [0.05, 0.05, 0.1, 0.275, 0.275, 0.25]; % high PTO
% weight = [1, 0, 0, 0, 0, 0]; %Plow
% weight = [0, 1, 0, 0, 0, 0]; %Cultivator
% weight = [0, 0, 1, 0, 0, 0]; %Transport
% weight = [0, 0, 0, 1, 0, 0]; %Mower
% weight = [0, 0, 0, 0, 1, 0]; %Powerharrow
% weight = [0, 0, 0, 0, 0, 1]; %Seeder



%weight = weight * 6;

%% 1. Load cycles
all_cycles.speed = [];
all_cycles.force = [];
all_cycles.weight = [];
    
% Put speeds and forces of all cycles into one continuous array
%operation = ["Plow", "Cultivator", "Transport", "Mower", "PowerHarrow", "Seeder"];

%only 4 operations, for paper!
operation = ["Transport", "Mower", "PowerHarrow", "Seeder"];

for cyc = 1:length(operation)  
    [cycle] = load_cycle(operation(cyc));
    all_cycles.speed = [all_cycles.speed, cycle.speed'];
    all_cycles.force = [all_cycles.force, cycle.force'];
    all_cycles.weight = [all_cycles.weight, ones(1, length(cycle.speed)) * weight(cyc)];
end

%% 2. Determine load point map
% Define grid for load points in speed-force-plane
x_length = 30;
y_length = 30;
%v = linspace(0,37.5, x_length);
v = linspace(0,30, x_length);
F = linspace(0, 35000, y_length);
frq = zeros(y_length,x_length);
% Determine frequency of each load points in map for all cycles
for i = 1:length(all_cycles.speed)
    [~, i_v] = min(abs(v - all_cycles.speed(i)));
    [~, i_F] = min(abs(F - all_cycles.force(i)));
    frq(i_F, i_v) = frq(i_F, i_v) + 1 * all_cycles.weight(i); 
end

%% 3. Clean map
% Load point v = 0 km/h and F = 0 N has an extremly high frequency (but the 
% technical relevance of this load point is low). This frequency is set to
% the same value as the load-point with the highest frequency. 
frq(1,1) = 0;
frq_max = max(max(frq));
frq(1,1) = frq_max;
X=frq;

%% Prepare map for heatmap plot

%%% Automatic Classification with Logarithm
frq_new = log(frq);
frq_new(frq_new == -Inf) = 0;
frq_new(frq_new < 0) = 0;
frq_max = max(max(frq_new));

%%% Manual Classification 
% for i = 1:y_length
%    for j = 1:x_length
% %     [~,k] = min(abs(bins - frq(i,j)));
% %     frq(i,j) = k-1;
%         if frq(i,j) < 1         % 0
%             frq(i,j) = 0; 
%         else if frq(i,j) < 5   % 1 - 4 (4)
%             frq(i,j) = 1;
%         else if frq(i,j) < 16   % 5 - 15 (11)
%             frq(i,j) = 2;
%         else if frq(i,j) < 31   % 16 - 30 (15)
%             frq(i,j) = 3;
%         else if frq(i,j) < 63   % 31 - 62 (32)
%             frq(i,j) = 4;
%         else if frq(i,j) < 105   % 63 - 104 (42)
%             frq(i,j) = 5;
%         else if frq(i,j) > 104  % 105 - end  
%             frq(i,j) = 6;
%             end
%             end
%             end
%             end
%             end
%             end
%         end
%    end
% end

tau = 1.41/1.81;  % tire size ratio, based on Fendt 718 Vario: 1.81 m (rear), 1.41 m (front)
tire_diam_r = 1.5;  % in m.   
tire_diam_f = tau * tire_diam_r; % in m. 
split_r_f = 0.6582;
T_r = split_r_f * F/2 * tire_diam_r/2;
T_f = (1-split_r_f) * F/2 * tire_diam_f/2;

figure
contourf(v, F/1000, frq_new)
%contourf(v, T_r, frq_new)
%colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'Not required','low','medium low','medium','medium high','high', 'full'})
%colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'0 %','< 1 %','1 - 3 %','3 - 5 %','5 - 12 %','12 - 20 %', '> 20 %'})
colorbar('Ticks',[0,frq_max/2,frq_max-0.13], 'TickLabels',{'low','medium','high'},'Location','southoutside')
colormap(jet)
xlabel('Tractor speed in km/h')
ylabel('Force in kN')
%ylabel('Tire torque in Nm')
%xlim([0 37.5])
%xticks([0 12.5 25 37.5 50]);
%ylim([0 9000])
%title('Requirement of load points at wheel-hub for high PTO share')


% figure
% contourf(v, F/1000, frq)
% colorbar('Ticks',[0,1,2,3,4,5,6], 'TickLabels',{'Not required','low','medium low','medium','medium high','high', 'full'})
% hold on
% scatter(all_cycles.speed, all_cycles.force/1000, 'k')
% xlabel('Speed [km/h]')
% ylabel('Pull force [kN]')
% title('Requirement of load points at wheel-hub with implement load points')


%% Lukas
%% Plot load points in PSM efficiency Map (Lajunen AgriRobot)
% load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Motor_Models\Machine_Base_Maps\PSM Lajunen\LajunenAgriRobot_effmap_nur_gueltige_Werte.mat')
% 
% 
% tire_circumference_r=tire_diam_r*pi;
% RPM_wheel=(40/(tire_circumference_r/1000))/60;
% w_effmap=w_effmap/(2*pi)*60; %wMotor in RPM
% %i_drivetrain=max(w_effmap)/RPM_wheel;
% i_drivetrain=40;
% w_effmap=w_effmap/i_drivetrain; %wMotor after Drivetrain in RPM
% w_effmap=w_effmap*(tire_circumference_r/1000)*60;
% T_effmap=T_effmap*i_drivetrain; %TMotor in NM
% T_effmap=T_effmap*5; %set Motor Power to 60 kW
% F_effmap=T_effmap/(tire_diam_r/2);
% contourf(w_effmap, F_effmap, eff_effmap);
% hold on
% scatter(all_cycles.speed, all_cycles.force)
% xlabel 'Speed (km/h)'
% ylabel 'Force (N)'


%% Plot all Cycles for Comparison
%% 1. Load cycles
all_cycles = struct();

for cyc = 1:length(operation)
    [cycle] = load_cycle(operation(cyc));
    all_cycles(cyc).speed = cycle.speed';
    all_cycles(cyc).force = cycle.force';
    all_cycles(cyc).weight = ones(1, length(cycle.speed)) * weight(cyc) * 6;
end

%% 2. Determine load point maps
% Define grid for load points in speed-force-plane
x_length = 30;
y_length = 30;
v = linspace(0, 30, x_length);
F = linspace(0, 35000, y_length);

% Initialize frequency maps for each operation
frq_all = zeros(y_length, x_length, length(operation));

for cyc = 1:length(operation)
    for i = 1:length(all_cycles(cyc).speed)
        [~, i_v] = min(abs(v - all_cycles(cyc).speed(i)));
        [~, i_F] = min(abs(F - all_cycles(cyc).force(i)));
        frq_all(i_F, i_v, cyc) = frq_all(i_F, i_v, cyc) + 1 * all_cycles(cyc).weight(i);
    end
end

%% 3. Clean and Prepare maps for heatmap plot
frq_new_all = zeros(y_length, x_length, length(operation));

for cyc = 1:length(operation)
    frq = frq_all(:, :, cyc);
    
    % Set the load point v = 0 km/h and F = 0 N to the max load point frequency
    frq(1,1) = 0;
    frq_max = max(max(frq));
    if frq_max > 0
        frq(1,1) = frq_max;
    end
    
    % Apply logarithmic scale
    frq_new = log(frq);
    frq_new(frq_new == -Inf) = 0;
    frq_new(frq_new < 0) = 0;
    
    frq_new_all(:, :, cyc) = frq_new;
end

%% 4. Plot the heatmaps for comparison
% Determine the global maximum for all operations
% global_frq_max = max(frq_new_all(:));
% 
% figure;
% for cyc = 1:length(operation)
%     subplot(2, 3, cyc);
%     
%     contourf(v, F / 1000, frq_new_all(:, :, cyc));
%     colormap(jet);
%     
%     % Calculate the maximum value for the current operation
%     local_frq_max = max(max(frq_new_all(:, :, cyc)));
%     
%     % Set the colorbar with 'low' and 'high' labels at the ends
%     c = colorbar('Location', 'southoutside');
%     
%     % Manually set the colorbar limits and labels
%     c.Limits = [0, local_frq_max];
%     c.Ticks = [0, local_frq_max];
%     c.TickLabels = {'low', 'high'};
%     
%     title(operation(cyc));
%     xlabel('Tractor speed in km/h');
%     ylabel('Force in kN');
% end



%% 4. Plot the heatmaps with speed histograms above and force histograms to the right
figure('Position', [100, 100, 1300, 800]); % Keep the figure size at 1300x800

% Set the number of rows and columns for the grid layout
nRows = 2; % Two rows: speed histograms (1st), heatmaps (2nd)
nCols = length(operation); % One column for each cycle

% Define the subplot grid layout for the speed histogram and heatmap
heatmap_width = 0.6; % Reduce width of heatmaps slightly
hist_height = 0.2; % Reduce height ratio of speed histograms
left_margin = 0.02; % Small left margin
top_margin = 0.05;  % Small top margin to add space between the top window and plots

% Set the number of bins to match the resolution of 1 bin per km/h and 1 bin per kN
speed_bin_edges = 0:1:30;  % Bins for speed (one bin per km/h from 0 to 30)
force_bin_edges = 0:1:35;  % Bins for force (one bin per kN from 0 to 35 kN)

for cyc = 1:length(operation)
    %% 1. Plot the speed histogram (above the heatmap)
    ax1 = subplot('Position', [left_margin + (cyc-1)/nCols, 0.8 - top_margin, heatmap_width/nCols, hist_height]); % Add top_margin to vertical position
    histogram(all_cycles(cyc).speed, 'BinEdges', speed_bin_edges, 'Normalization', 'pdf', 'FaceColor', 'b'); 
    xlim([0 30]); % Match x-axis range with heatmap's speed axis
    ax1.XTick = [];
    ax1.YTick = []; % Remove the Y-axis ticks for the speed histogram

    %% 2. Plot the heatmap (below the speed histogram)
    ax2 = subplot('Position', [left_margin + (cyc-1)/nCols, 0.3 - top_margin, heatmap_width/nCols, 0.5]); % Add top_margin to vertical position
    contourf(v, F / 1000, frq_new_all(:, :, cyc));
    colormap(jet);
    
    local_frq_max = max(max(frq_new_all(:, :, cyc)));
    
    % Add white titles and move them lower
    title(operation(cyc), 'Position', [15, -7, 0], 'FontSize', 12, 'FontWeight', 'bold' ); % Adjust the position
    
    xlabel('Tractor speed in km/h');
    ylabel('Force in kN');
    
    %% 3. Plot the force histogram (to the right of the heatmap)
    ax3 = subplot('Position', [left_margin + ((cyc-1)/nCols + heatmap_width/nCols), 0.3 - top_margin, 0.15/nCols, 0.5]); % Adjust histogram width and vertical position
    histogram(all_cycles(cyc).force / 1000, 'BinEdges', force_bin_edges, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
    ylim([0 35]); % Ensure the force histogram's y-axis aligns with the heatmap's y-axis
    ax3.YTick = []; % Remove the Y-axis ticks for the force histogram
    ax3.XTick = []; % Remove the X-axis ticks for the force histogram
end

%% 4. Add the colorbar below the entire figure
c = colorbar('Location', 'southoutside');
set(c, 'Position', [0.1, 0.1, 0.8, 0.03]); % Adjust colorbar's position below the figure
c.Ticks = [0, 1];  % Set the ticks at the extremes (0 and 1)
c.TickLabels = {'low', 'high'}; % Custom labels 'low' and 'high' at the ends

%% Improved plot for paper

%% 1. Combine the speed, force, and weight data for all cycles 
combined_speed = [];
combined_force = [];
combined_weight = [];

for cyc = 1:length(operation)
    combined_speed = [combined_speed, all_cycles(cyc).speed];
    combined_force = [combined_force, all_cycles(cyc).force];
    combined_weight = [combined_weight, all_cycles(cyc).weight];
end

%% 2. Determine the load point map for the combined data 
frq_combined = zeros(y_length, x_length);

for i = 1:length(combined_speed)
    [~, i_v] = min(abs(v - combined_speed(i)));
    [~, i_F] = min(abs(F - combined_force(i)));
    frq_combined(i_F, i_v) = frq_combined(i_F, i_v) + 1 * combined_weight(i);
end

%% 3. Clean and prepare the map for the heatmap plot 
frq_combined(1,1) = 0;
frq_max_combined = max(max(frq_combined));
if frq_max_combined > 0
    frq_combined(1,1) = frq_max_combined;
end

% Apply logarithmic scale
frq_combined_log = log(frq_combined);
frq_combined_log(frq_combined_log == -Inf) = 0;
frq_combined_log(frq_combined_log < 0) = 0;

%% 4. Plot the combined heatmap and histograms next to the Mower and Seeder heatmaps
figure('Position', [100, 100, 1800, 900]);  % Increase figure size (width: 1800px, height: 900px)

% Layout parameters
hist_height = 0.15;  % Reduce histogram height slightly
heatmap_width = 0.25;  % Reduce width of each heatmap
left_margin = 0.05;  % Increase left margin
bottom_margin = 0.2;  % Adjust bottom margin for more space

%% 5. Plot the combined heatmap with histograms

% Speed histogram for combined data
subplot('Position', [left_margin, 0.8, heatmap_width, hist_height]);
histogram(combined_speed, 'BinEdges', speed_bin_edges, 'Normalization', 'pdf', 'FaceColor', 'b');
xlim([0 30]);
set(gca, 'XTick', [], 'YTick', []);

% Combined heatmap
subplot('Position', [left_margin, bottom_margin, heatmap_width, 0.6]);
contourf(v, F / 1000, frq_combined_log);
colormap(jet);
xlabel('Tractor speed in km/h');
ylabel('Force in kN');
title('Combined Load Point Map for All Cycles');

% Force histogram for combined data
subplot('Position', [left_margin + heatmap_width, bottom_margin, 0.04, 0.6]);
histogram(combined_force / 1000, 'BinEdges', force_bin_edges, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
ylim([0 35]);
set(gca, 'YTick', [], 'XTick', []);

%% 6. Plot the Mower heatmap with histograms

% Mower cycle index
mower_idx = find(strcmp(operation, 'Mower'));

% Speed histogram for Mower
subplot('Position', [left_margin + heatmap_width + 0.07, 0.8, heatmap_width, hist_height]);  % Adjust position
histogram(all_cycles(mower_idx).speed, 'BinEdges', speed_bin_edges, 'Normalization', 'pdf', 'FaceColor', 'b');
xlim([0 30]);
set(gca, 'XTick', [], 'YTick', []);

% Mower heatmap
subplot('Position', [left_margin + heatmap_width + 0.07, bottom_margin, heatmap_width, 0.6]);  % Adjust position
contourf(v, F / 1000, frq_new_all(:, :, mower_idx));
colormap(jet);
xlabel('Tractor speed in km/h');
ylabel('Force in kN');
title('Mower Load Point Map');

% Force histogram for Mower
subplot('Position', [left_margin + 2*heatmap_width + 0.07, bottom_margin, 0.04, 0.6]);  % Adjust position
histogram(all_cycles(mower_idx).force / 1000, 'BinEdges', force_bin_edges, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
ylim([0 35]);
set(gca, 'YTick', [], 'XTick', []);

%% 7. Plot the Seeder heatmap with histograms

% Seeder cycle index
seeder_idx = find(strcmp(operation, 'Seeder'));

% Speed histogram for Seeder
subplot('Position', [left_margin + 2*heatmap_width + 0.14, 0.8, heatmap_width, hist_height]);  % Adjust position
histogram(all_cycles(seeder_idx).speed, 'BinEdges', speed_bin_edges, 'Normalization', 'pdf', 'FaceColor', 'b');
xlim([0 30]);
set(gca, 'XTick', [], 'YTick', []);

% Seeder heatmap
subplot('Position', [left_margin + 2*heatmap_width + 0.14, bottom_margin, heatmap_width, 0.6]);  % Adjust position
contourf(v, F / 1000, frq_new_all(:, :, seeder_idx));
colormap(jet);
xlabel('Tractor speed in km/h');
ylabel('Force in kN');
title('Seeder Load Point Map');

% Force histogram for Seeder
subplot('Position', [left_margin + 3*heatmap_width + 0.14, bottom_margin, 0.04, 0.6]);  % Adjust position
histogram(all_cycles(seeder_idx).force / 1000, 'BinEdges', force_bin_edges, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
ylim([0 35]);
set(gca, 'YTick', [], 'XTick', []);

%% 8. Add a single colorbar below the figure
c = colorbar('Location', 'southoutside');
set(c, 'Position', [0.2, 0.05, 0.6, 0.03]);  % Adjust colorbar position
c.Ticks = [0, 1];  % Set colorbar ticks
c.TickLabels = {'low', 'high'};  % Custom labels


