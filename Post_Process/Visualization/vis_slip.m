%% Slip plot
%Settings
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
% set(groot, 'defaultFigurePosition', [2, 2, 14, 12]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
figure; hold on
%% Plot
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Config=["Opt_Config_1G_1604","Opt_Config_2G_1604","Opt_Config_CM_1G_2003","Opt_Config_CM_2G_2003"];
for i=1:length(Operation)
    operation=Operation(i);
    for c=1:length(Config)
        eval(Config(c))
        subplot(length(Config),length(Operation),sub2ind([length(Operation), length(Config)], i, c))
        Single_Calculation;
        vel_factor=1;
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
        plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light); hold on% calculated slip
        plot(s_m, Slip,'Color',akz_orange) % recorded slip
        ylim([-0.1,0.3]); 
        xlabel('Distance in m');ylabel('Slip'); grid on 
        title(Config(c)+operation,'Interpreter', 'none')
    end
end
legend('LDS front slip','LDS rear slip','Recorded front slip')