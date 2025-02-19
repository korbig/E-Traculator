function [cycle] = load_cycle_ftm(operation)
%% Information
% This function loads FTM implement cycles from .mat files into the MATLAB Workspace.
% It computes various tractor parameters such as power, slip, and gradient.
% The data is used for analyzing tractor performance during specific operations.
% In the end, the derived working cycle is stored.
% The script also contains plots for the different cycles

clear
% Constants
m = 6380; % Mass of Tractor (kg)
g = 9.81; % Gravitational constant (m/s^2)
eff_pto = 0.95;  % values derived from tractor power balance in Renius p. 139
eff_transmission = 0.85; % values derived from tractor power balance in Renius p. 139 
P_aux_percent = 0.137; % Percentage of Motor Power used for Auxiliary power (kW), 13.7% for Working phases https://doi.org/10.1016/j.biosystemseng.2021.03.015
P_target = 50; % this is the power value that the cycle is scaled to
P_max = 112; % 81 kW for Fendt 211, 112 kW for Fendt 314
lead_front_wheels = 1.0369; % Lead of front wheels:  2.58%, doi:10.4081/jae.2020.1031, 3.69% Source: Dürnast Werkstatt

% Load raw data
%data = readtable('Load_Points/Zyklen_FTM_raw/New_Cycles/314_Sowing.csv');
%  data = readtable('Load_Points/Zyklen_FTM_raw/New_Cycles/314_DiscHarrow.csv');
%  data = readtable('Load_Points/Zyklen_FTM_raw/New_Cycles/314_Fertilizing.csv');
%  data = readtable('Load_Points/Zyklen_FTM_raw/New_Cycles/314_Mower.csv');
  data = readtable('Load_Points/Zyklen_FTM_raw/New_Cycles/314_Transport.csv');


% data = data(1:20000, :); %limit data length

% Extract data
n_rpm = data.EngSpeed__RPM_; % Engine speed (RPM)
T_percent = data.ActualEngPercentTorque____; % Engine torque (%)
T_ref_Nm = data.EngReferenceTorque__Nm_; % Engine reference torque (Nm)
speed_over_ground_kmh = data.SpeedOverGround__m_s_; % Speed over ground of tractor (m/s)
wheel_based_speed_f_kmh = data.WheelBasedVehicleSpeed__km_h_;
PTO_speed_rpm = data.RearPTOOutputShaftSpeed__RPM_;
%altitude = data.Altitude_y;
%RearHitchPosition = data.RearHitchPosition____;
RearDraft_N = data.RearDraft__N_;

% Speed in km/h
speed_over_ground_kmh = speed_over_ground_kmh * 3.6;

% Wheel speed at rear axle (slower than front axle)
wheel_based_speed_r_kmh = wheel_based_speed_f_kmh/lead_front_wheels; % Lead of front wheels:  2.58%, doi:10.4081/jae.2020.1031

% Gravitational force
F_weight_N = m * g;
F_weight_r_N = 4060/6380 * F_weight_N; % mass distribution of empty Fendt 314, measured on scale 
F_weight_f_N = 2320/6380 * F_weight_N;

% Calculate wheel slip
wheel_slip_f = ((wheel_based_speed_f_kmh - speed_over_ground_kmh) ./ wheel_based_speed_f_kmh);
wheel_slip_r = ((wheel_based_speed_r_kmh - speed_over_ground_kmh) ./ wheel_based_speed_r_kmh); %wheel slip at rear axle

wheel_slip_f(wheel_slip_f < -1) = -1; % Filter out unrealistic values
wheel_slip_f(wheel_slip_f > 1) = 1; % Set slip > 1 to 1
wheel_slip_r(wheel_slip_r < -1) = -1; % Filter out unrealistic values
wheel_slip_r(wheel_slip_r > 1) = 1; % Set slip > 1 to 1

% Calculate actual engine torque (Nm)
T_Nm = T_ref_Nm .* T_percent ./ 100;

% Calculate engine power (kW)
P_kW = T_Nm .* n_rpm .* (2 * pi) / (60 * 1000); % Power (kW)

% Calculate net traction
% Assign CI value depending on operation
% Typical values: (Renius p.31: Wet soft or loose sandy soils: 450 kN/m2, Stubble at springtime: 700 kN/m2, - Dry soil at wheat harvest: 1200 kN/m2 - Heavy dry soil, uncultivated: 1800 kN/m2
if strcmp(data.WorkType____{1,1}, 'Säkombination')
    CI = 450; 
elseif strcmp(data.WorkType____{1,1}, 'Düngung')
    CI = 700; 
elseif strcmp(data.WorkType____{1,1}, 'Mähen')
    CI = 1300;  
elseif strcmp(data.WorkType____{1,1}, 'Scheibeneggen')
    CI = 1300;  
elseif strcmp(data.WorkType____{1,1}, 'Transport')
    CI = 10000;  % fictive value, just that the script runs, transport cylce is calculated differently below, as there is no realistic slip and tire soil interaction
end

% Rear tires: 650/60 R38
Tire_r.d=1.735; % Fendt 314 (https://www.heuver.de/webshop/product/b65060038midxeo00/vf-650-60r38-michelin-xeobib-155d-tl)
Tire_r.b=0.677;
Tire_r.CI=CI; % Soil
Tire_r.delta=(Tire_r.d/2-0.749); 
Tire_r.section_height=0.6*Tire_r.b;

% Front tires 540/65 R24
Tire_f.d=1.312;  % Fendt 314 (https://www.heuver.de/webshop/product/b54065024midmul00/540-65r24-michelin-multibib-140d-tl)
Tire_f.b=0.532;
Tire_f.CI=CI; % Soil
Tire_f.delta=(Tire_f.d/2-0.573); 
Tire_f.section_height=0.65*Tire_f.b; 


Bn_f = Tire_f.b*Tire_f.d*(Tire_f.CI*1000)/(F_weight_f_N/2)*(1+5*Tire_f.delta/Tire_f.section_height)/(1+3*Tire_f.b/Tire_f.d); % Typical values of Bn (soft–firm) are about 15–40, see Renius p. 31
% Tire_r.CI=Tire_f.CI*(1+1.8*exp(-0.11*Bn_f)); % Suggestion from Markus
% for including Multi pass effect
Bn_r = Tire_r.b*Tire_r.d*(Tire_r.CI*1000)/(F_weight_r_N/2)*(1+5*Tire_r.delta/Tire_r.section_height)/(1+3*Tire_r.b/Tire_r.d); % Typical values of Bn (soft–firm) are about 15–40, see Renius p. 31



kappa_f = 0.88.*(1-exp(-0.08.*Bn_f)).*(1-exp(-7.*wheel_slip_f))-(1/Bn_f+0.5.*wheel_slip_f./sqrt(Bn_f));
kappa_f(kappa_f<0) = 0; % negative values for kappa are not expected
kappa_r = 0.88.*(1-exp(-0.08.*Bn_r)).*(1-exp(-7.*wheel_slip_r))-(1/Bn_r+0.5.*wheel_slip_r./sqrt(Bn_r));
kappa_r(kappa_r<0) = 0; % negative values for kappa are not expected

F_net_traction_r_N = kappa_r .* F_weight_r_N; % Tractive force at rear axle (N)
F_net_traction_f_N = kappa_f .* F_weight_f_N; % Tractive force at front axle (N)
F_net_traction_N = F_net_traction_r_N + F_net_traction_f_N; % Total net traction (N)

% Calculate rolling resistance
rho_r = (1.2/Bn_r)+(0.5.*wheel_slip_r)./(sqrt(Bn_r)) + 0.03; % Rolling resistance coefficient at rear axle, from Renius p. 31
rho_f = (1.2/Bn_f)+(0.5.*wheel_slip_f)./(sqrt(Bn_f)) + 0.03; % Rolling resistance coefficient at front axle, from Renius p. 31
F_roll_resistance_r_N = rho_r .* F_weight_r_N; % Rolling resistance force (N)
F_roll_resistance_f_N = rho_f .* F_weight_f_N; % Rolling resistance force (N)

% Calculate tractive force
F_tractive_r = F_net_traction_r_N + F_roll_resistance_r_N;
F_tractive_f = F_net_traction_f_N + F_roll_resistance_f_N;

% Calculate traction power (kW)
P_tractive_r_kW = F_tractive_r .* wheel_based_speed_r_kmh /3.6 /1000;
P_tractive_f_kW = F_tractive_f .* wheel_based_speed_f_kmh /3.6 /1000;

P_tractive_kW = P_tractive_r_kW + P_tractive_f_kW; %total tractive power
P_tractive_kW ((P_tractive_kW ./ eff_transmission) > P_kW) = P_kW ((P_tractive_kW ./ eff_transmission) > P_kW) .* eff_transmission; %Tractive power can not exceed Motor power

F_tractive_N = P_tractive_kW*1000*3.6./wheel_based_speed_f_kmh;

% Calculate auxiliary power
P_aux_kW = P_aux_percent.*P_kW;

% Calculate PTO power
P_PTO_kW = (P_kW - P_tractive_kW / eff_transmission - P_aux_kW) * eff_pto; % PTO Power (kW)
P_PTO_kW(P_PTO_kW < 0) = 0; % Remove negative PTO power values
%P_PTO(RearDraft > 0) = 0; % No PTO power when no pulling power

% Plot kappa and rho
rho_plot = (1.2 / Bn_r) + (0.5 .* linspace(0, 1, 1000)) ./ sqrt(Bn_r) + 0.03;
kappa_plot_r = 0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_r + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_r));
kappa_plot_f = 0.88 .* (1 - exp(-0.08 .* Bn_f)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_f + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_f));
tractive_efficiency = kappa_plot_r./(kappa_plot_r+rho_plot).*(1-linspace(0, 1, 1000));
figure; 
plot(linspace(0, 1, 1000), kappa_plot_r); % Plot slip vs. kappa
hold on
plot(linspace(0, 1, 1000), rho_plot);
plot(linspace(0, 1, 1000), tractive_efficiency)
xlim([0 1])
ylim([0 1])
grid on; % Add grid to the plot
xlabel('Wheel slip'); % Label for the x-axis
ylabel('\kappa, \rho, \eta_T'); % Label for the y-axis
title('CI: ', CI); % Title of the plot
legend({'Net traction coefficient \kappa', 'Rolling resistance coefficient \rho', 'Tractive efficiency \eta_T'})


% %plot Powers
% % Define time vector
% time = ((1:length(P)) - 1) * 0.1; % % each index corresponds to 0.1 seconds
% % Adjusted x-axis labels for a segment corresponding to indices 10000 to 15000
% time_segment = time(10000:15000); % Extract time values for the segment
% time_segment = time_segment - time_segment(1); % Normalize to start at 0
% figure
% plot(time_segment, P(10000:15000))
% hold on
% plot(time_segment, P_PTO(10000:15000))
% plot(time_segment, P_tractive(10000:15000))
% xlabel ('Time (s)')
% ylabel ('Power (kW)')
% legend({'Motor Power', 'PTO Power', 'Tractive Power'}); % Add legend
% title(data.WorkType____{1});

% If PTO speed value stays exactly the same for 10 consecutive values, PTO
% is turned off -> set to 0
count = 1;
for i = 2:length(PTO_speed_rpm)
    if PTO_speed_rpm(i) == PTO_speed_rpm(i-1)
        count = count + 1; % Increment counter if the value is the same as the previous
        if count >= 10
            PTO_speed_rpm(i-count+1:i) = 0; % Set the values to 0 for the last 'count' elements
        end
    else
        count = 1; % Reset the counter if the value changes
    end
end

if strcmp(data.WorkType____{1,1}, 'Düngung')
    %PTO_speed_rpm = 1000 * ones(height(data), 1); % PTO speed manually, if no data available
    PTO_speed_rpm = n_rpm / 1.884; % calculate PTO speed from engine to PTO-speed ratio
end

% Calculate PTO torque
for i = 1:length(P_PTO_kW)
    if i > length(PTO_speed_rpm)
        break; % Prevents accessing out-of-bound indices
    end
    if PTO_speed_rpm(i) > 200 % no torque for lower PTO speeds
        PTO_torque(i) = P_PTO_kW(i) * 60 * 1000 / (2 * pi * PTO_speed_rpm(i));
    else
        PTO_torque(i) = 0;
    end
end
PTO_torque = PTO_torque(:);

% Assign speed to cycle
cycle.speed = wheel_based_speed_f_kmh; %km/h

% if implement needs PTO
if ~isnan(max(PTO_speed_rpm))
    cycle.force = F_tractive_N; %N
    cycle.traction_power = cycle.speed/3.6 .* cycle.force/1000; %kW
    cycle.PTO_speed = PTO_speed_rpm; %rpm
    cycle.PTO_torque = PTO_torque; %Nm
    cycle.PTO_power = cycle.PTO_speed .* cycle.PTO_torque .* (2 * pi) / (60 * 1000); %kW
    cycle.power = cycle.traction_power + cycle.PTO_power; %kW
else %implement does not need PTO
     cycle.force = F_tractive_N;
     cycle.traction_power = cycle.speed/3.6 .* cycle.force/1000; %kW
     cycle.power = cycle.traction_power;
     cycle.PTO_speed = zeros(length(cycle.force), 1);
     cycle.PTO_torque = zeros(length(cycle.force), 1);
     cycle.PTO_power = zeros(length(cycle.force), 1);
end

% Added for LDS @MarkusPointner
cycle.RearDraft_N = RearDraft_N; % Implement rear draft
cycle.speed_over_ground_kmh = speed_over_ground_kmh; % tractor velocity
cycle.distance_m = data.GroundBasedMachineDistance__m_; % distance
cycle.status_numeric = double(data.Status____ == "working");
cycle.rear_hitch_working_numeric = data.RearHitchInWorkIndication____;

% Check if 'Altitude_y' exists in the table
if ismember('Altitude_y', data.Properties.VariableNames)
    cycle.altitude_m = data.Altitude_y; % Use 'Altitude_y' if it exists
elseif ismember('Altitude__m_', data.Properties.VariableNames)
    cycle.altitude_m = data.Altitude__m_; % Use 'Altitude__m_' if 'Altitude_y' doesn't exist
else
    error('Altitude is not in the table.');
end



% Scale Cycle
cycle.power = cycle.power .* P_target/P_max; 
cycle.traction_power = cycle.traction_power .* P_target/P_max;
cycle.force = cycle.force .* P_target/P_max;
if ~isnan(max(PTO_speed_rpm))
    cycle.PTO_power = cycle.PTO_power .* P_target/P_max;
    cycle.PTO_torque = cycle.PTO_torque .* P_target/P_max;
end


if strcmp(data.WorkType____{1,1}, 'Transport') % For transport cycle, there is no tire soil interaction -> calculation based on power
    cycle.force = P_kW .* eff_transmission.* 3.6 .* 1000 ./ cycle.speed;
    % Cleaning of force values
    max_force = (1.00+0.02)*F_weight_r_N;  % Maximum transmittable tire force in transport cycle
    % Cut off values that are higher as maximum traction force of tractor
    for j =1 : length(cycle.force)
        if cycle.force(j) > max_force
            cycle.force(j) = max_force;
        end
    end
    for i = 1:length(cycle.speed)
        if cycle.speed(i) <= 0.6
            cycle.force(i) = 0;
        end
    end
    cycle.force = cycle.force.* (P_target/P_max);
    cycle.traction_power = P_kW .* eff_transmission .* (P_target/P_max);
end


% Filter out all variables where speed exceeds 40 km/h 
filter = cycle.speed <= 40;
fields = fieldnames(cycle); 
for i = 1:numel(fields)
    field_name = fields{i};
    cycle.(field_name) = cycle.(field_name)(filter);
end

% Filter out negative and NaN force values
cycle.force((cycle.force<0))=0;
cycle.force(isnan(cycle.force))=0;

% Filter out NaN PTO values
cycle.PTO_torque(isnan(cycle.PTO_torque))=0;
cycle.PTO_power(isnan(cycle.PTO_power))=0;
cycle.PTO_speed(isnan(cycle.PTO_speed))=0;



% Store cycle
if strcmp(data.WorkType____{1,1}, 'Säkombination')
    save ('Load_Points/Seeder_ftm', 'cycle');
elseif strcmp(data.WorkType____{1,1}, 'Düngung')
    save ('Load_Points/Fertilizer_ftm', 'cycle');
elseif strcmp(data.WorkType____{1,1}, 'Mähen')
    save ('Load_Points/Mower_ftm', 'cycle');
elseif strcmp(data.WorkType____{1,1}, 'Scheibeneggen')
    save ('Load_Points/Disc_Harrow_ftm', 'cycle');
elseif strcmp(data.WorkType____{1,1}, 'Transport')
    save ('Load_Points/Transport_ftm', 'cycle');
end



%% Analyze effects of front wheel lead

% % Initialize variables for the range of lead_front_wheels
% lead_front_wheels_range = 1.00:0.01:1.05;
% %lead_front_wheels_range = 1.0369;
% % Preallocate arrays to store average traction forces and wheel slip
% avg_F_net_traction_r = zeros(size(lead_front_wheels_range));
% avg_F_net_traction_f = zeros(size(lead_front_wheels_range));
% avg_wheel_slip_r = zeros(size(lead_front_wheels_range));
% avg_wheel_slip_f = zeros(size(lead_front_wheels_range));
% 
% % Loop through each value of lead_front_wheels
% for i = 1:length(lead_front_wheels_range)
%     lead_front_wheels = lead_front_wheels_range(i);
%     
%     % Recalculate rear wheel speed
%     wheel_based_speed_r_kmh = wheel_based_speed_f_kmh / lead_front_wheels;
%     
%     % Recalculate wheel slip
%     wheel_slip_r = ((wheel_based_speed_r_kmh - speed_over_ground_kmh) ./ wheel_based_speed_r_kmh);
%     wheel_slip_r(wheel_slip_r < -1) = -1;
%     wheel_slip_r(wheel_slip_r > 1) = 1;
%     
%     wheel_slip_f = ((wheel_based_speed_f_kmh - speed_over_ground_kmh) ./ wheel_based_speed_f_kmh);
%     wheel_slip_f(wheel_slip_f < -1) = -1;
%     wheel_slip_f(wheel_slip_f > 1) = 1;
%     
%     % Recalculate tractive forces
%     kappa_r = 1.3*0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* wheel_slip_r)) ...
%               - (1 ./ Bn_r + 0.5 .* wheel_slip_r ./ sqrt(Bn_r));
%     kappa_r(kappa_r < 0) = 0;
%     kappa_r(isnan(kappa_r)) = 0; % Replace NaN with 0 (invalid cases)
%     
%     kappa_f = 0.88 .* (1 - exp(-0.08 .* Bn_f)) .* (1 - exp(-7 .* wheel_slip_f)) ...
%               - (1 ./ Bn_f + 0.5 .* wheel_slip_f ./ sqrt(Bn_f));
%     kappa_f(kappa_f < 0) = 0;
%     kappa_f(isnan(kappa_f)) = 0; % Replace NaN with 0 (invalid cases)
%    
%     F_net_traction_r = kappa_r .* F_weight_r_N;
%     F_net_traction_f = kappa_f .* F_weight_f_N;
%     
%     % Store average values, ignoring NaN values
%     avg_F_net_traction_r(i) = nanmean(F_net_traction_r);
%     avg_F_net_traction_f(i) = nanmean(F_net_traction_f);
%     avg_wheel_slip_r(i) = nanmean(wheel_slip_r);
%     avg_wheel_slip_f(i) = nanmean(wheel_slip_f);
% end
% 
% % Convert lead range to percentage
% lead_front_wheels_percentage = (lead_front_wheels_range - 1) * 100;
% 
% % Generate kappa curve
% wheel_slip_range = linspace(0, 1, 1000);
% kappa_plot = 0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* wheel_slip_range)) ...
%              - (1 / Bn_r + 0.5 .* wheel_slip_range ./ sqrt(Bn_r));
% kappa_plot(kappa_plot < 0) = 0;
% 
% % Compute corresponding kappa values for wheel slips
% kappa_values_r = 0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* avg_wheel_slip_r)) ...
%                  - (1 / Bn_r + 0.5 .* avg_wheel_slip_r ./ sqrt(Bn_r));
% kappa_values_r(kappa_values_r < 0) = 0;
% 
% kappa_values_f = 0.88 .* (1 - exp(-0.08 .* Bn_f)) .* (1 - exp(-7 .* avg_wheel_slip_f)) ...
%                  - (1 / Bn_f + 0.5 .* avg_wheel_slip_f ./ sqrt(Bn_f));
% kappa_values_f(kappa_values_f < 0) = 0;
% 
% % Plot the results
% figure;
% 
% % First tile: Wheel slip
% subplot(3, 1, 1);
% plot(lead_front_wheels_percentage, avg_wheel_slip_r, '-o', 'DisplayName', 'Rear Axle');
% hold on;
% plot(lead_front_wheels_percentage, avg_wheel_slip_f, '-x', 'DisplayName', 'Front Axle');
% xlabel('Lead of Front Wheels (%)');
% ylabel('Average Wheel Slip');
% legend('Location', 'Best');
% grid on;
% xlim([-0.7 5.7]);
% ylim([0 0.07]);
% 
% % Second tile: Kappa curve 
% subplot(3, 1, 2);
% scatter(avg_wheel_slip_r, kappa_values_r, 'o', 'DisplayName', 'Rear Axle Slip');
% hold on;
% scatter(avg_wheel_slip_f, kappa_values_f, 'x', 'DisplayName', 'Front Axle Slip');
% plot(wheel_slip_range, kappa_plot,'Color', 'k', 'DisplayName', 'Net Traction Coefficient \kappa');
% 
% xlabel('Average Wheel Slip');
% ylabel('Average Net Traction Coefficient \kappa');
% legend('Location', 'Best');
% grid on;
% xlim([0 0.3])
% ylim([0 max(kappa_plot) * 1.1]);
% 
% % Third tile: Tractive forces
% subplot(3, 1, 3);
% bar(lead_front_wheels_percentage, [avg_F_net_traction_r', avg_F_net_traction_f'], 'stacked');
% xlabel('Lead of Front Wheels (%)');
% ylabel('Average Net Tractive Force (N)');
% legend('Rear Axle', 'Front Axle', 'Location', 'Best');
% grid on;
% xlim([-0.7 5.7]);
%ylim([0 (max(avg_F_net_traction_r+avg_F_net_traction_f')+500)])


% % %% Compare F_net_traction and Resistance Forces (excluding rolling
% % resistance)
% % Rear Draft (N)
% RearDraft_N_plot = RearDraft_N * -1;
% RearDraft_N_plot (RearDraft_N_plot<0) = 0; % no negative force from implement allowed
% 
% % Gravitational Force (N)
% % Calculate Gradient/Slope of terrain
% deltaY = diff(cycle.altitude_m); % Change in altitude
% deltaX = diff(cycle.distance_m); % Change in distance
% gradientPercent = (deltaY ./ deltaX) * 100; % Gradient in percentage
% gradientPercent(gradientPercent > 30) = NaN; % Remove unrealistic gradients
% gradientPercent(gradientPercent < -30) = NaN;
% gradientPercent = [gradientPercent; NaN]; % Match data length with input
% % Calculate the angle of the slope (theta) in radians
% theta = atan(gradientPercent / 100);
% F_gravity_N = m * g .* sin(theta); 
% 
% % Acceleration Force (N)
% % Convert speed from km/h to m/s
% speed_mps = cycle.speed_over_ground_kmh * (1000 / 3600); % km/h to m/s
% % Calculate acceleration (a = dv/dt)
% dt = 0.1; % Time step (1/10 s)
% acceleration = diff(speed_mps) / dt; % Acceleration in m/s²
% acceleration = [acceleration; NaN]; % Match data length with input
% % Calculate acceleration force
% F_acceleration_N = m * acceleration;
% 
% % Air resistance Force (N)
% % Define constants for air resistance, source: doi:10.15150/LT.2021.3271
% cW = 1; % Air resistance coefficient
% rho_air = 1.2; % Air density at sea level (kg/m³)
% A = 5.6; % Frontal area of the vehicle (m²) 
% % Air Resistance Force  Calculation
% F_air_resistance_N = 0.5 * cW * rho_air * A * (speed_mps .^ 2);
% 
% % Define original x-axis 
% x = 1:length(F_net_traction_N); % Original indices
% 
% % Define finer x-axis for interpolation
% x_fine = linspace(1, length(F_net_traction_N), 1500); % More points for smoothness
% 
% % Perform cubic spline interpolation
% F_net_traction_smooth = spline(x, F_net_traction_N, x_fine);
% RearDraft_smooth = spline(x, RearDraft_N_plot, x_fine);
% F_gravity_smooth = spline(x, F_gravity_N, x_fine);
% F_acceleration_smooth = spline(x, F_acceleration_N, x_fine);
% F_air_resistance_smooth = spline(x, F_air_resistance_N, x_fine);
% 
% % Re-sample to match the original length
% F_net_traction_smooth = spline(x_fine, F_net_traction_smooth, x);
% RearDraft_smooth = spline(x_fine, RearDraft_smooth, x);
% F_gravity_smooth = spline(x_fine, F_gravity_smooth, x);
% F_acceleration_smooth = spline(x_fine, F_acceleration_smooth, x);
% F_air_resistance_smooth = spline(x_fine, F_air_resistance_smooth, x);
% 
% % Ensure column vectors
% F_net_traction_smooth = F_net_traction_smooth(:);
% RearDraft_smooth = RearDraft_smooth(:);
% F_gravity_smooth = F_gravity_smooth(:);
% F_acceleration_smooth = F_acceleration_smooth(:);
% F_air_resistance_smooth = F_air_resistance_smooth(:);
% 
% % Convert forces from N to kN
% F_net_traction_smooth = F_net_traction_smooth / 1000;
% RearDraft_smooth = RearDraft_smooth / 1000;
% F_gravity_smooth = F_gravity_smooth / 1000;
% F_acceleration_smooth = F_acceleration_smooth / 1000;
% F_air_resistance_smooth = F_air_resistance_smooth / 1000;
% 
% % Define time vector for x-axis (assuming 0.1s time step)
% time_seconds = (x - 1) * 0.1; % Convert indices to time in seconds
% 
% % Plot forces
% figure 
% plot(time_seconds, F_net_traction_smooth, 'linewidth', 1)
% hold on
% plot(time_seconds, RearDraft_smooth)
% plot(time_seconds, F_gravity_smooth)
% plot(time_seconds, F_acceleration_smooth)
% plot(time_seconds, F_air_resistance_smooth)
% plot(time_seconds, RearDraft_smooth + F_gravity_smooth + F_acceleration_smooth + F_air_resistance_smooth, '-.k', 'linewidth', 1)
% 
% % Set x-axis limits and labels
% xlim([10000 * 0.1 - x(1) * 0.1, 15000 * 0.1 - x(1) * 0.1]) % Convert indices to seconds relative to start
% xticks(linspace(10000 * 0.1 - x(1) * 0.1, 15000 * 0.1 - x(1) * 0.1, 6)) % Set ticks evenly
% xticklabels(linspace(0, 500, 6)) % Set labels from 0 to 500s
% 
% % Labels, title, and legend
% xlabel('Time (seconds)')
% ylabel('Force (kN)')
% title('Comparison of Net Traction and Resistance Forces')
% legend('F_{T, net}', 'F_{Implement}', 'F_{Gravity}', 'F_{Acc}', 'F_{Air}', 'F_{Resistance}', 'Location', 'best','NumColumns', 2)
% grid on
% ylim([-12 42])




% Full plot, without smoothing
% figure 
% plot(F_net_traction_N)
% hold on
% plot(RearDraft_N_plot)
% plot(F_gravity_N)
% plot(F_acceleration_N)
% plot(F_air_resistance_N)



%% BACKUP

% % Load raw data
% Task = load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Zyklen_FTM_raw\314_Saekombination.mat');  
% % readtable statt load -> kein abgleich nötig
% data = readtable('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Zyklen_FTM_raw\New_Cycles\314_Sowing.csv');
% % Dynamically get the table name from the struct
% tableName = fieldnames(Task);
% if isempty(tableName)
%     error('The loaded struct is empty or does not contain any fields.');
% end
% tableName = tableName{1}; 
% 
% % Access the table dynamically
% data = Task.(tableName);
% 
% % Extract variables from the table
% 
% % Dynamically find the column index for "EngSpeed"
% colIndex_EngSpeed = find(strcmp(data.Properties.VariableNames, 'EngSpeed_RPM'));
% %colIndex_EngSpeed = find(strcmp(data.Properties.VariableNames, 'EngSpeed'));
% if isempty(colIndex_EngSpeed)
%     error('The column "EngSpeed_RPM" was not found in the table.');
% end
% % Extract the data from the identified column
% n = data{:, colIndex_EngSpeed}; % Engine speed (RPM)
% 
% % Dynamically find the column index for "ActualEngPercentTorque"
% colIndex_ActualEngPercentTorque = find(strcmp(data.Properties.VariableNames, 'ActualEngPercentTorque_'));
% %colIndex_ActualEngPercentTorque = find(strcmp(data.Properties.VariableNames, 'ActualEngPercentTorque'));
% if isempty(colIndex_ActualEngPercentTorque)
%     error('The column "ActualEngPercentTorque_" was not found in the table.');
% end
% % Extract the data for "ActualEngPercentTorque"
% T_percent = data{:, colIndex_ActualEngPercentTorque}; % Engine actual percent torque
% 
% % Dynamically find the column index for "EngReferenceTorque"
% colIndex_EngReferenceTorque = find(strcmp(data.Properties.VariableNames, 'EngReferenceTorque_Nm'));
% %colIndex_EngReferenceTorque = find(strcmp(data.Properties.VariableNames, 'EngReferenceTorque'));
% if isempty(colIndex_EngReferenceTorque)
%     error('The column "EngReferenceTorque_Nm" was not found in the table.');
% end
% % Extract the data for "EngReferenceTorque"
% T_ref = data{:, colIndex_EngReferenceTorque}; % Engine reference (maximum) torque (Nm)
% 
% % Calculate actual engine torque (Nm)
% T = T_ref .* T_percent ./ 100;
% 
% % Load tractor speed over ground (m/s)
% colIndex_SpeedOverGround = find(strcmp(data.Properties.VariableNames, 'SpeedOverGround_ms'));
% speedOverGround = data{:, colIndex_SpeedOverGround};
% cycle.speed = speedOverGround .* 3.6; % Convert speed to km/h
% 
% % Calculate engine power (kW)
% P = (T .* n .* (2 * pi) / (60 * 1000)); % Power (kW)
% cycle.power = P;
% 
% % Load additional parameters
% 
% colIndex_WheelBasedSpeed = find(strcmp(data.Properties.VariableNames, 'FrontAxleSpeed_kmh'));
% %colIndex_WheelBasedSpeed = find(strcmp(data.Properties.VariableNames, 'WheelBasedVehicleSpeed'));
% if isempty(colIndex_WheelBasedSpeed)
%     error('The column "WheelBasedVehicleSpeed_kmh" was not found in the table.');
% end
% % Extract the data from the identified column
% wheel_based_speed_f = data{:, colIndex_WheelBasedSpeed} ./ 3.6; % Convert to m/s
% 
% colIndex_PTOSpeed = find(strcmp(data.Properties.VariableNames, 'RearPTOOutputShaftSpeed_RPM'));
% %PTO_speed = data{:, colIndex_PTOSpeed} ./ 8; % PTO speed (RPM) %if PTO
% %speed is wrong by factor 8
% PTO_speed = data{:, colIndex_PTOSpeed};
% 
% %PTO_speed = 1000 * ones(height(data), 1); %manually, if no data available
% %PTO_speed = 1000 * zeros(height(data), 1); % manually, for transport
% 
% 
% RearHitchPosition = data{:, 33};
% RearDraft = data{:, 36};
% distance = data{:, 40}; % Distance (m)
% status = data{:, 54}; % Status (categorical: working/turning)
% 
% colIndex_alt = find(strcmp(data.Properties.VariableNames, 'Altitude_y'));
% if isempty(colIndex_alt)
%     error('The column "Altitude_y" was not found in the table.');
% end
% alt = data{:, colIndex_alt}; % Altitude (m)
% 
% 
% % Set PTO speed to 0 where Rear Hitch Position exceeds 40%, because PTO
% % speed stays at a constant (wrong) value at these phases, only for seeder
% % cycle
% %PTO_speed(RearHitchPosition > 40) = 0;
% cycle.PTO_speed = PTO_speed;
% 
% % Calculate implement pulling power (kW)
% power_RearHitch = -RearDraft .* speedOverGround / 1000; 
% power_RearHitch(power_RearHitch < 0) = 0; % Negative pulling power is not valid
% 
% % Calculate slip (percentage)
% s = ((wheel_based_speed_f - speedOverGround) ./ wheel_based_speed_f) * 100;
% s(s < -10) = NaN; % Filter out unrealistic values
% s(s > 50) = NaN; % Set slip > 50% to NaN
% 
% % Calculate Gradient/Slope of terrain
% deltaY = diff(alt); % Change in altitude
% deltaX = diff(distance); % Change in distance
% gradientPercent = (deltaY ./ deltaX) * 100; % Gradient in percentage
% gradientPercent(gradientPercent > 30) = NaN; % Remove unrealistic gradients
% gradientPercent(gradientPercent < -30) = NaN;
% gradientPercent = [gradientPercent; NaN]; % Match data length with input
% 
% % Calculate the angle of the slope (theta) in radians
% theta = atan(gradientPercent / 100);
% 
% % Calculate forces and tractive efficiency
% F_weight = m * g * cos(theta); % Vertical tire load (N)
% kappa = 2.205 * 10^-6 .* s.^3 - 4.206 * 10^-4 .* s.^2 + 0.02591 .* s + 0.005; % Renius model for loamy sand (moist)
% Bn = 20; % Values of Bn (soft–firm) are about 15–40, see Renius p. 31
%  
% rho = (1/Bn)+0.5*(s/100)/(sqrt(Bn)) + 0.04; % Rolling resistance coefficient, from Renius p. 31
% F_tractive_kappa = kappa .* F_weight; % Tractive force (N)
% F_roll_resistance = rho .* F_weight; % Rolling resistance force (N)
% 
% % Calculate traction power (kW)
% P_Traction = (F_tractive_kappa + F_roll_resistance) .* wheel_based_speed_f / 1000;
% 
% % Calculate PTO power
% P_aux = 5; % Auxiliary power (kW)
% P_PTO = (P - P_Traction / 0.9 - P_aux) * 0.93; % PTO Power (kW)
% P_PTO(P_PTO < 0) = 0; % Remove negative PTO power values
% P_PTO(power_RearHitch < 0) = 0; % No PTO power when no pulling power
% 
% cycle.PTO_power = P_PTO;
% 
% 
% % calculate PTO torque
% for i = 1:length(cycle.PTO_power)
%     if i > length(PTO_speed)
%         break; % Prevents accessing out-of-bound indices
%     end
%     if PTO_speed(i) > 0
%         cycle.PTO_torque(i) = P_PTO(i) * 60 * 1000 / (2 * pi * PTO_speed(i));
%     else
%         cycle.PTO_torque(i) = 0;
%     end
% end
% 
% cycle.PTO_torque = cycle.PTO_torque(:);
% 
% cycle.traction_power = P_Traction;
% cycle.force = (cycle.power - cycle.PTO_power) .*eff_transmission/eff_pto .* 3.6 * 1000 ./ cycle.speed;  % Calculate Pull force: The power which is not needed for PTO goes into pull force
% 
% % Cleaning of force values
% max_force = 36824;  % Maximum transmittable tire force based on Fendt 314
% 
% % Cut off values that are higher as maximum traction force of tractor
% for j = 1 : length(cycle.force)
%     if cycle.force(j) > max_force
%         cycle.force(j) = max_force;
%     end
%     if cycle.force(j) < 0
%         cycle.force(j) = 0;
%     end
% end
% cycle.force(isnan(cycle.force)) = 0;
% 
% 
% % Plot the PTO Power
% figure
% plot(P_PTO); % Plot PTO power
% grid on; % Add grid for better readability
% xlabel('Time Index'); % X-axis label
% ylabel('PTO Power (kW)'); % Y-axis label
% title('PTO Power Over Time'); % Title for the plot
% legend({'PTO Power'}, 'Location', 'best'); % Add legend
% 
% 
% % Scale Cycle
% cycle.power = cycle.power .* P_target/P_max;  % Scale power  
% cycle.traction_power = cycle.traction_power .* P_target/P_max;
% cycle.force = cycle.force .* P_target/P_max;
% cycle.PTO_power = cycle.PTO_power .* P_target/P_max;
% cycle.PTO_torque = cycle.PTO_torque .* P_target/P_max;
% 
% 
% 
% %% smooth the gradient vector, as it has many outliers
% figure
% 
% x = 1:length(gradientPercent); % Original indices
% x_smooth = linspace(1, length(gradientPercent), 2000); % New finer indices
% y_smooth = spline(x, gradientPercent, x_smooth); % Interpolation
% 
% % Re-sample y_smooth to match the original length
% gradientPercent_smoothed = spline(x_smooth, y_smooth, x); % Interpolation back to original indices
% 
% % Ensure the result is a column vector
% gradientPercent_smoothed = gradientPercent_smoothed(:);
% 
% 
% % Plot the result
% plot(x, gradientPercent, 'b-', 'DisplayName', 'Original Data'); % Original data
% hold on;
% plot(x_smooth, y_smooth, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Cubic Spline'); % Smooth curve
% legend;
% grid on;
% title('Cubic Spline Interpolation of gradientPercent');
% xlabel('Index');
% ylabel('Value');
% 
% %% compare F_tractive (Renius) to F_gravity + F_implement
% 
% % Calculate F_implement (cleaned values)
% F_implement = power_RearHitch./speedOverGround.*1000;
% 
% % Calculate gravitational force (N)
% F_gravity = m * g .* sin(theta); 
% 
% figure
% plot(F_gravity + F_implement)
% hold on
% plot(F_tractive_kappa);
% 
% legend({'Total Force (Gravity + Implement)', 'Tractive Force (F_T)'});
% 
% xlabel('Time (s)'); 
% ylabel('Force (N)');
% 
% grid on
% 
% 
% 
% 
% %%
% % Calculate individual forces
% F_total = F_roll_resistance + F_gravity + F_implement;
% 
% % Prepare data for stacked area plot
% forces = [ F_gravity(:), F_roll_resistance(:), F_implement(:)];
% 
% % Create plot
% figure
% hold on
% 
% % Stacked area plot for the first line (components of total force)
% area(forces, 'LineStyle', 'none'); % Stacked areas
% plot(F_total, 'k-'); % Overlay total force line in black
% 
% % Plot the second line (tractive force)
% plot(F_tractive_kappa, 'r-');
% 
% % Add legend and labels
% legend({ 'Gravity','Rolling Resistance', 'Implement Force', 'Total Force', 'Tractive Force'}, ...
%        'Location', 'best');
% xlabel('Time or Distance Index');
% ylabel('Force (N)');
% title('Force Contributions and Comparison with Tractive Force');
% grid on
% 
% 
% 
% %% Create Plot
% figure
% tiledlayout(2,1)
% nexttile
% 
% 
% % Plot P and power_RearHitch on the left y-axis
% yyaxis left;
% plot(P, 'b-'); % Plot P in blue
% hold on;
% plot(power_RearHitch, 'r-'); % Plot power_RearHitch in red
% ylabel('Power (kW)');
% ylim([0, max(max(P), max(power_RearHitch)) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the left y-axis color to black
% 
% % Plot gradient on the right y-axis
% yyaxis right;
% plot(gradientPercent_smoothed, 'g-'); % Plot gradient in green
% ylabel('Gradient (%)');
% ylim([min(gradientPercent_smoothed) * 1.1, max(gradientPercent_smoothed) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the right y-axis color to black
% 
% % Add title, legend, and labels
% title('314 Saekombination: Total Motor Power, Implement Pulling Power, Gradient');
% xlabel('Time (s)');
% legend({'Total Motor Power (kW)', 'Pulling Power (Rear Hitch) (kW)', 'Gradient (%)'}, ...
%        'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% 
% % Create Second Plot for Speed and Wheel Slip
% nexttile
% 
% % Plot speedOverGround on the left y-axis
% yyaxis left;
% plot(speedOverGround, 'b-'); % Speed in blue
% ylabel('Speed Over Ground (m/s)');
% ylim([0, max(speedOverGround) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the left y-axis color to black
% 
% % Plot wheel slip (s) on the right y-axis
% yyaxis right;
% plot(s, 'r-'); % Wheel slip in red
% ylabel('Wheel Slip (%)');
% ylim([min(s) * 1.1, max(s) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the right y-axis color to black
% 
% % Add title, legend, and labels
% title('314 Saekombination: Speed and Wheel Slip');
% xlabel('Time (s)');
% legend({'Speed Over Ground (m/s)', 'Wheel Slip (%)'}, ...
%        'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% 
% 
% %% Plot for Thesis
% 
% % Define time vector
% time = ((1:length(P)) - 1) * 0.1; % % each index corresponds to 0.1 seconds
% 
% 
% % Adjusted x-axis labels for a segment corresponding to indices 10000 to 15000
% time_segment = time(10000:15000); % Extract time values for the segment
% time_segment = time_segment - time_segment(1); % Normalize to start at 0
% 
% % Create Plot
% figure
% tiledlayout(2,1)
% 
% % First Plot: Power and Gradient
% nexttile
% 
% % Plot P and power_RearHitch on the left y-axis
% yyaxis left;
% plot(time_segment, P(10000:15000), 'b-'); % Plot P in blue
% hold on;
% plot(time_segment, power_RearHitch(10000:15000), 'r-'); % Plot power_RearHitch in red
% ylabel('Power (kW)');
% ylim([0, max(max(P), max(power_RearHitch)) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the left y-axis color to black
% 
% % Plot gradient on the right y-axis
% yyaxis right;
% plot(time_segment, gradientPercent_smoothed(10000:15000), 'g-'); % Plot gradient in green
% ylabel('Gradient (%)');
% ylim([min(gradientPercent_smoothed) * 1.1, max(gradientPercent_smoothed) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the right y-axis color to black
% 
% % Add legend, and labels
% xlabel('Time (s)');
% legend({'Total Motor Power (kW)', 'Pulling Power (Rear Hitch) (kW)', 'Gradient (%)'}, ...
%        'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds
% 
% % Second Plot: Speed and Wheel Slip
% nexttile
% 
% % Plot speedOverGround on the left y-axis
% yyaxis left;
% plot(time_segment, speedOverGround(10000:15000), 'b-'); % Speed in blue
% ylabel('Speed Over Ground (m/s)');
% ylim([0, max(speedOverGround) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the left y-axis color to black
% 
% % Plot wheel slip (s) on the right y-axis
% yyaxis right;
% plot(time_segment, s(10000:15000), 'r-'); % Wheel slip in red
% ylabel('Wheel Slip (%)');
% ylim([min(s) * 1.1, max(s) * 1.1]); % Adjust y-axis limits
% set(gca, 'YColor', 'k'); % Set the right y-axis color to black
% 
% % legend, and labels
% xlabel('Time (s)');
% legend({'Speed Over Ground (m/s)', 'Wheel Slip (%)'}, ...
%        'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds
% 
% 
% 
% %% Plot for thesis, motor power and separate gradient and working status
% figure
% tiledlayout(3,1) % Update layout to 3 tiles
% 
% % First Plot: Power
% nexttile
% plot(time_segment, P(10000:15000))
% ylim([0, max(P(10000:15000)) * 1.2]);
% xlabel('Time (s)');
% ylabel('Power (kW)');
% grid on
% 
% % Second Plot: Gradient
% nexttile
% plot(time_segment, gradientPercent_smoothed(10000:15000))
% hold on; 
% yline(0, '--k'); 
% ylim ([-20 20])
% xlabel('Time (s)');
% ylabel('Gradient of terrain (%)');
% grid on
% 
% % Third Plot: Tractor State
% nexttile
% % Convert categorical to numeric: "working" = 1, "turning" = 0
% status_numeric = double(status(10000:15000) == "working"); 
% 
% % Plot state as a step plot
% stairs(time_segment, status_numeric, 'LineWidth', 1.5)
% ylim([-0.5 1.5]) % Adjust y-limits 
% yticks([0 1]); % Define y-ticks for "turning" and "working"
% yticklabels({'Turning', 'Working'}); % Label y-ticks
% xlabel('Time (s)');
% grid on
% 
% 
% 
% %% Including 4th tile for speed and slip
% figure
% tiledlayout(4,1) % Update layout to 4 tiles
% 
% % First Plot: Power
% nexttile
% plot(time_segment, P(10000:15000))
% ylim([0, max(P(10000:15000)) * 1.2]);
% xlabel('Time (s)');
% ylabel('Power (kW)');
% grid on
% 
% % Second Plot: Gradient
% nexttile
% plot(time_segment, gradientPercent_smoothed(10000:15000))
% hold on; 
% yline(0, '--k'); 
% ylim([-20 20])
% xlabel('Time (s)');
% ylabel('Gradient of terrain (%)');
% grid on
% 
% % Third Plot: Tractor State
% nexttile
% % Convert categorical to numeric: "working" = 1, "turning" = 0
% status_numeric = double(status(10000:15000) == "working"); 
% 
% % Plot state as a step plot
% stairs(time_segment, status_numeric, 'LineWidth', 1.5)
% ylim([-0.5 1.5]) % Adjust y-limits 
% yticks([0 1]); % Define y-ticks for "turning" and "working"
% yticklabels({'Turning', 'Working'}); % Label y-ticks
% xlabel('Time (s)');
% grid on
% 
% % Fourth Plot: Speed and Wheel Slip
% nexttile
% yyaxis left
% plot(time_segment, speedOverGround(10000:15000)) 
% ylabel('Speed (m/s)', 'Color', 'k');
% ylim([0, max(speedOverGround(10000:15000)) * 1.2]);
% ax=gca;
% ax.YAxis(1).Color = 'k';
% 
% yyaxis right
% plot(time_segment, s(10000:15000), 'k') % Plot wheel slip in black
% ylabel('Wheel Slip (%)', 'Color', 'k');
% ylim([0, max(s(10000:15000)) * 1.2]);
% ax=gca;
% ax.YAxis(2).Color = 'k';
% 
% xlabel('Time (s)');
% grid on
% legend({'Speed', 'Wheel Slip'}, 'Location', 'best');
% 
% 
% %% Plot PTO speed from data, engine speed, engine speed/PTO-ratio
% figure
% 
% plot(time_segment, PTO_speed(10000:15000), 'b-'); % PTO Speed in blue
% ylabel('Speed (rpm)');
% set(gca, 'YColor', 'k'); % Set the y-axis color to black
% hold on
% plot(time_segment, n(10000:15000));
% 
% plot(time_segment, n(10000:15000)./1.884);
% 
% % legend, and labels
% xlabel('Time (s)');
% legend({'PTO speed from data (rpm)', 'engine speed (rpm)', 'engine speed / PTO-ratio 1.8840 (rpm)'}, 'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds
% 
% 
% %% plot rear hitch position, PTO speed from data
% 
% figure
% yyaxis left;
% 
% plot(time_segment, PTO_speed(10000:15000), 'b-'); % PTO Speed in blue
% ylabel('PTO Speed (rpm)');
% ylim([0, max(PTO_speed)*1.5])
% set(gca, 'YColor', 'k'); % Set the y-axis color to black
% hold on
% yyaxis right;
% ylim([0, max(RearHitchPosition)*1.1])
% set(gca, 'YColor', 'k'); % Set the y-axis color to black
% plot(time_segment, RearHitchPosition(10000:15000));
% ylabel('Rear Hitch Position (%)');
% 
% % legend, and labels
% xlabel('Time (s)');
% legend({'PTO speed from data (rpm)', 'Rear Hitch Position (%)'}, 'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds
% 
% %% Plot PTO power, total motor power
% 
% figure
% 
% plot(time_segment, P_PTO(10000:15000), 'b-'); % PTO Speed in blue
% ylabel('Power (kW)');
% set(gca, 'YColor', 'k'); % Set the y-axis color to black
% hold on
% plot(time_segment, P(10000:15000));
% 
% 
% % legend, and labels
% xlabel('Time (s)');
% legend({'PTO power (kW)', 'engine power (kW)'}, 'Location', 'best');
% 
% % Add grid for better readability
% grid on;
% xlim([0, 500]); % Adjust x-axis range to 0 to 500 seconds
% 
% %% plot F_tractive (Renius) and F_gravity + F_implement for time segment
% 
% % Calculate F_implement (cleaned values)
% F_implement = power_RearHitch./speedOverGround.*1000;
% 
% % Calculate gravitational force (N)
% F_gravity = m * g .* sin(theta); 
% 
% figure
% plot(time_segment, F_gravity(10000:15000) + F_implement(10000:15000))
% hold on
% plot(time_segment, F_tractive_kappa(10000:15000));
% 
% legend({'Resistance Force (Gravity + Implement)', 'Tractive Force (F_T)'});
% 
% xlabel('Time (s)'); 
% ylabel('Force (N)');
% 
% grid on
% xlim([0, 500])
% 
% 
% %% plot heatmap
% 
% % Step 1: Load data
% 
% % Combine all speeds and forces from all cycles
% speed_data = cycle.speed(:);
% force_data = cycle.force(:);
% 
% % Step 2: Define grid for heatmap
% x_length = 30;  % Number of bins for speed
% y_length = 30;  % Number of bins for force
% speed_bins = linspace(0, 30, x_length);  % Speed range: 0 to 30 km/h
% force_bins = linspace(0, 35000, y_length);  % Force range: 0 to 35,000 N
% 
% % Initialize the frequency map
% frq = zeros(y_length, x_length);
% 
% % Populate the frequency map based on the data
% for i = 1:length(speed_data)
%     [~, speed_idx] = min(abs(speed_bins - speed_data(i)));
%     [~, force_idx] = min(abs(force_bins - force_data(i)));
%     frq(force_idx, speed_idx) = frq(force_idx, speed_idx) + 1;
% end
% 
% % Step 3: Clean and prepare data for visualization
% % Set the load point at (0,0) to max frequency for scaling
% frq(1, 1) = max(frq(:));
% 
% % Apply logarithmic scaling for better visualization
% frq_log = log(frq + 1);  % Avoid log(0) by adding 1
% 
% % Step 4: Create heatmap and histograms
% figure('Position', [100, 100, 1300, 800]);  % Adjust figure size
% 
% % Speed histogram (top)
% subplot('Position', [0.1, 0.8, 0.8, 0.1]);
% histogram(speed_data, 'BinEdges', speed_bins, 'Normalization', 'pdf', 'FaceColor', 'b');
% xlim([0 30]);
% set(gca, 'XTick', [], 'YTick', []);
% 
% % Heatmap (center)
% subplot('Position', [0.1, 0.2, 0.8, 0.6]);
% contourf(speed_bins, force_bins / 1000, frq_log, 'LineStyle', 'none');
% colormap(jet);
% colorbar('Location', 'southoutside', 'Ticks', [0, max(frq_log(:))], 'TickLabels', {'Low', 'High'});
% xlabel('Tractor Speed (km/h)');
% ylabel('Force (kN)');
% title('Load Point Heatmap');
% 
% % Force histogram (right)
% subplot('Position', [0.9, 0.2, 0.05, 0.6]);
% histogram(force_data / 1000, 'BinEdges', force_bins / 1000, 'Orientation', 'horizontal', 'Normalization', 'pdf', 'FaceColor', 'r');
% ylim([0 35]);
% set(gca, 'XTick', [], 'YTick', []);
% 
% %%
% % Power histogram
% figure;
% histogram(cycle.power, 'BinWidth', 5, 'FaceColor', [0.2 0.6 0.8], 'EdgeColor', 'k');
% 
% % Add labels and title
% xlabel('Power (kW)', 'FontSize', 11, 'FontName', 'Arial');
% ylabel('Frequency', 'FontSize', 11, 'FontName', 'Arial');
% title('Distribution of Power', 'FontSize', 11, 'FontName', 'Arial');
% 
% % Adjust figure size (width = 8 cm, proportional height)
% set(gcf, 'Units', 'centimeters', 'Position', [5, 5, 8, 6]);
% 
% % grid
% grid on;
% 
% % Ensure axis tick labels use Arial
% ax = gca;
% ax.FontSize = 11;
% ax.FontName = 'Arial';
% 
% end
