load('20.mat');
data=readtable('T020_Schlupf_längs_RH100.csv');

% Tire
CI= 400; % Soil
tire_r=VF650I60R38(CI); %Rear Tire
tire_f=Front_540I65R24(CI); %Front Tire
% Vehicle
split_r_f = 2320/4060; 
VEH.m_kg=6380; %mass
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; 
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000; 
%Motor Power
n=DG56_EngSpeed;
T_percent=DG57_ActualEngPercentTorque;
T_ref=double(DG208_EngReferenceTorque);
T = T_ref(1) .* T_percent ./ 100;
P = (T .* n .* (2 * pi) / (60 * 1000)); % Power (kW)
distance = imresize(DG114_GroundBasedMachineDistance-DG114_GroundBasedMachineDistance(1), [1, length(T)]);
d=DG114_GroundBasedMachineDistance-DG114_GroundBasedMachineDistance(1);
% kappa Model
sl = (DG106_WheelBasedMachineSpeed - DG113_GroundBasedMachineSpeed) ./ DG106_WheelBasedMachineSpeed;
sl((isinf(sl) | isnan(sl) | sl < 0) == 1)=0;
[kr, rhor] = tire_model(VEH.Fwr_kN, sl, tire_r);
[kf, rhof] = tire_model(VEH.Fwf_kN, sl, tire_f);
P_Driving_W = (VEH.Fwr_kN.* (kr + rhor)+VEH.Fwf_kN.* (kf + rhof)) * 2 .* DG106_WheelBasedMachineSpeed;
%kappa measured 
P_Experiment_W = (fitted_kappa(sl)'+0.08)*(VEH.m_kg*9.81/1000).* DG106_WheelBasedMachineSpeed;
%rear draft
F_RearDraft_N=-DG120_RearDraft;
P_RearDraft_kW=F_RearDraft_N/1000.* DG106_WheelBasedMachineSpeed;
%Visualization
plot(d,P_Driving_W); hold on
plot(d,P_Experiment_W)
plot(d,P_RearDraft_kW)
plot(distance,P)
legend('Driving Power from slip (kappa+rho model)','Driving Power from slip (kappa+rho measured)','Rear Draft Power','Motor Power')
xlim([0,30]); xlabel('Distance [m]'); ylabel('Power [kW]')