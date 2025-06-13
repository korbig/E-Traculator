%% Longitudinal Post Process
clear lds
filter=1; % Filter results
%% Load Results from Simulink Model
% rear wheel
lds.n_r_load=out.n_r_load(1:filter:end);
lds.motor_load_r.T(1,:)=out.mot_load_r_T_Nm(1:filter:end);
lds.motor_load_r.T(lds.motor_load_r.T<0)=0;
lds.motor_load_r.n(1,:)=out.mot_load_r_n_1Imin(1:filter:end);
lds.mot_load_r_eff=out.mot_load_r_eff(1:filter:end);
lds.T_r_load= out.T_r_load(1:filter:end);
lds.T_r_load(lds.motor_load_r.T<=0)=0;
lds.gear_r=squeeze(out.gear_r(1:filter:end));
lds.v_COG_mIs=out.v_COG_mIs(1:filter:end);
lds.slip_r=out.slip_r(1:filter:end);
lds.kappa_r=out.kappa_r(1:filter:end);
lds.rho_r=out.rho_r(1:filter:end);

%front wheel
lds.motor_load_f.T(1,:)=out.mot_load_f_T_Nm(1:filter:end);
lds.motor_load_f.T(lds.motor_load_f.T<0)=0;
lds.motor_load_f.n(1,:)=out.mot_load_f_n_1Imin(1:filter:end);
lds.mot_load_f_eff=out.mot_load_f_eff(1:filter:end);
lds.T_f_load=out.T_f_load(1:filter:end);
lds.T_f_load(lds.motor_load_r.T<=0)=0;
lds.n_f_load=out.n_f_load(1:filter:end);
lds.slip_f=out.slip_f(1:filter:end);
lds.kappa_f=out.kappa_f(1:filter:end);
lds.rho_f=out.rho_f(1:filter:end);
lds.T_f_gross_Nm=out.T_f_gross_Nm(1:filter:end);
% CM
lds.T_CM_load=out.T_CM_load(1:filter:end);
lds.T_f_CM_load=out.T_f_CM_load(1:filter:end);
lds.T_f_CM_load(lds.motor_load_r.T<=0)=0;

% vehicle
lds.time_s=out.time_s(1:filter:end);
lds.working=out.working(1:filter:end);
lds.dist_m=out.s_COG_m;
lds.throttle=out.throttle(1:filter:end);

% Resistance Forces
lds.F_air_N=out.F_air_N(1:filter:end);
lds.F_roll_N=out.F_roll_N(1:filter:end);
lds.F_RearDraft_N=out.F_RearDraft_N(1:filter:end);
lds.sum_F_res_N=movmean(out.sum_F_res_N(1:filter:end),10);
lds.F_work_N=out.F_work_N(1:filter:end);
lds.F_work_N(lds.F_work_N<=0)=0;
%% PTO static simulation
% PTO Simulation
PTO_simulation;
PTO_Power_kW=motor_load_PTO.P;%*imp_factor;%*vel_factor; % Add factor for velocity/ Implement Variation
PTO_Power_kW(isnan(PTO_Power_kW))=0;
PTO_Energy_kWh=sum(PTO_Power_kW(1:1/timestep:end))/3600;
%% Calculate field size
field_dist_m=trapz(lds.time_s,lds.v_COG_mIs.*lds.working);
Area_ha=field_dist_m(end)*Imp.b/10000;
if operation=="ReferenceCycle_Fertilizing_110_kW"
    Area_ha=lds.dist_m(end)*Imp.b/10000;
end
%% Calculate motor power & energy at every time step
lds.motor_load_r.P = lds.motor_load_r.T.* lds.motor_load_r.n*2*pi/(60*1000); % rear motor power 
lds.motor_load_f.P = lds.motor_load_f.T.* lds.motor_load_f.n*2*pi/(60*1000); % front motor power
if topo ==1; % CM total power calculation
    lds.motor_load_r.P=2*(lds.T_r_load.* lds.n_r_load*2*pi/(60*1000)+(1./VEH.eff_transfercase).*lds.T_f_CM_load.* lds.n_f_load*2*pi/(60*1000)).*(1./lds.mot_load_r_eff); 
end
%E drive:
E_motor_trac_kWh=trapz(lds.time_s, lds.motor_load_r.P(:)+lds.motor_load_f.P(:))./3600;
%E battery: 
integral_E = (E_motor_trac_kWh + PTO_Energy_kWh)/(1-0.137);  % PTO + Drive * Auxilaries 

if out.stop_r(end) == 1 
       integral_E=100000;E_motor_trac_kWh= 100000;%Assign Consumed Energy = 100000 if load point cannot be reached in any of the gears, Drivetrain configuration not possible
       Area_ha=0;
end
if topo==1
    lds.T_f_load=lds.T_f_CM_load; % 
end
Prod_kwHIha=integral_E(end)/Area_ha ; % Areal Energy
Timeliness_hIha=(lds.time_s(end)/3600)/Area_ha; % Productivity 
%% Calculate Drivetrain Efficiency
lds.P_f_load_kW=lds.T_f_load.* lds.n_f_load*2*pi/(60*1000); % front wheel load
lds.P_r_load_kW=lds.T_r_load.* lds.n_r_load*2*pi/(60*1000); % rear wheel load
lds.E_wheels_kWh = trapz(lds.time_s, lds.P_f_load_kW*2+lds.P_r_load_kW*2)./3600; % total wheel energy
lds.eta_DT=lds.E_wheels_kWh/E_motor_trac_kWh;  % DE, Drivetrain efficiency
% lds.eta_DT=trapz(lds.time_s, lds.motor_load_f.P(:).*lds.mot_load_f_eff+lds.motor_load_r.P(:).*lds.mot_load_r_eff)/trapz(lds.time_s, lds.motor_load_f.P(:)+lds.motor_load_r.P(:));
%% Calculate Tractive Efficiency
lds.eta_r_T=lds.kappa_r(lds.motor_load_r.T>=0)./(lds.kappa_r(lds.motor_load_r.T>=0)+lds.rho_r(lds.motor_load_r.T>=0)).*(1-lds.slip_r(lds.motor_load_r.T>=0)); % TE rear
lds.eta_f_T=lds.kappa_f(lds.motor_load_r.T>=0)./(lds.kappa_f(lds.motor_load_r.T>=0)+lds.rho_f(lds.motor_load_r.T>=0)).*(1-lds.slip_f(lds.motor_load_r.T>=0)); % TE front
lds.eta_r_T=min(1, max(-1, lds.eta_r_T)); % filter 
lds.eta_f_T=min(1, max(-1, lds.eta_f_T)); % filter
lds.mean_eff_r_T=trapz(lds.time_s,lds.P_r_load_kW.*lds.eta_r_T)./trapz(lds.time_s,lds.P_r_load_kW); % mean rear TE
lds.mean_eff_f_T=trapz(lds.time_s,lds.P_f_load_kW.*lds.eta_f_T)./trapz(lds.time_s,lds.P_f_load_kW); % mean front TE
lds.eta_TE=(trapz(lds.time_s,lds.F_work_N.*lds.v_COG_mIs/1000)./3600)./lds.E_wheels_kWh; % tractive efficiency 
%% Calculate Total Efficiency
lds.eta_res= (trapz(lds.time_s,lds.sum_F_res_N.*lds.v_COG_mIs/1000)./3600)/E_motor_trac_kWh; % mean eff of resistance forces 
lds.eta_total= (trapz(lds.time_s,lds.F_work_N.*lds.v_COG_mIs/1000)./3600)/E_motor_trac_kWh; % PDE
%% VISUALIZE LDS
%%%
% vis_load_cycle(cycle, operation)  
% %vis_load_cycle_power_comparison(cycle, operation, lds.T_r_load, T_f_load, lds.n_r_load, n_f_load)
% vis_mot_eff(motor_r, 'rear')  
% vis_inv_eff(motor_r, inverter_r, 'rear') 
% vis_drivetrain_eff(motor_r, TM_r, 'rear')
% vis_transm_eff(TM_r, motor_r, 1)
% vis_gears_load_at_tire(motor_r, TM_r, FD_r.i, tire_diam_r, lds.v_COG_mIs*3.6, lds.T_r_load, topo, shift_map_r, 'rear')
% vis_motor_load(TM_r, motor_r, lds.motor_load_r, 1, 'rear')  % Currently only available for "gear 1", because gear shift algorithm is implemented
%  vis_DT_load(TM_r, motor_r, lds.n_r_load, lds.T_r_load, eff_map_r, 'rear', operation)
% vis_gear_selection(TM_r, tire_diam_r, shift_map_r, lds.gear_r, 'rear')
%vis_PTO_load_at_shaft(TM_PTO, motor_PTO, cycle.PTO_speed, cycle.PTO_torque)
