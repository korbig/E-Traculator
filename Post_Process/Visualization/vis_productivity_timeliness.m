%% Plot for midterm
Corporate_design_colors;
set(groot, 'defaultLineLineWidth', 1.5);
set(groot, 'defaultAxesFontSize', 12);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 12);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={akz_blue_light,sek_grey_dark};

Imp_b=[1.5 2 3];
phi=[1.5, 2.75];
E_phi=[17.26 17.76];
t_phi=[1.1193, 1.1240];

E_Imp=[17.76 15.4 13.35];
t_Imp=[1.12 0.85 0.57];

%% Productivity width
figure(1);hold on;
title('Productivity of Implement Width')
scatter(Imp_b,E_Imp,'Color',prim_blue,'LineWidth', 1.5); grid on;
xlabel('Implement Width [m]'); ylabel('Productivity [kWh/ha]');xlim([0 5]); ylim([10 20])
%% Timeliness
figure(2);hold on;
title('Timeliness of Implement Width')
scatter(E_Imp(1),1/t_Imp(1),'Color',prim_blue,'Marker','+','LineWidth', 1.5); grid on;
scatter(E_Imp(2),1/t_Imp(2),'Color',akz_blue_light,'Marker','*','LineWidth', 2);
scatter(E_Imp(3),1/t_Imp(3),'Color',akz_blue_light,'Marker','o','LineWidth', 2);
xlabel('Productivity [kWh/ha]'); ylabel('Timeliness [ha/h]'); xlim([10 20]);%ylim([0.45 1.15])
legend('b=1.5','b=2','b=3m')