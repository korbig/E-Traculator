% In this script, the results from the rear draft experiment are compared to the calculated
% net traction force
% 
% clear;

load('Load_Points\Duernast_Experiment\20.mat')
% Get all variable names in the workspace
vars = who;

% Assign ground_speed dynamically
groundSpeedVar = vars(contains(vars, 'GroundBasedMachineSpeed'));
if numel(groundSpeedVar) == 1
    groundSpeedData = eval(groundSpeedVar{1});
    ground_speed = groundSpeedData * 3.6;
else
    error('Either no variable or multiple variables containing "GroundBasedMachineSpeed" were found.');
end

% Assign wheel_speed dynamically
wheelSpeedVar = vars(contains(vars, 'WheelBasedVehicleSpeed'));
if numel(wheelSpeedVar) == 1
    wheelSpeedData = eval(wheelSpeedVar{1});
    wheel_speed = wheelSpeedData;
else
    error('Either no variable or multiple variables containing "WheelBasedVehicleSpeed" were found.');
end

% Assign rear_draft dynamically
rearDraftVar = vars(contains(vars, 'RearDraft'));
if numel(rearDraftVar) == 1
    rear_draft = eval(rearDraftVar{1}); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "RearDraft" were found.');
end

% Adjust lengths to match
minLength = min([length(ground_speed), length(wheel_speed), length(rear_draft)]); % Find the shorter length
ground_speed = ground_speed(1:minLength);                  % Truncate ground_speed
wheel_speed = wheel_speed(1:minLength);                    % Truncate wheel_speed
rear_draft = rear_draft(1:minLength);
rear_draft = rear_draft + 2500;

s = ((wheel_speed - ground_speed) ./ wheel_speed);


% kappa with Bn
Bn = 25; %15 = soft, 40 = firm
kappa = 0.88*(1-exp(-0.08*Bn))*(1-exp(-7*s)) - (1/Bn + 0.5*s/sqrt(Bn));
kappa(kappa<0) = 0;

s_Lukas = s*100;
kappa_Lukas = 2.205 * 10^-6 .* s_Lukas.^3 - 4.206 * 10^-4 .* s_Lukas.^2 + 0.02591 .* s_Lukas + 0.005; % Renius model for loamy sand (moist)

F_weight = 9.81 * 6380;
 
F_tractive_kappa = -kappa .* F_weight; % Tractive force (N)
F_tractive_kappa(F_tractive_kappa>500000)=0;

F_tractive_kappa_Lukas = -kappa_Lukas .* F_weight;

rho = (1.2/Bn)+(0.5.*s)./(sqrt(Bn)) + 0.03; % Rolling resistance coefficient, from Renius p. 31
%rho = ones(1,minLength)*0.15;
F_roll_resistance = rho .* F_weight; % Rolling resistance force (N)

figure
plot(rear_draft/1000)
hold on
F_tractive_kappa = movmean(F_tractive_kappa, 20);
plot (F_tractive_kappa/1000)
ylim([-20 20])
xlabel ('Time')
ylabel ('Force(kN)')
legend ('Rear Draft signal', 'Net traction (from kappa)');



% Sort slip values and rearrange rear_draft accordingly
[s_sorted, idx] = sort(s);
rear_draft_sorted = -smooth(rear_draft(idx)/1000);

% Plot the data
figure;
Bn_r = 30.1; % Fendt 314 
F_weight_r_N = 39828.6; % Fendt 314 
Bn_f = 27.4; % Fendt 314 
F_weight_f_N = 22759.2; % Fendt 314 






kappa_plot_r = 0.88 .* (1 - exp(-0.08 .* Bn_r)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_r + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_r));
kappa_plot_f = 0.88 .* (1 - exp(-0.08 .* Bn_f)) .* (1 - exp(-7 .* linspace(0, 1, 1000))) - ...
          (1 / Bn_f + 0.5 .* linspace(0, 1, 1000) ./ sqrt(Bn_f));
plot(linspace(0, 1, 1000), (kappa_plot_r.*F_weight_r_N+kappa_plot_f.*F_weight_f_N)/1000)
hold on

scatter(s_sorted, rear_draft_sorted, 'x','k');
xlabel('Wheel Slip (Rear Axle)');
ylabel('Force (kN)');
title('Rear Draft vs. Slip');
grid on;

% Adjust axes limits 
xlim([0 1]);
ylim([-1 45])
legend('Net Traction Force', 'Rear Draft Signal', 'Location', 'best');

% For 16.mat:
% n = DG46_EngSpeed; % Engine speed (RPM)
% T_percent = DG47_ActualEngPercentTorque; % Engine torque (%)
% T_ref = DG286_EngReferenceTorque; % Engine reference torque (Nm)

% For 20.mat:
 n = DG56_EngSpeed; % Engine speed (RPM)
 T_percent = DG57_ActualEngPercentTorque; % Engine torque (%)
 T_ref = DG208_EngReferenceTorque; % Engine reference torque (Nm)

T = T_percent * 650/100;
% speed_over_ground = data.SpeedOverGround__m_s_; % Speed over ground of tractor (m/s)
% wheel_based_speed = data.WheelBasedVehicleSpeed__km_h_;
P = T .* n .* (2 * pi) / (60 * 1000); % Motor Power (kW)
P = P(1:10:end);
P_aux = ones(1, minLength)*4.5;
%P = P - 4; % 4kW auxiliary power
%P=P*0.76; % Efficiency of CVT Transaxle for low speeds, Renius p. 139

eff_transmission = 0.76; % Renius p. 139
figure
tiledlayout(4,1)
nexttile
plot(P);
hold on
%plot(P_aux)
P_reardraft =  -rear_draft.*wheel_speed/3.6/1000/eff_transmission;
P_kappa = -F_tractive_kappa.*wheel_speed/3.6/1000/eff_transmission;
P_kappa_lukas = -F_tractive_kappa_Lukas.*wheel_speed/3.6/1000/eff_transmission;
P_rho = F_roll_resistance.*wheel_speed/3.6/1000/eff_transmission;
P_rho(isnan(P_rho))=0;
%plot(P_reardraft);
%plot(P_kappa+P_rho)
plot(P_reardraft+P_rho+P_aux)
ylim([0 50])
ylabel('Power (kW)')
legend ('Motor Power', 'Auxiliary Power + Rear Draft Power + Rolling Resistance Power');

nexttile
plot(P_aux)
hold on
plot(P_reardraft*eff_transmission);
plot(P_rho*eff_transmission)
ylim([0 15])
ylabel('Power (kW)')
legend ('Auxiliary Power', 'Rear Draft Power', 'Rolling Resistance Power');

nexttile
plot(wheel_speed);
hold on
plot(ground_speed);
ylabel('Speed (km/h)')

yyaxis right
ylim([0 1])
ylabel('wheel slip')
plot(s)
legend ('Wheel speed (km/h)', 'Ground speed (km/h)', 'Wheel slip')

nexttile
plot(P_kappa)
hold on
plot(P_kappa_lukas)
plot(P_reardraft*eff_transmission)
ylim([0 50])
legend ('Net Traction Power (Bn=20)', 'Net Traction Power (Lukas)', 'Rear Draft Power')


% Adjust the time vector based on 10 Hz sampling rate
time = (0:length(wheel_speed)-1) / 10; % time vector in seconds

% Filter data to show only the segment starting from 30 seconds
start_time = 30; % Specify the starting time
idx = time >= start_time; % Logical index for time >= 30

% Filter data using the index
time_segment = time(idx); % Filtered time
wheel_speed_segment = wheel_speed(idx); % Filtered wheel speed
ground_speed_segment = ground_speed(idx); % Filtered ground speed
s_segment = s(idx); % Filtered wheel slip
rear_draft_segment = rear_draft(idx); % Filtered rear draft

% Adjusted time for display purposes
adjusted_time = time_segment - start_time; % Shift time so it starts at 0

% Plot the filtered data
tiledlayout(2, 1)

% First plot: Wheel speed, Ground speed, and Wheel slip
nexttile
plot(adjusted_time, wheel_speed_segment, 'DisplayName', 'Wheel speed (km/h)');
hold on
plot(adjusted_time, ground_speed_segment, 'DisplayName', 'Ground speed (km/h)');
ylabel('Speed (km/h)');

yyaxis right
ax = gca; % Get the current axes
ax.YAxis(2).Color = 'k'; % Set the right y-axis color to black
ylim([0 1]);
ylabel('Wheel slip');
plot(adjusted_time, s_segment, 'DisplayName', 'Wheel slip');
legend('Location', 'best');
grid on;

% Set x-axis limits and labels
xlim([0 110]); % Display x-axis from 0 to 110 seconds

% Second plot: Rear draft signal
nexttile
plot(adjusted_time, -rear_draft_segment / 1000, 'DisplayName', 'Rear Draft Signal (kN)');
ylim([-1 20]);
xlabel('Time (s)');
ylabel('Force (kN)');
legend('Location', 'best');
grid on;

% Set x-axis limits and labels
xlim([0 110]); % Display x-axis from 0 to 110 seconds
