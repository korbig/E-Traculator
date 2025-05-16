%% Plot step response
%Settings
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
%% Plot
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_2G_1604","Opt_Config_CM_2G_2003"];
eval(Config(1)) % Konfigurationsdaten laden
operation=Operation(3);
Single_Calculation;
vel_factor=1;
Longitudinal_init;
s_m=[0 10 10.1 60];
F_RearDraft_N=[0 0 0 0];
Status=[0 0 0 0];
alpha=[0 0 0 0];
Slip=[0 0 0 0];
n_r_sim=[0 0 0 0];
T_r_sim=[0 0 0 0];
v_mIs=[2/3.6 2/3.6 40/3.6 40/3.6];

out=sim('Longitudinal_sim.slx');
LDS_PostP; 

fig=figure(1); subplot(2,1,1); 
plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light); hold on% calculated slip
legend('Front slip','Rear slip','Location', 'southeast');
xlabel('Distance in m');ylabel('Slip'); %title(config);
box on; grid on
xlim([0 60]);ylim([-0.1,0.2]); 

subplot(2,1,2); 
plot(lds.dist_m,lds.v_COG_mIs*3.6,'Color',prim_blue); hold on% calculated slip
plot(s_m, v_mIs*3.6,'Color',akz_orange); % recorded slip
xlim([0 60]);ylim([0,50]); legend('LDS velocity','Step signal','Location', 'southeast');
xlabel('Distance in m');ylabel('Velocity in km/h'); box on; grid on

exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250508_step_response.pdf', 'ContentType', 'vector','Resolution', 300)