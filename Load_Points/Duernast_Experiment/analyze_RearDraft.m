clear;

load('C:\Users\lukas\MAEtraktoren\05__Matlab_Code\Load_Points\Duernast_Experiment\16.mat')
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

s = ((wheel_speed - ground_speed) ./ wheel_speed);

% kappa with Bn
Bn = 9; %15 = soft, 40 = firm
kappa = 0.88*(1-exp(-0.08*Bn))*(1-exp(-7*s)) - (1/Bn + 0.5*s/sqrt(Bn));

% s = s*100;
% kappa = 2.205 * 10^-6 .* s.^3 - 4.206 * 10^-4 .* s.^2 + 0.02591 .* s + 0.005; % Renius model for loamy sand (moist)

F_weight = 9.81 * 6380;
 
F_tractive_kappa = -kappa .* F_weight; % Tractive force (N)
F_tractive_kappa(F_tractive_kappa>500000)=0;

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
plot(s_sorted, rear_draft_sorted);
xlabel('Slip (s)');
ylabel('Rear Draft (kN)');
title('Rear Draft vs. Slip');
grid on;

% Optional: Adjust axes limits (e.g., for slip 0 to 1)
xlim([0 1]);