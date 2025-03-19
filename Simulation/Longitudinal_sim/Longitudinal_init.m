%% Longitudinal Simulation initialization
% initialize Longitudinal_sim.slx
%% Simulation settings
start_sim=0; % Simulate Simulink
PostP=0; % Post Process 
step_size=0.001; % Simulation step size
motor_design=1; %0 for CM, 1 for AN
v_max_gear1_kmIh=15;% shifting in 2. gear over 15 km/h
topo_sim=2;
Imp.m_kg=0;
Imp.transport=0;
Imp.Cr=0;
%% Central Motor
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
%% Cycle specific parameter
if operation=="ReferenceCycle_Mowing_110_kW"
  F_RearDraft_N=cycle.RearDraft_N([true; abs(diff(cycle.distance_m)) > 0.01]);%*imp_factor;%*Imp.b/Imp.b_ref;%*50/112;
  CI_f=1200;
  Imp.b=8.3;
end
if operation=="ReferenceCycle_Seeding_110_kW"
  F_RearDraft_N=cycle.RearDraft_N([true; abs(diff(cycle.distance_m)) > 0.01]);%*imp_factor;%*Imp.b/Imp.b_ref;%*50/112;
  CI_f=450; 
  Imp.b=3;
end
if operation=="ReferenceCycle_DiscHarrow_110_kW"
  F_RearDraft_N=cycle.RearDraft_N([true; abs(diff(cycle.distance_m)) > 0.01]);%*imp_factor;%*Imp.b/Imp.b_ref;%*50/112;
  CI_f=900; 
  Imp.b=3;
end
if operation=="ReferenceCycle_Fertilizing_110_kW"
  CI_f=700; 
  F_RearDraft_N=zeros(length(cycle.speed([true; abs(diff(cycle.distance_m)) > 0.01])),1);
  Imp.b=25;
end
if operation=="ReferenceCycle_Transport_110_kW"
  CI_f=1800; 
  F_RearDraft_N=zeros(length(cycle.speed([true; abs(diff(cycle.distance_m)) > 0.01])),1);
  Imp.transport=1;
  Imp.m_kg=17000-VEH.m_kg;
  Imp.Cr=0.1;
  Imp.b=0;
end
%% Load Tractor 
tractor_config;
%% Load cycle
s_m=cycle.distance_m([true; abs(diff(cycle.distance_m)) > 0.01]);
s_m=s_m-s_m(1);
F_RearDraft_N=smooth((F_RearDraft_N+4200)*1.82); % scale rear draft accordingly
F_RearDraft_N(F_RearDraft_N>0)=0;
Status=cycle.rear_hitch_working_numeric([true; abs(diff(cycle.distance_m)) > 0.01]);
v_mIs=cycle.speed_over_ground_kmh([true; abs(diff(cycle.distance_m)) > 0.01])/3.6;%*vel_factor;%*vel_factor;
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
