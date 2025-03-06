%% Visualize Slip of Reference cycle
%% Figure Setup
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
%% Simulate operations: Efficiency
% figure(1); hold on; 
% s1=scatter(nan,nan,'Marker','x','MarkerEdgeColor',col{1});
% s2=scatter(nan,nan,'Marker','o','MarkerEdgeColor',col{1});
% s3=scatter(nan,nan,'Marker','s','MarkerEdgeColor',col{3});
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
for i=1:length(Operation)
    figure; hold off;
    operation=Operation(i);
    Opt_Config_RC_2402; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
    plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light);
    plot(s_m, Slip,'Color',akz_orange) % recorded slip
    legend('LDS front slip','LDS rear slip','Recorded front slip');
    xlabel('Distance in m');ylabel('Slip'); title(operation + "Optimal"); ylim([-0.2,0.5]); hold off
end
for i=1:length(Operation)
    figure; hold off;
    operation=Operation(i);
    Opt_Config_1G_2502; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
    plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light);
    plot(s_m, Slip,'Color',akz_orange) % recorded slip
    legend('LDS front slip','LDS rear slip','Recorded front slip');
    xlabel('Distance in m');ylabel('Slip'); title(operation + "Single Gear");ylim([-0.2,0.5]); hold off
end
for i=1:length(Operation)
    figure; hold off;
    operation=Operation(i);
    Opt_Config_CM_2602; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    plot(lds.dist_m,lds.slip_f,'Color',prim_blue); hold on% calculated slip
    plot(lds.dist_m,lds.slip_r,'Color',akz_blue_light);
    plot(s_m, Slip,'Color',akz_orange) % recorded slip
    legend('LDS front slip','LDS rear slip','Recorded front slip');
    xlabel('Distance in m');ylabel('Slip'); title(operation + "Central Motor"); ylim([-0.2,0.5]);hold off
end
% xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
% xlim([1 7]);ylim([0 3.5])
% legend([s1,s2,s3],'Reference Config.','One Gear Config.','Central Motor Config.')
% grid on; ylabel("Energy [kWh]"); title('Energy Consumption')