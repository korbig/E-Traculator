Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 12, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 10);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 10);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_black,prim_blue,akz_blue_light};

figure; hold on
operation="ReferenceCycle_DiscHarrow_110_kW";
Opt_Config_CM_1G_1003; %Optimized on Refenrence Cycle 
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
lds.eta_total
integral_E
plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on
% plot(lds.dist_m,lds.motor_load_r.n,'Color',prim_blue); hold on% calculated slip
% plot(lds.dist_m,lds.motor_load_r.T+lds.motor_load_f.T,'Color',prim_blue); hold on% calculated slip
% plot(s_m, cycle.power([true; abs(diff(cycle.distance_m)) > 0.01]),'Color',akz_orange) % recorded slip

Opt_Config_CM_2G_1103; %Optimized on Refenrence Cycle 
Single_Calculation;
Longitudinal_init;
out=sim('Longitudinal_sim.slx');
LDS_PostP; clear out
lds.eta_total
integral_E
plot(lds.dist_m,lds.slip_f,'Color',akz_blue_light); hold on
% plot(lds.dist_m,lds.motor_load_r.n,'Color',akz_blue_light); hold on% calculated slip
% plot(lds.dist_m,lds.motor_load_r.T+lds.motor_load_f.T,'Color',akz_blue_light); hold on% calculated slip
% plot(s_m, cycle.power([true; abs(diff(cycle.distance_m)) > 0.01]),'Color',akz_orange) % recorded slip
plot(s_m, Slip,'Color',akz_orange) % recorded slip
legend('LDS slip PSM 175 1G','LDS slip IM 155 2G','Recorded slip');
ylim([-0.1, 0.4])