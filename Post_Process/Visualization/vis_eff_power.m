%% VisualizeEfficiency of 100 kWh Battery
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 12]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
%lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
markers = {'*', 'd','o', 's', 'x'};
figure(1); hold on; 
%% Plot
s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
s4=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',akz_blue_light,'MarkerFaceColor',akz_blue_light);
s5=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
velocity=[0.8, 1, 1.2];
Operation=["ReferenceCycle_DiscHarrow_110_kW"];
yyaxis left
%2G AN
Opt_Config_2G_1103
operation=Operation(1);
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
eta=(lds.P_r_load_kW*2+lds.P_f_load_kW*2)./(lds.motor_load_r.P(:)+lds.motor_load_f.P(:));
plot(lds.dist_m,eta,'-','Color', col{3})

yyaxis right 
n=239166;%length(P(1,:));
P(1,:)=(lds.motor_load_r.P(1:n)+lds.motor_load_f.P(1:n))';

% plot(lds.dist_m,P(1,:),'--','Color', col{1})
%1g AN
yyaxis left
Opt_Config_1G_1003
operation=Operation(1);
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
eta=(lds.P_r_load_kW*2+lds.P_f_load_kW*2)./(lds.motor_load_r.P(:)+lds.motor_load_f.P(:));
plot(lds.dist_m,eta,'-','Color', col{1})

yyaxis right 
P(2,:)=(lds.motor_load_r.P(1:n)+lds.motor_load_f.P(1:n))';
% plot(lds.dist_m,P(2,:),'--','Color', col{3})
%1g CM
yyaxis left
Opt_Config_CM_1G_1003
operation=Operation(1);
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
eta=(lds.P_r_load_kW*2+lds.P_f_load_kW*2)./(lds.motor_load_r.P(:)+lds.motor_load_f.P(:));
plot(lds.dist_m,eta,'-','Color', col{4})

yyaxis right 
P(3,:)=(lds.motor_load_r.P(1:n)+lds.motor_load_f.P(1:n))';
%2g CM
yyaxis left
Opt_Config_CM_2G_1103
operation=Operation(1);
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
eta=(lds.P_r_load_kW*2+lds.P_f_load_kW*2)./(lds.motor_load_r.P(:)+lds.motor_load_f.P(:));
plot(lds.dist_m,eta,'-','Color', col{5})

yyaxis right 
P(3,:)=(lds.motor_load_r.P(1:n)+lds.motor_load_f.P(1:n))';
% plot(lds.dist_m,P(3,:),'--','Color', col{4})
y_upper = max(P);  % Obergrenze
y_lower = min(P);  % Untergrenze

fill([lds.dist_m(1:n); flipud(lds.dist_m(1:n))]', [y_upper fliplr(y_lower)], [0.596 0.776 0.918],'FaceAlpha', 1, 'EdgeColor', 'none');
hold on;
ylabel('Total Power in kW'); ylim([0 100]);xlim([0 700]);
ax=gca; ax.YColor = prim_black;

yyaxis left
xlabel('Distance in m')
ylabel('Efficiency ')
ax=gca; ax.YColor = prim_black;
box on; 
legend([s1,s2,s3,s5,s4],'Axle Near, One Gear', 'Axle Near, Two Gear', 'Central Motor, One Gear','Central Motor, Two Gear','Range of Power', 'Location', 'southoutside')
xlim([350 635]); ylim([0 1])
yyaxis right
ylim([0 150])
% exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250311_eff_power.pdf', 'ContentType', 'vector','Resolution', 100)
% print(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250305_eff_power.pdf', '-dpdf');