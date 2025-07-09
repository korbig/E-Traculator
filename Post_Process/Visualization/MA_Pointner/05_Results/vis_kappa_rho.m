%% Plot kappa and rho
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
Config=["Opt_Config_2G_1604","Opt_Config_CM_2G_2405"];
eval(Config(1)) % Konfigurationsdaten laden
operation=Operation(2);
Single_Calculation;
vel_factor=1;
Longitudinal_init;

out=sim('Longitudinal_sim.slx');
LDS_PostP; 

fig=figure(); 

plot(lds.dist_m,lds.kappa_f,'Color',akz_blue_light); hold on% calculated slip
plot(lds.dist_m,lds.kappa_r,'Color',prim_blue); hold on% calculated slip
plot(lds.dist_m,lds.rho_f,'Color',sek_grey_middle); hold on% calculated slip
plot(lds.dist_m,lds.rho_r,'-','Color',prim_black); hold on% calculated slip
xlabel('Distance in m');ylabel('Net traction coefficient \kappa, Rolling resistance coefficient \rho'); %title(config);
box on; grid on
% xlim([0 80]);ylim([-0.2 0.3]); 

% yyaxis right; ax=gca; ax.YColor = prim_black;
% plot(s_m,h_m,'Color',akz_green)
% xlabel('Distance in m');ylabel('Altitude in m'); %title(config
box on; grid on
% xlim([0 80]);ylim([540 550]); 
legend('\kappa front','\kappa rear','\rho front','\rho rear','Altitude','Location', 'southwest');
% exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250612_kappa_rho_dh.pdf', 'ContentType', 'vector','Resolution', 300)