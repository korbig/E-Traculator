%% Longitudinal Simulation initialization
% Settings
start_sim=0; % Simulate Simulink
PostP=0; % Post Process 
% Simulation Parameter
step_size=0.001; % Simulation step size
motor_design=1; %0 for CM, 1 for AN
topo_sim=2;
Imp.m_kg=0;
Imp.transport=0;
Imp.Cr=0;
%% Tractor dimensions
split_r_f=4060/6380;
VEH.COG_e=nan; % distance COG<->front axle
VEH.IMP_b=nan; % verticle distance to implement
VEH.WB_a=nan;% Wheel Base
VEH.m_kg=6380;%4280;%7500;%
VEH.Fwr_kN=split_r_f*0.5*VEH.m_kg*9.81/1000; % Fendt 211 (https://api.fendt.com/techdata/AU/en/1152980/Fendt-200-Vario) Leergewicht
VEH.Fwf_kN=(1-split_r_f)*0.5*VEH.m_kg*9.81/1000;
VEH.multi_pass_factor = 2320/4060 * 1.312/1.742; % measured weight distribution of Fendt 314;: mf/mr *df/dr
VEH.lead_fw=1.0369; % Matteti
%% Tire Soil Parameters
% CI_f=450; % Wet soft or loose sandy soils S.31
% Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
% CI_r=CI_f*(1+1.8*exp(-0.11*Tire_f(6))); % Multi Pass Brixius
% 
% Tire_r=VF650I60R38(CI_r); %Rear Tire
% 
% % Tire_r=Rear_420I85R30(CI);
% % Tire_f=Front_320I85R20(CI);
% 
% tire_diam_r=Tire_r(2);
% tire_diam_f=Tire_f(2);
% VEH.Inertia_r=0.5*(tire_diam_r/2)^2*(120+65); % Test Inertia
%% Implement
Imp.b_ref=3;
Imp.b=1.5;
%% evironment
rho_air=1.225; % air density
cw_A= 5; %like truck
%% Simulation Pipeline

if topo==1 % Adjustments for central motor
    motor_design=0;
    topo_sim=2;
    TM_r=TM; 
    TM_f=TM;
    FD_r=FD;
    FD_f=FD;
    shift_map_r=shift_map;
    shift_map_f=shift_map;
    motor_r=motor_central;
    motor_f=motor_central;
    motor_f.T_max=motor_f.T_max*0; %Set max torque to zero, so virtual front motor doesnt work
end
if n_i==1&&length(TM_r.eff_DT(1,1,:))==1 % needed if only 1 gear step is calculated (copy from first gear)
    TM_r.eff_DT(:,:,2)=TM_r.eff_DT;
    TM_r.T_WH(:,2)=TM_r.T_WH;
    TM_r.n_WH(:,2)=TM_r.n_WH;
end
try
   if length(TM_f.T_WH(1,1))==1&&length(TM_f.eff_DT(1,1,:))==1
    TM_f.eff_DT(:,:,2)=TM_f.eff_DT;
    TM_f.T_WH(:,2)=TM_f.T_WH;
    TM_f.n_WH(:,2)=TM_f.n_WH;
   end
end
if operation=="ReferenceCycle_Mowing_110_kW"
  CI_f=1300;
  Imp.b=8.3;
end
if operation=="ReferenceCycle_Seeding_110_kW"
  CI_f=450; 
  Imp.b=3;
end
if operation=="ReferenceCycle_DiscHarrow_110_kW"
  CI_f=1300; 
  Imp.b=3;
end
if operation=="ReferenceCycle_Fertilizing_110_kW"
  CI_f=700; 
  F_RearDraft_N=zeros(length(cycle.speed),1);
  Imp.b=25;
end
if operation=="ReferenceCycle_Transport_110_kW"
  CI_f=2000; 
  F_RearDraft_N=zeros(length(cycle.speed),1);
  Imp.transport=1;
  Imp.m_kg=17000-VEH.m_kg;
  Imp.Cr=0.1;
end
%% Tire Parameters
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN); %Front Tire
CI_r=CI_f*(1+1.8*exp(-0.11*Tire_f(6))); % Multi Pass Brixius
Tire_r=VF650I60R38(CI_r);
tire_diam_r=Tire_r(2);
tire_diam_f=Tire_f(2);

VEH.Inertia_f=0.5*(tire_diam_f/2)^2*(120+65); % Zylinder Formular
VEH.Inertia_r=0.5*(tire_diam_r/2)^2*(120+65);
%% Cycle
s_m=cycle.distance_m([true; abs(diff(cycle.distance_m)) > 0.01]);
s_m=s_m-s_m(1);
F_RearDraft_N=cycle.RearDraft_N([true; abs(diff(cycle.distance_m)) > 0.01]);%*imp_factor;%*Imp.b/Imp.b_ref;%*50/112;
F_RearDraft_N(F_RearDraft_N>0)=0;
Status=cycle.rear_hitch_working_numeric([true; abs(diff(cycle.distance_m)) > 0.01]);
v_mIs=cycle.speed_over_ground_kmh([true; abs(diff(cycle.distance_m)) > 0.01])/3.6;%*vel_factor;
h_m=cycle.altitude_m([true; abs(diff(cycle.distance_m)) > 0.01]);
v_wheel_mIs=cycle.speed([true; abs(diff(cycle.distance_m)) > 0.01])./3.6;

alpha= [0;atan(smooth(diff(h_m)) ./ smooth(diff(s_m)))]; % gradient
Slip= slip(smooth(v_wheel_mIs),smooth(v_mIs)); %slip front rear: ./VEH.lead_fw
n_r_sim=n_r_load([true; abs(diff(cycle.distance_m)) > 0.01]);
T_r_sim=T_r_load([true; abs(diff(cycle.distance_m)) > 0.01]);

% [k, rho] = tire_model(VEH.Fwr_kN, Slip, Tire_r);
% T_Driving_Nm = cos(alpha) * VEH.Fwr_kN*1000 *tire_diam_r/2 .* (k + rho);
%T_r_sim=T_Driving_Nm;

%% Simulation of System
if start_sim==1
    out=sim(Longitudinal_sim);
end
if PostP==1
    LDS_PostP
end
