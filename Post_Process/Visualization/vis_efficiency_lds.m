%% Visualize Efficiency 
%% Figure Setup
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 12]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
%% Simulate operations: Efficiency
figure(1); hold on; 
s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
s4=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
s5=scatter(nan,nan,'Marker','o','MarkerEdgeColor',prim_black,'MarkerFaceColor',prim_black);
s6=scatter(nan,nan,'Marker','*','MarkerEdgeColor',prim_black,'MarkerFaceColor',prim_black);
s7=scatter(nan,nan,'Marker','+','MarkerEdgeColor',prim_black,'MarkerFaceColor',prim_black);
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
vel_factor=1;
offset=-0.3;
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_1G_1604; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1+offset,lds.eta_total,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
    scatter(i+1+offset,lds.eta_TE,'filled','Marker','*','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
    scatter(i+1+offset,lds.eta_DT,'filled','Marker','+','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
end
xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
xlim([1 7]); ylim([0 1])
% grid on; 
ylabel("Efficiency \eta"); 
offset=-0.1;
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_2G_1604; %Optimized on Transport Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1+offset,lds.eta_total,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
    scatter(i+1+offset,lds.eta_TE,'filled','Marker','*','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
    scatter(i+1+offset,lds.eta_DT,'filled','Marker','+','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
end  
offset=0.1;
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_CM_1G_2405; %Optimized on Seeding Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1+offset,lds.eta_total,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
    scatter(i+1+offset,lds.eta_TE,'filled','Marker','*','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
    scatter(i+1+offset,lds.eta_DT,'filled','Marker','+','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
end
offset=0.3;
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_CM_2G_2405; %Optimized on Seeding Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    scatter(i+1+offset,lds.eta_total,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
    scatter(i+1+offset,lds.eta_TE,'filled','Marker','*','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
    scatter(i+1+offset,lds.eta_DT,'filled','Marker','+','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
end

legend([s1,s2,s3,s4,s7,s6,s5],'Axle Near, One Gear','Axle Near, Two Gear', 'Central Motor, One Gear','Central Motor, Two Gear','Drivetrain efficiency \eta_{DE}','Tractive efficiency \eta_{TE}','Power delivery efficiency \eta_{PDE}', 'Location', 'southoutside','NumColumns', 2)
box on

exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_eff_cyc.pdf', 'ContentType', 'vector','Resolution', 100)