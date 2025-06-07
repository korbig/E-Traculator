%% Visualisation of Validation of the Longitudinal Simulation Model
%% Load Data
clear
operation="ReferenceCycle_Seeding_110_kW";
Opt_Config_2G_1604
Single_Calculation;
vel_factor=1;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
config='Fendt 314, Sowing Field 1';
% lds.T_r_load= out.T_r_load;
% lds.s_COG_m=out.s_COG_m;
% lds.slip_f=out.slip_f;
% lds.v_COG_mIs=out.v_COG_mIs;
%% Plot settings
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 14]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={akz_blue_light,sek_grey_dark};
%% Validation of Wheel Torque
% figure(1);
% plot(lds.s_COG_m,lds.T_r_load, 'Color',prim_blue); hold on % lds result
% plot(s_m, T_r_sim,'Color',akz_orange) % calculated by recorded slip
% % plot(rec_cycle.distance_m,T_r_load);
% xlim([2025, 2350]);ylim([-100,8000]); legend('LDS rear wheel torque','Rear Wheel Torque (Mayr)'); %,weight split = 0.64
% xlabel('Distance [m]');ylabel('Torque [Nm]');title(config); grid on
%% Validation of Slip
fig=figure(2); subplot(2,1,1); hold on; box on;
plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light); hold on% calculated slip

subplot(2,1,2)
xlim([0 90]);ylim([-0.1,0.3]); 
xlabel('Distance in m');ylabel('Slip'); %title(config);
subplot(2,1,2); box on; grid on
plot(lds.dist_m,lds.v_COG_mIs,'Color',prim_blue); hold on% calculated slip

Opt_Config_CM_2G_2405
Single_Calculation;
vel_factor=1;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out

subplot(2,1,1);
plot(lds.dist_m,lds.slip_f,'Color',prim_black); hold on% calculated slip
plot(lds.dist_m,lds.slip_r,'Color',sek_grey_middle); hold on% calculated slip
plot(s_m, Slip,'Color',akz_orange); hold on% recorded slip
xlim([0 80]);ylim([-0.1,0.15]); 
xlabel('Distance in m');ylabel('Slip'); %title(config);
legend('Axle-ind. front','Axle-ind. rear','Central motor front','Central motor rear','Recorded front','Location', 'southwest'); grid on; box on %,'LDS AN front slip','LDS AN rear slip'
%% Validation of velocity
subplot(2,1,2); box on; grid on
plot(lds.dist_m,lds.v_COG_mIs,'Color',prim_black); hold on% calculated slip
plot(s_m, v_mIs,'Color',akz_orange); % recorded slip
xlim([0 80]);ylim([0,3]); legend('Axle-ind.','Central motor','Recorded','Location', 'southwest');
xlabel('Distance in m');ylabel('Velocity in m/s');grid on;% title(config);
%% Validation of Power
% subplot(1,3,3)
% plot(lds.dist_m(1:100:end-2900),(lds.motor_load_r.P(1:100:end-2900)+lds.motor_load_f.P(1:100:end-2900)+PTO_Power_kW')/(1-0.137),'Color',prim_blue); hold on% calculated slip
% % plot(lds.dist_m,(lds.motor_load_r.P+lds.motor_load_f.P+PTO_Power_kW')/(1-0.137),'Color',prim_blue); hold on% calculated slip
% plot(cycle.distance_m-cycle.distance_m(1), (cycle.PTO_power/0.95+cycle.traction_power/0.85)/(1-0.137),'Color',akz_orange); % recorded slip
% xlim([0 90]);ylim([0 100]); legend('LDS Total Power','Recorded Engine Power');
% xlabel('Distance in m');ylabel('Power in kW');grid on;% title(config);
%% sensitivity mass
% factor=[0.8, 1.2];
% for i=1:2;
%     Longitudinal_init;
%     VEH.m_kg=VEH.m_kg*factor(i);
%     VEH.Fwr_kN=VEH.Fwr_kN*factor(i);
%     VEH.Fwf_kN=VEH.Fwf_kN*factor(i);
%     out=sim('Longitudinal_sim.slx');
%     figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['mass * ',num2str(factor(i))]); hold on;
%     figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['mass * ',num2str(factor(i))]); hold on;
%     figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['mass * ',num2str(factor(i))]); hold on; 
% end
%% Sensitivity Soil
% CI=[700, 1200];
% for i=1:2;
%     Tire_r(3) = CI(i);
%     Tire_f(3) = CI(i);
%     out=sim('Longitudinal_sim.slx');
%     figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['CI = ',num2str(CI(i))]); hold on;
%     figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['CI = ',num2str(CI(i))]); hold on;
%     figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['CI = ',num2str(CI(i))]); hold on; 
% end
%% sensitivity rear draft
% factor=[0.8, 1.2];
% for i=1:2;
%     Longitudinal_init;
%     F_RearDraft_N=F_RearDraft_N*factor(i);
%     out=sim('Longitudinal_sim.slx');
%     figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['rear draft * ',num2str(factor(i))]); hold on;
%     figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['rear draft * ',num2str(factor(i))]); hold on;
%     figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['rear draft * ',num2str(factor(i))]); hold on; 
% end
%% Sensitivity of front wheel lead
% lead=[1.0258, 1.06];
% for i=1:2;
%     VEH.lead_fw = lead(i);
%     VEH.lead_fw = lead(i);
%     out=sim('Longitudinal_sim.slx');
%     figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['FW lead = ',num2str(lead(i)-1)]); hold on;
%     figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['FW lead = ',num2str(lead(i)-1)]); hold on;
%     figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['FW lead = ',num2str(lead(i)-1)]); hold on; 
% end
%% Sensitivity of wheel load
% factor=[0.5, 0.8];
% for i=1:2;
%     VEH.Fwr_kN=factor(i)*0.5*VEH.m_kg*9.81/1000; % Fendt 211 (https://api.fendt.com/techdata/AU/en/1152980/Fendt-200-Vario) Leergewicht
%     VEH.Fwf_kN=(1-factor(i))*0.5*VEH.m_kg*9.81/1000;
%     out=sim('Longitudinal_sim.slx');
%     figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['weight split = ',num2str(factor(i))]); hold on;
%     figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['weight split = ',num2str(factor(i))]); hold on;
%     figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{i},'Color',col{i},'DisplayName',['weight split = ',num2str(factor(i))]); hold on; 
% end
%% Sensitivity of wheel load
% Tire_r=Rear_420I85R30(CI);
% Tire_f=Front_320I85R20(CI);
% out=sim('Longitudinal_sim.slx');
% figure(1); plot(out.s_COG_m,out.T_r_load,'LineStyle', lineStyles{1},'Color',col{1},'DisplayName',['Front: 320I85R20, Rear: 420I85R30']); hold on;
% figure(2); plot(out.s_COG_m,out.slip_f,'LineStyle', lineStyles{1},'Color',col{1},'DisplayName',['Front: 320I85R20, Rear: 420I85R30']); hold on;
% figure(3); plot(out.s_COG_m,out.v_COG_mIs,'LineStyle', lineStyles{1},'Color',col{1},'DisplayName',['Front: 320I85R20, Rear: 420I85R30']); hold on; 

% exportgraphics(fig, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250507_validation_lds.pdf', 'ContentType', 'vector','Resolution', 300)
exportgraphics(fig, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250527_validation_lds.pdf', 'ContentType', 'vector','Resolution', 300)