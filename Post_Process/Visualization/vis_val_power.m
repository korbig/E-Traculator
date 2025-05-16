%% Validation Power Profile
%% plot settings
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
figure();hold on; box on; grid on;
%% Plot
operation="ReferenceCycle_Seeding_110_kW";
Opt_Config_2G_1604
Single_Calculation;
vel_factor=1;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out

plot(lds.dist_m(1:100:end-2200),(lds.motor_load_r.P(1:100:end-2200)+lds.motor_load_f.P(1:100:end-2200)+PTO_Power_kW')/(1-0.137),'Color',prim_blue); hold on% calculated slip
% plot(lds.dist_m,(lds.motor_load_r.P+lds.motor_load_f.P+PTO_Power_kW')/(1-0.137),'Color',prim_blue); hold on% calculated slip
% plot(cycle.distance_m-cycle.distance_m(1), (cycle.PTO_power/0.95+cycle.traction_power/0.85)/(1-0.137),'Color',akz_orange); % recorded slip

operation="ReferenceCycle_Seeding_110_kW";
Opt_Config_CM_2G_2003
Single_Calculation;
vel_factor=1;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out

plot(lds.dist_m(1:100:end-2100),(lds.motor_load_r.P(1:100:end-2100)+lds.motor_load_f.P(1:100:end-2100)+PTO_Power_kW')/(1-0.137),'Color',akz_blue_light); hold on% calculated slip
% plot(lds.dist_m,(lds.motor_load_r.P+lds.motor_load_f.P+PTO_Power_kW')/(1-0.137),'Color',prim_blue); hold on% calculated slip
plot(cycle.distance_m-cycle.distance_m(1), (cycle.PTO_power/0.95+cycle.traction_power/0.85)/(1-0.137),'Color',akz_orange); % recorded slip


xlim([0 90]);ylim([0 100]); legend('LDS AN total power','LDS CM total power','Recorded engine power');
xlabel('Distance in m');ylabel('Power in kW');grid on;% title(config);

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250515_power_val.pdf', 'ContentType', 'vector','Resolution', 300)