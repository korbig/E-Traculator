clearvars -except fitted_kappa VEH
load('16.mat');
%data=readtable('T020_Schlupf_längs_RH100.csv');
vars=who; 
% Assign ground_speed dynamically
GroundBasedMachineSpeed = vars(contains(vars, 'GroundBasedMachineSpeed'));
if numel(GroundBasedMachineSpeed) == 1
    groundSpeedData = eval(GroundBasedMachineSpeed{1});
    GroundBasedMachineSpeed = groundSpeedData;
else
    error('Either no variable or multiple variables containing "GroundBasedMachineSpeed" were found.');
end

% Assign wheel_speed dynamically
WheelBasedMachineSpeed = vars(contains(vars, 'WheelBasedMachineSpeed'));
if numel(WheelBasedMachineSpeed) == 1
    wheelSpeedData = eval(WheelBasedMachineSpeed{1});
    WheelBasedMachineSpeed = wheelSpeedData;
else
    error('Either no variable or multiple variables containing "WheelBasedVehicleSpeed" were found.');
end

% Assign rear_draft dynamically
F_RearDraft_N = vars(contains(vars, 'RearDraft'));
if numel(F_RearDraft_N) == 1
    F_RearDraft_N = - (eval(F_RearDraft_N{1})+2500); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "RearDraft" were found.');
end

% Assign rear_draft dynamically
n = vars(contains(vars, 'EngSpeed')); 
n=n(7);
if numel(n) == 1
    n = eval(n{1}); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "EngSpeed" were found.');
end

% Assign rear_draft dynamically
T_percent = vars(contains(vars, 'ActualEngPercentTorque'));
if numel(T_percent) == 1
    T_percent = eval(T_percent{1}); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "ActualEngPercentTorque" were found.');
end

% Assign rear_draft dynamically
T_ref = vars(contains(vars, 'EngReferenceTorque'));
if numel(T_ref) == 1
    T_ref = double(eval(T_ref{1})); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "EngReferenceTorque" were found.');
end

% Assign rear_draft dynamically
dist_cycle = vars(contains(vars, 'GroundBasedMachineDistance'));
if numel(dist_cycle) == 1
    dist_cycle = eval(dist_cycle{1}); % No adjustments needed for rear_draft
else
    error('Either no variable or multiple variables containing "GroundBasedMachineDistance" were found.');
end


% Tire
CI_f=450; % Wet soft or loose sandy soils S.31
tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
CI_r=CI_f*(1+1.8*exp(-0.11*tire_f(6))); % Multi Pass Brixius
tire_r=VF650I60R38(CI_r); %Rear Tire

% Vehicle
split_r_f = 4060/6380; 
VEH.m_kg=6380; %mass
VEH.fw_lead=1.0369;
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; 
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000; 
%Motor Power
T = T_ref(1) .* T_percent ./ 100;
P = (T .* n .* (2 * pi) / (60 * 1000)); % Power (kW)
distance = imresize(dist_cycle-dist_cycle(1), [1, length(T)]);
d=dist_cycle-dist_cycle(1);
% kappa Model
sl_f = (WheelBasedMachineSpeed - GroundBasedMachineSpeed) ./ WheelBasedMachineSpeed;
sl_f((isinf(sl_f) | isnan(sl_f) | sl_f < 0) == 1)=0;

sl_r = (WheelBasedMachineSpeed./VEH.fw_lead - GroundBasedMachineSpeed) ./ (WheelBasedMachineSpeed./VEH.fw_lead);
sl_r((isinf(sl_r) | isnan(sl_r) | sl_r < 0) == 1)=0;
[kr, rhor] = tire_model(VEH.Fwr_kN, sl_r, tire_r);
[kf, rhof] = tire_model(VEH.Fwf_kN, sl_f, tire_f);
P_Driving_W = (VEH.Fwr_kN.* (kr + rhor)+VEH.Fwf_kN.* (kf + rhof)) * 2 .* WheelBasedMachineSpeed;
%kappa measured 
P_Experiment_W = (fitted_kappa(sl_f)'+0.08)*(VEH.m_kg*9.81/1000).* WheelBasedMachineSpeed;
%rear draft
%F_RearDraft_N=-DG120_RearDraft;
P_RearDraft_kW=[F_RearDraft_N 0]/1000.* GroundBasedMachineSpeed;
%Visualization
plot(d,P_Driving_W); hold on
%plot(d,P_Driving_W./0.76+4.5);
%plot(d,P_Experiment_W./0.76+4.5)
plot(d,P_RearDraft_kW)
%plot(d,(P_RearDraft_kW+2*(rhor*VEH.Fwr_kN+rhof*VEH.Fwf_kN).*WheelBasedMachineSpeed)*1/0.76+4.5)
plot(distance,P,'k')
xlim([0,22]); ylim([0 30]); xlabel('Distance [m]'); ylabel('Power [kW]'); grid on

yyaxis right;
plot(d,sl_f); ylabel('Slip')
%legend('Driving Power from slip (kappa+rho, model)','Driving Power from slip (kappa+rho, model) at motor','Driving Power from slip (kappa+rho, measured) at motor','Rear Draft Power','P Rear Draft + Rolling Resistance Power (model) at Motor','Motor Power','Slip')
legend('Driving Power from slip (kappa+rho)','Rear Draft Power (measured)','Motor Power (measured)','Slip (measured)')