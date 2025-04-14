%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 16, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 2);
set(groot, 'defaultAxesFontSize', 12);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Helvetica'); % Font name for axes
set(groot, 'defaultTextFontSize', 12);      % Font size for text
set(groot, 'defaultTextFontName', 'Helvetica'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_black,prim_blue,akz_blue_dark,akz_blue_light};
%% Simulate operations: Efficiency
figure(1); hold on; 
s1=scatter(nan,nan,'Marker','x','MarkerEdgeColor',col{1});
s2=scatter(nan,nan,'Marker','o','MarkerEdgeColor',col{2});
s3=scatter(nan,nan,'Marker','s','MarkerEdgeColor',col{3});
s4=scatter(nan,nan,'Marker','d','MarkerEdgeColor',col{4});
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_RC_2402; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','x','MarkerEdgeColor',col{1});
end
xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
xlim([1 7]); ylim([0.4 1])
grid on; ylabel("Total Drivetrain Efficiency \eta [-]"); title('Efficiency Design')

for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_1G_2103; %Optimized on Transport Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','o','MarkerEdgeColor',col{2});
end    
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_2G_2103; %Optimized on Seeding Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','s','MarkerEdgeColor',col{3});
end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_CM_1G_2003; %Optimized on Seeding Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1,lds.eta_total,'SizeData',200,'Marker','d','MarkerEdgeColor',col{4});
end
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_FC_2402; %Optimized on Seeding Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,lds.eta_total,'SizeData',200,'Marker','d','MarkerEdgeColor',col{4});
% end
legend([s1,s2,s3,s4],'Reference Config.','Worst Case Config.','One Gear Config.','Central Motor Config.')
