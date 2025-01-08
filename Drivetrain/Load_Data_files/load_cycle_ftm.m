function [cycle] = load_cycle_ftm(operation)
%% Information
% This function loads FTM implement cycles from .mat files into the MATLAB Workspace.
% It computes various tractor parameters such as power, slip, and gradient.
% The data is used for analyzing tractor performance during specific operations.

% Constants
m = 7500; % Mass of Tractor and implement (kg)
g = 9.81; % Gravitational constant (m/s^2)
eff_pto = 0.95;  % values derived from tractor power balance in Renius p. 139
eff_transmission = 0.85; % values derived from tractor power balance in Renius p. 139 
P_target = 50; % this is the power value that the cycle is scaled to
P_max = 81; % 81 kW for Fendt 211, 112 kW for Fendt 314


% Load raw data
Task = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Zyklen_FTM_raw\314_Saekombination.mat');  


% Dynamically get the table name from the struct
tableName = fieldnames(Task);
if isempty(tableName)
    error('The loaded struct is empty or does not contain any fields.');
end
tableName = tableName{1}; 

% Access the table dynamically
data = Task.(tableName);

% Extract variables from the table

% Dynamically find the column index for "EngSpeed"
colIndex_EngSpeed = find(strcmp(data.Properties.VariableNames, 'EngSpeed_RPM'));
%colIndex_EngSpeed = find(strcmp(data.Properties.VariableNames, 'EngSpeed'));
if isempty(colIndex_EngSpeed)
    error('The column "EngSpeed_RPM" was not found in the table.');
end
% Extract the data from the identified column
n = data{:, colIndex_EngSpeed}; % Engine speed (RPM)

% Dynamically find the column index for "ActualEngPercentTorque"
colIndex_ActualEngPercentTorque = find(strcmp(data.Properties.VariableNames, 'ActualEngPercentTorque_'));
%colIndex_ActualEngPercentTorque = find(strcmp(data.Properties.VariableNames, 'ActualEngPercentTorque'));
if isempty(colIndex_ActualEngPercentTorque)
    error('The column "ActualEngPercentTorque_" was not found in the table.');
end
% Extract the data for "ActualEngPercentTorque"
T_percent = data{:, colIndex_ActualEngPercentTorque}; % Engine actual percent torque

% Dynamically find the column index for "EngReferenceTorque"
colIndex_EngReferenceTorque = find(strcmp(data.Properties.VariableNames, 'EngReferenceTorque_Nm'));
%colIndex_EngReferenceTorque = find(strcmp(data.Properties.VariableNames, 'EngReferenceTorque'));
if isempty(colIndex_EngReferenceTorque)
    error('The column "EngReferenceTorque_Nm" was not found in the table.');
end
% Extract the data for "EngReferenceTorque"
T_ref = data{:, colIndex_EngReferenceTorque}; % Engine reference (maximum) torque (Nm)

% Calculate actual engine torque (Nm)
T = T_ref .* T_percent ./ 100;

% Load tractor speed over ground (m/s)
colIndex_SpeedOverGround = find(strcmp(data.Properties.VariableNames, 'SpeedOverGround_ms'));
speedOverGround = data{:, colIndex_SpeedOverGround};
cycle.speed = speedOverGround .* 3.6; % Convert speed to km/h

% Calculate engine power (kW)
P = (T .* n .* (2 * pi) / (60 * 1000)); % Power (kW)
cycle.power = P;

% Load additional parameters

colIndex_WheelBasedSpeed = find(strcmp(data.Properties.VariableNames, 'FrontAxleSpeed_kmh'));
%colIndex_WheelBasedSpeed = find(strcmp(data.Properties.VariableNames, 'WheelBasedVehicleSpeed'));
if isempty(colIndex_WheelBasedSpeed)
    error('The column "WheelBasedVehicleSpeed_kmh" was not found in the table.');
end
% Extract the data from the identified column
wheel_based_speed = data{:, colIndex_WheelBasedSpeed} ./ 3.6; % Convert to m/s

colIndex_PTOSpeed = find(strcmp(data.Properties.VariableNames, 'RearPTOOutputShaftSpeed_RPM'));
%PTO_speed = data{:, colIndex_PTOSpeed} ./ 8; % PTO speed (RPM) %if PTO
%speed is wrong by factor 8
PTO_speed = data{:, colIndex_PTOSpeed};
%PTO_speed = 1000 * zeros(height(data), 1); % manually, for transport
%PTO_speed = 1000 * ones(height(data), 1); %manually, if no data available

RearHitchPosition = data{:, 33};
RearDraft = data{:, 36};
distance = data{:, 40}; % Distance (m)
%status = data{:, 54}; % Status (categorical: working/turning)

colIndex_alt = find(strcmp(data.Properties.VariableNames, 'Altitude_y'));
if isempty(colIndex_alt)
    error('The column "Altitude_y" was not found in the table.');
end
alt = data{:, colIndex_alt}; % Altitude (m)


% Set PTO speed to 0 where Rear Hitch Position exceeds 40%, because PTO
% speed stays at a constant (wrong) value at these phases, only for seeder
% cycle
%PTO_speed(RearHitchPosition > 40) = 0;
cycle.PTO_speed = PTO_speed;

% Calculate implement pulling power (kW)
power_RearHitch = -RearDraft .* speedOverGround / 1000; 
power_RearHitch(power_RearHitch < 0) = 0; % Negative pulling power is not valid

% Calculate slip (percentage)
s = ((wheel_based_speed - speedOverGround) ./ wheel_based_speed) * 100;
s(s < -10) = NaN; % Filter out unrealistic values
s(s > 50) = NaN; % Set slip > 50% to NaN

% Calculate Gradient/Slope of terrain
deltaY = diff(alt); % Change in altitude
deltaX = diff(distance); % Change in distance
gradientPercent = (deltaY ./ deltaX) * 100; % Gradient in percentage
gradientPercent(gradientPercent > 30) = NaN; % Remove unrealistic gradients
gradientPercent(gradientPercent < -30) = NaN;
gradientPercent = [gradientPercent; NaN]; % Match data length with input

% Calculate the angle of the slope (theta) in radians
theta = atan(gradientPercent / 100);

% Calculate forces and tractive efficiency
F_weight = m * g * cos(theta); % Vertical tire load (N)
kappa = 2.205 * 10^-6 .* s.^3 - 4.206 * 10^-4 .* s.^2 + 0.02591 .* s + 0.005; % Renius model for loamy sand (moist)
Bn = 20; % Values of Bn (soft–firm) are about 15–40, see Renius p. 31
 
rho = (1/Bn)+0.5*(s/100)/(sqrt(Bn)) + 0.04; % Rolling resistance coefficient, from Renius p. 31
F_tractive_kappa = kappa .* F_weight; % Tractive force (N)
F_roll_resistance = rho .* F_weight; % Rolling resistance force (N)

% Calculate traction power (kW)
P_Traction = (F_tractive_kappa + F_roll_resistance) .* wheel_based_speed / 1000;

% Calculate PTO power
P_aux = 5; % Auxiliary power (kW)
P_PTO = (P - P_Traction / 0.9 - P_aux) * 0.93; % PTO Power (kW)
P_PTO(P_PTO < 0) = 0; % Remove negative PTO power values
P_PTO(power_RearHitch < 0) = 0; % No PTO power when no pulling power

cycle.PTO_power = P_PTO;

% calculate PTO torque
for i = 1:length(cycle.PTO_power)
    if i > length(PTO_speed)
        break; % Prevents accessing out-of-bound indices
    end
    if PTO_speed(i) > 0
        cycle.PTO_torque(i) = P_PTO(i) * 60 * 1000 / (2 * pi * PTO_speed(i));
    else
        cycle.PTO_torque(i) = 0;
    end
end

cycle.PTO_torque = cycle.PTO_torque(:);

cycle.traction_power = P_Traction;
cycle.force = (cycle.power - cycle.PTO_power) .*eff_transmission/eff_pto .* 3.6 * 1000 ./ cycle.speed;  % Calculate Pull force: The power which is not needed for PTO goes into pull force

% Cleaning of force values
max_force = 36824;  % Maximum transmittable tire force based on Fendt 314

% Cut off values that are higher as maximum traction force of tractor
for j = 1 : length(cycle.force)
    if cycle.force(j) > max_force
        cycle.force(j) = max_force;
    end
    if cycle.force(j) < 0
        cycle.force(j) = 0;
    end
end
cycle.force(isnan(cycle.force)) = 0;



% Plot the PTO Power
figure
plot(P_PTO); % Plot PTO power
grid on; % Add grid for better readability
xlabel('Time Index'); % X-axis label
ylabel('PTO Power (kW)'); % Y-axis label
title('PTO Power Over Time'); % Title for the plot
legend({'PTO Power'}, 'Location', 'best'); % Add legend


% Scale Cycle
cycle.power = cycle.power .* P_target/P_max;  % Scale power  
cycle.traction_power = cycle.traction_power .* P_target/P_max;
cycle.force = cycle.force .* P_target/P_max;
cycle.PTO_power = cycle.PTO_power .* P_target/P_max;
cycle.PTO_torque = cycle.PTO_torque .* P_target/P_max;



%% smooth the gradient vector, as it has many outliers
figure

x = 1:length(gradientPercent); % Original indices
x_smooth = linspace(1, length(gradientPercent), 2000); % New finer indices
y_smooth = spline(x, gradientPercent, x_smooth); % Interpolation

% Re-sample y_smooth to match the original length
gradientPercent_smoothed = spline(x_smooth, y_smooth, x); % Interpolation back to original indices

% Ensure the result is a column vector
gradientPercent_smoothed = gradientPercent_smoothed(:);


% Plot the result
plot(x, gradientPercent, 'b-', 'DisplayName', 'Original Data'); % Original data
hold on;
plot(x_smooth, y_smooth, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Cubic Spline'); % Smooth curve
legend;
grid on;
title('Cubic Spline Interpolation of gradientPercent');
xlabel('Index');
ylabel('Value');

%% compare F_tractive (Renius) to F_gravity + F_implement

% Calculate F_implement (cleaned values)
F_implement = power_RearHitch./speedOverGround.*1000;

% Calculate gravitational force (N)
F_gravity = m * g .* sin(theta); 

figure
plot(F_gravity + F_implement)
hold on
plot(F_tractive_kappa);

legend({'Total Force (Gravity + Implement)', 'Tractive Force (F_T)'});

xlabel('Time (s)'); 
ylabel('Force (N)');

grid on




%%
% Calculate individual forces
F_total = F_roll_resistance + F_gravity + F_implement;

% Prepare data for stacked area plot
forces = [ F_gravity(:), F_roll_resistance(:), F_implement(:)];

% Create plot
figure
hold on

% Stacked area plot for the first line (components of total force)
area(forces, 'LineStyle', 'none'); % Stacked areas
plot(F_total, 'k-'); % Overlay total force line in black

% Plot the second line (tractive force)
plot(F_tractive_kappa, 'r-');

% Add legend and labels
legend({ 'Gravity','Rolling Resistance', 'Implement Force', 'Total Force', 'Tractive Force'}, ...
       'Location', 'best');
xlabel('Time or Distance Index');
ylabel('Force (N)');
title('Force Contributions and Comparison with Tractive Force');
grid on



%% Create Plot
figure
tiledlayout(2,1)
nexttile


% Plot P and power_RearHitch on the left y-axis
yyaxis left;
plot(P, 'b-'); % Plot P in blue
hold on;
plot(power_RearHitch, 'r-'); % Plot power_RearHitch in red
ylabel('Power (kW)');
ylim([0, max(max(P), max(power_RearHitch)) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the left y-axis color to black

% Plot gradient on the right y-axis
yyaxis right;
plot(gradientPercent_smoothed, 'g-'); % Plot gradient in green
ylabel('Gradient (%)');
ylim([min(gradientPercent_smoothed) * 1.1, max(gradientPercent_smoothed) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the right y-axis color to black

% Add title, legend, and labels
title('314 Saekombination: Total Motor Power, Implement Pulling Power, Gradient');
xlabel('Time (s)');
legend({'Total Motor Power (kW)', 'Pulling Power (Rear Hitch) (kW)', 'Gradient (%)'}, ...
       'Location', 'best');

% Add grid for better readability
grid on;

% Create Second Plot for Speed and Wheel Slip
nexttile

% Plot speedOverGround on the left y-axis
yyaxis left;
plot(speedOverGround, 'b-'); % Speed in blue
ylabel('Speed Over Ground (m/s)');
ylim([0, max(speedOverGround) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the left y-axis color to black

% Plot wheel slip (s) on the right y-axis
yyaxis right;
plot(s, 'r-'); % Wheel slip in red
ylabel('Wheel Slip (%)');
ylim([min(s) * 1.1, max(s) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the right y-axis color to black

% Add title, legend, and labels
title('314 Saekombination: Speed and Wheel Slip');
xlabel('Time (s)');
legend({'Speed Over Ground (m/s)', 'Wheel Slip (%)'}, ...
       'Location', 'best');

% Add grid for better readability
grid on;


%% Plot for Thesis

% Define time vector
time = ((1:length(P)) - 1) * 0.1; % % each index corresponds to 0.1 seconds


% Adjusted x-axis labels for a segment corresponding to indices 10000 to 15000
time_segment = time(10000:15000); % Extract time values for the segment
time_segment = time_segment - time_segment(1); % Normalize to start at 0

% Create Plot
figure
tiledlayout(2,1)

% First Plot: Power and Gradient
nexttile

% Plot P and power_RearHitch on the left y-axis
yyaxis left;
plot(time_segment, P(10000:15000), 'b-'); % Plot P in blue
hold on;
plot(time_segment, power_RearHitch(10000:15000), 'r-'); % Plot power_RearHitch in red
ylabel('Power (kW)');
ylim([0, max(max(P), max(power_RearHitch)) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the left y-axis color to black

% Plot gradient on the right y-axis
yyaxis right;
plot(time_segment, gradientPercent_smoothed(10000:15000), 'g-'); % Plot gradient in green
ylabel('Gradient (%)');
ylim([min(gradientPercent_smoothed) * 1.1, max(gradientPercent_smoothed) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the right y-axis color to black

% Add legend, and labels
xlabel('Time (s)');
legend({'Total Motor Power (kW)', 'Pulling Power (Rear Hitch) (kW)', 'Gradient (%)'}, ...
       'Location', 'best');

% Add grid for better readability
grid on;
xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds

% Second Plot: Speed and Wheel Slip
nexttile

% Plot speedOverGround on the left y-axis
yyaxis left;
plot(time_segment, speedOverGround(10000:15000), 'b-'); % Speed in blue
ylabel('Speed Over Ground (m/s)');
ylim([0, max(speedOverGround) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the left y-axis color to black

% Plot wheel slip (s) on the right y-axis
yyaxis right;
plot(time_segment, s(10000:15000), 'r-'); % Wheel slip in red
ylabel('Wheel Slip (%)');
ylim([min(s) * 1.1, max(s) * 1.1]); % Adjust y-axis limits
set(gca, 'YColor', 'k'); % Set the right y-axis color to black

% legend, and labels
xlabel('Time (s)');
legend({'Speed Over Ground (m/s)', 'Wheel Slip (%)'}, ...
       'Location', 'best');

% Add grid for better readability
grid on;
xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds



%% Plot for thesis, motor power and separate gradient and working status
figure
tiledlayout(3,1) % Update layout to 3 tiles

% First Plot: Power
nexttile
plot(time_segment, P(10000:15000))
ylim([0, max(P(10000:15000)) * 1.2]);
xlabel('Time (s)');
ylabel('Power (kW)');
grid on

% Second Plot: Gradient
nexttile
plot(time_segment, gradientPercent_smoothed(10000:15000))
hold on; 
yline(0, '--k'); 
ylim ([-20 20])
xlabel('Time (s)');
ylabel('Gradient of terrain (%)');
grid on

% Third Plot: Tractor State
nexttile
% Convert categorical to numeric: "working" = 1, "turning" = 0
status_numeric = double(status(10000:15000) == "working"); 

% Plot state as a step plot
stairs(time_segment, status_numeric, 'LineWidth', 1.5)
ylim([-0.5 1.5]) % Adjust y-limits 
yticks([0 1]); % Define y-ticks for "turning" and "working"
yticklabels({'Turning', 'Working'}); % Label y-ticks
xlabel('Time (s)');
grid on

%% Plot PTO speed from data, engine speed, engine speed/PTO-ratio
figure

plot(time_segment, PTO_speed(10000:15000), 'b-'); % PTO Speed in blue
ylabel('Speed (rpm)');
set(gca, 'YColor', 'k'); % Set the y-axis color to black
hold on
plot(time_segment, n(10000:15000));

plot(time_segment, n(10000:15000)./1.884);

% legend, and labels
xlabel('Time (s)');
legend({'PTO speed from data (rpm)', 'engine speed (rpm)', 'engine speed / PTO-ratio 1.8840 (rpm)'}, 'Location', 'best');

% Add grid for better readability
grid on;
xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds


%% plot rear hitch position, PTO speed from data

figure
yyaxis left;

plot(time_segment, PTO_speed(10000:15000), 'b-'); % PTO Speed in blue
ylabel('PTO Speed (rpm)');
ylim([0, max(PTO_speed)*1.5])
set(gca, 'YColor', 'k'); % Set the y-axis color to black
hold on
yyaxis right;
ylim([0, max(RearHitchPosition)*1.1])
set(gca, 'YColor', 'k'); % Set the y-axis color to black
plot(time_segment, RearHitchPosition(10000:15000));
ylabel('Rear Hitch Position (%)');

% legend, and labels
xlabel('Time (s)');
legend({'PTO speed from data (rpm)', 'Rear Hitch Position (%)'}, 'Location', 'best');

% Add grid for better readability
grid on;
xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds

%% Plot PTO power, total motor power

figure

plot(time_segment, P_PTO(10000:15000), 'b-'); % PTO Speed in blue
ylabel('Power (kW)');
set(gca, 'YColor', 'k'); % Set the y-axis color to black
hold on
plot(time_segment, P(10000:15000));


% legend, and labels
xlabel('Time (s)');
legend({'PTO power (kW)', 'engine power (kW)'}, 'Location', 'best');

% Add grid for better readability
grid on;
xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds

%% plot F_tractive (Renius) and F_gravity + F_implement for time segment

% Calculate F_implement (cleaned values)
F_implement = power_RearHitch./speedOverGround.*1000;

% Calculate gravitational force (N)
F_gravity = m * g .* sin(theta); 

figure
plot(time_segment, F_gravity(10000:15000) + F_implement(10000:15000))
hold on
plot(time_segment, F_tractive_kappa(10000:15000));

legend({'Resistance Force (Gravity + Implement)', 'Tractive Force (F_T)'});

xlabel('Time (s)'); 
ylabel('Force (N)');

grid on
xlim([0, 500])


%% plot heatmap

% Step 1: Load data

% Combine all speeds and forces from all cycles
speed_data = cycle.speed(:);
force_data = cycle.force(:);

% Step 2: Define grid for heatmap
x_length = 30;  % Number of bins for speed
y_length = 30;  % Number of bins for force
speed_bins = linspace(0, 30, x_length);  % Speed range: 0 to 30 km/h
force_bins = linspace(0, 35000, y_length);  % Force range: 0 to 35,000 N

% Initialize the frequency map
frq = zeros(y_length, x_length);

% Populate the frequency map based on the data
for i = 1:length(speed_data)
    [~, speed_idx] = min(abs(speed_bins - speed_data(i)));
    [~, force_idx] = min(abs(force_bins - force_data(i)));
    frq(force_idx, speed_idx) = frq(force_idx, speed_idx) + 1;
end

% Step 3: Clean and prepare data for visualization
% Set the load point at (0,0) to max frequency for scaling
frq(1, 1) = max(frq(:));

% Apply logarithmic scaling for better visualization
frq_log = log(frq + 1);  % Avoid log(0) by adding 1

% Step 4: Create heatmap and histograms
figure('Position', [100, 100, 1300, 800]);  % Adjust figure size

% Speed histogram (top)
subplot('Position', [0.1, 0.8, 0.8, 0.1]);
histogram(speed_data, 'BinEdges', speed_bins, 'Normalization', 'pdf', 'FaceColor', 'b');
xlim([0 30]);
set(gca, 'XTick', [], 'YTick', []);

% Heatmap (center)
subplot('Position', [0.1, 0.2, 0.8, 0.6]);
contourf(speed_bins, force_bins / 1000, frq_log, 'LineStyle', 'none');
colormap(jet);
colorbar('Location', 'southoutside', 'Ticks', [0, max(frq_log(:))], 'TickLabels', {'Low', 'High'});
xlabel('Tractor Speed (km/h)');
ylabel('Force (kN)');
title('Load Point Heatmap');

% Force histogram (right)
subplot('Position', [0.9, 0.2, 0.05, 0.6]);
histogram(force_data / 1000, 'BinEdges', force_bins / 1000, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
ylim([0 35]);
set(gca, 'XTick', [], 'YTick', []);

%%
% Power histogram
figure;
histogram(cycle.power, 'BinWidth', 5, 'FaceColor', [0.2 0.6 0.8], 'EdgeColor', 'k');

% Add labels and title
xlabel('Power (kW)', 'FontSize', 11, 'FontName', 'Arial');
ylabel('Frequency', 'FontSize', 11, 'FontName', 'Arial');
title('Distribution of Power', 'FontSize', 11, 'FontName', 'Arial');

% Adjust figure size (width = 8 cm, proportional height)
set(gcf, 'Units', 'centimeters', 'Position', [5, 5, 8, 6]);

% grid
grid on;

% Ensure axis tick labels use Arial
ax = gca;
ax.FontSize = 11;
ax.FontName = 'Arial';

end
