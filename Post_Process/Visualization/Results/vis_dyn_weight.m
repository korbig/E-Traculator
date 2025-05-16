%% Plot dynamic load distribution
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
figure(1); hold on; box on; grid on
%% Plot
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_2G_1604","Opt_Config_CM_2G_2003"];
eval(Config(1)) % Konfigurationsdaten laden
operation=Operation(2);
Single_Calculation;
vel_factor=1;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; 

plot(lds.dist_m,out.F_w_r_kN./(out.F_w_r_kN+out.F_w_f_kN),'Color',prim_blue)
plot(lds.dist_m,split_r_f*ones(length(lds.dist_m),1),'Color',akz_orange)
xlabel('Distance in m'); ylabel('Weight distribution front/rear')
legend('Dynamic wheel load distribution','Static wheel load distribution')
xlim([0 80])
ylim([0.48 0.75])

yyaxis right
ax=gca; ax.YColor = prim_black;
plot(s_m, Status,'-','Color',prim_black)
ylim([-0.1 1.25])
yticks([0 1 ]);
yticklabels({'turning', 'working'});
legend('Dynamic wheel load distribution','Static wheel load distribution','Status','Location', 'southwest')
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250508_dyn_weight.pdf', 'ContentType', 'vector','Resolution', 300)