%% Visualize Impact of Implement Width
%% Figure Setup
clear
Corporate_design_colors;
load("colormap_VWteardown_final.mat")
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_orange,akz_green,sek_grey_middle};
markers = {'*','o', 's','x'};
figure(1); hold on; 
%% Variables
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW"];
Implement_factor=[0.5, 1, 1.5];
Transparent=[1,0.5,0.3];
vel_factor=1;
%% Legend
legendHandles = []; % Speichert Handles für die Legende
legendEntries = {}; % Speichert die Legendentexte
work=["Mowing","Seeding","Disc Harrow"];
% 1. Schleife: Markerformen erklären (gleiche Farbe für alle)
for i = 1:length(markers(1:3))
    h = scatter(nan, nan, 100,'MarkerEdgeColor',prim_black, 'Marker',markers{i}); % Unsichtbare Punkte
    legendHandles = [legendHandles; h];
    legendEntries{end+1} = sprintf('Operation: %s', work(i));
end


opt_goal=["Axle-ind., Two Gear","One Gear","Central Motor, Two Gear"];

h = scatter(nan, nan, 100,'MarkerEdgeColor',akz_orange,'MarkerFaceColor',akz_orange, 'Marker',markers{3}); % Unsichtbare Punkte
legendHandles = [legendHandles; h];
legendEntries{end+1} = sprintf('%s', opt_goal(1));

% h = plot(nan, nan, 'w'); % Unsichtbare Punkte
% legendHandles = [legendHandles; h];
% legendEntries{end+1} = 'Optimized for: One Gear';

h = scatter(nan, nan, 100,'filled','MarkerEdgeColor',sek_grey_middle,'MarkerFaceColor',sek_grey_middle, 'Marker',markers{3}); % Unsichtbare Punkte
legendHandles = [legendHandles; h];
legendEntries{end+1} = sprintf('%s', opt_goal(3));

% 2. Schleife: Farben erklären (gleiche Markerform für alle)
% opt_goal=["Reference","Central Motor","One Gear"];
% for j = 1:length(col)
%     h = scatter(nan, nan, 100,'MarkerEdgeColor', 'k', 'Marker','o'); % Unsichtbare Punkte
%     legendHandles = [legendHandles; h];
% 
%     legendEntries{end+1} = sprintf('Optimized for: %s', opt_goal(j));
% end
% 3. Schleife für Optimierungsziel

% for j = 1:length(Transparent)
%     h = scatter(nan, nan, 100,'filled','MarkerFaceColor',prim_blue,'MarkerEdgeColor', prim_blue, 'Marker','o','MarkerEdgeAlpha', Transparent(j),'MarkerFaceAlpha', Transparent(j)); % Unsichtbare Punkte
%     legendHandles = [legendHandles; h];
%     legendEntries{end+1} = sprintf('Implement Variation = %.1f', Implement_factor(j));
% end
%% Simulate operations: Efficiency
Opt_Config_2G_1604
for i=1:length(Operation)
    x=zeros(length(Implement_factor),1);
    y=zeros(length(Implement_factor),1);
    for k=1:length(Implement_factor)
        operation=Operation(i);
        Single_Calculation;
        imp_factor=Implement_factor(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        if Prod_kwHIha>10000; Prod_kwHIha=nan; end
        scatter(Imp.b*imp_factor,Prod_kwHIha,100,'MarkerEdgeAlpha', Transparent(k), 'MarkerEdgeColor',akz_orange, 'Marker', markers{i});
        x(k)=Imp.b*imp_factor;
        y(k)=Prod_kwHIha;
    end
    plot(x,y,color=col{2})
end

% Opt_Config_1G_2502
% for i=1:length(Operation)
%     x=zeros(length(Implement_factor),1);
%     y=zeros(length(Implement_factor),1);
%     for k=1:length(Implement_factor)
%         operation=Operation(i);
%         Single_Calculation;
%         imp_factor=Implement_factor(k);
%         Longitudinal_init;
%         out=sim('Longitudinal_sim.slx');
%         LDS_PostP; clear out
%         if Prod_kwHIha>10000; Prod_kwHIha=nan; end
%         % scatter(Imp.b*imp_factor,Prod_kwHIha,100, 'MarkerEdgeAlpha', Transparent(k),'MarkerEdgeColor',col{i}, 'Marker', markers{i});
%         text(Imp.b*imp_factor, Prod_kwHIha, repmat("1", size(Imp.b*imp_factor)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
%         x(k)=Imp.b*imp_factor;
%         y(k)=Prod_kwHIha;
%     end
%     plot(x,y,color=col{i})
% end

Opt_Config_CM_2G_2405
for i=1:length(Operation)
    x=zeros(length(Implement_factor),1);
    y=zeros(length(Implement_factor),1);
    for k=1:length(Implement_factor)
        operation=Operation(i);
        Single_Calculation;
        imp_factor=Implement_factor(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        if Prod_kwHIha>10000; Prod_kwHIha=nan; end
        scatter(Imp.b*imp_factor,Prod_kwHIha,100, 'MarkerEdgeAlpha', Transparent(k),'MarkerEdgeColor',sek_grey_middle, 'Marker', markers{i});
        x(k)=Imp.b*imp_factor;
        y(k)=Prod_kwHIha;
    end
    plot(x,y,color=col{4})
end

legend(legendHandles, legendEntries, 'Location', 'southoutside','NumColumns', 2);
ylim([0 50]); 
xlim([0 15])
 box on; xlabel("Implement width in m");ylabel("Energy consumption in kWh/ha")
 grid off;

 exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_prod_imp.pdf', 'ContentType', 'vector','Resolution', 300)