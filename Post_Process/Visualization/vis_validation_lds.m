%% Visualisation of Validation of the Longitudinal Simulation Model
%% Load Data
Longitudinal_init;
config='Fendt 314, Sowing Field 1';
lds.T_r_load= out.T_r_load;
lds.s_COG_m=out.s_COG_m;
lds.slip_f=out.slip_f;
lds.v_COG_mIs=out.v_COG_mIs;
%% Plot settings
Corporate_design_colors;
set(groot, 'defaultLineLineWidth', 1.5);
set(groot, 'defaultAxesFontSize', 16);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 16);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={akz_blue_light,sek_grey_dark};
%% Validation of Wheel Torque
figure(1);
plot(lds.s_COG_m,lds.T_r_load, 'Color',prim_blue); hold on % lds result
plot(s_m, T_r_sim,'Color',akz_orange) % calculated by recorded slip
% plot(rec_cycle.distance_m,T_r_load);
xlim([2025, 2350]);ylim([-100,8000]); legend('LDS rear wheel torque','Rear Wheel Torque (Mayr)'); %,weight split = 0.64
xlabel('Distance [m]');ylabel('Torque [Nm]');title(config); grid on
%% Validation of Slip
figure(2);
plot(lds.s_COG_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
plot(s_m, Slip,'Color',akz_orange) % recorded slip
xlim([2025, 2350]);ylim([-0.2,0.2]); legend('LDS front slip','Recorded front slip');
xlabel('Distance [m]');ylabel('Slip [-]');title(config); grid on
%% Validation of velocity
figure(3);
plot(lds.s_COG_m,lds.v_COG_mIs,'Color',prim_blue); hold on% calculated slip
plot(s_m, v_mIs,'Color',akz_orange); % recorded slip
xlim([2025, 2350]);ylim([0,5]); legend('LDS velocity','Recorded velocity');
xlabel('Distance [m]');ylabel('Velocity [m/s]');title(config);grid on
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

