%% Time share of reference cycle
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
figure(1); hold on;
% s1=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{1},'MarkerFaceColor',col{1});
% s2=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
% s3=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{4},'MarkerFaceColor',col{4});
% s4=scatter(nan,nan,'filled','Marker','o','MarkerEdgeColor',col{5},'MarkerFaceColor',col{5});
Operation=["ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW","ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW"];
colors=hex2rgb({akz_orange,'#7030A0',sek_grey_middle,prim_blue,akz_green});
%% Start Plot
t=[];
vel_factor=1;
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_1G_1604; %Optimized on Refenrence Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,lds.time_s(end),'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
% end
for i=1:length(Operation)
    operation=Operation(i);
    Opt_Config_2G_1604; %Optimized on Refenrence Cycle 
    Single_Calculation;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    % scatter(i+1,lds.time_s(end),'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
    t=[t,lds.time_s(end)];
end
h=bar(1,t,'stacked');
for i = 1:numel(h)
    h(i).FaceColor = colors(i,:);
end
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_CM_1G_2003; %Optimized on Refenrence Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,lds.time_s(end),'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
% end
% for i=1:length(Operation)
%     operation=Operation(i);
%     Opt_Config_CM_2G_2003; %Optimized on Refenrence Cycle 
%     Single_Calculation;
%     Longitudinal_init;
%     out=sim('Longitudinal_sim.slx');
%     LDS_PostP; clear out
%     scatter(i+1,lds.time_s(end),'filled','Marker','o','MarkerEdgeColor',col{3},'MarkerFaceColor',col{3});
% end


% xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'Disc Harrow', 'Fertilizing', 'Transport', ' '});
% xlim([1 7]); ylim([0 300])
xticks([1 ]);
xticklabels({' '});
grid off; box on; ylabel("Time in s"); %title('Time per cyclce')
legend('Disc Harrow', 'Fertilizing','Transport','Mowing','Seeding')
% legend([s2],'Reference Config.','Central Motor Config.','One Gear Config.')
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250508_time_share_ref.pdf', 'ContentType', 'vector','Resolution', 300)