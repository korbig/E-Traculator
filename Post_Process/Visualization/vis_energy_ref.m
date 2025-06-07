%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 2);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
%% Simulate operations: Efficiency
figure(1); hold on; 
vel_factor=1;
s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
s4=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
% Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW"];
Operation=["ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW","ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW"];
colors=hex2rgb({akz_orange,'#7030A0',sek_grey_middle,prim_blue,akz_green});
E=[];
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_CM_1G_2003; %Optimized on Refenrence Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,integral_E,'filled','SizeData',200,'Marker','d','MarkerEdgeColor',col{4});
% end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_2G_1604; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    % scatter(i+1,integral_E,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
    E=[E, integral_E];
end
h=bar(1,E,'stacked');
for i = 1:numel(h)
    h(i).FaceColor = colors(i,:);
end
E=[];
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_1G_1604; %Optimized on Refenrence Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,integral_E,'filled','SizeData',200,'Marker','x','MarkerEdgeColor',col{1});
% end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_CM_2G_2405; %Optimized on Refenrence Cycle
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    %scatter(i+1,integral_E,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
    E=[E, integral_E];
end
h=bar(2,E,'stacked');
for i = 1:numel(h)
    h(i).FaceColor = colors(i,:);
end

% xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
xticks([1 2]); xticklabels({'Axle Individual', 'Central Motor'});
% xlim([1 7]);
ylim([0 10])
% legend([s2,s4], 'Axle Near, Two Gear', 'Central Motor, Two Gear','Location', 'southoutside')
grid off; box on; ylabel("Energy in kWh"); %title('Energy Consumption')

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250507_Energy_Share_ref.pdf', 'ContentType', 'vector','Resolution', 300)