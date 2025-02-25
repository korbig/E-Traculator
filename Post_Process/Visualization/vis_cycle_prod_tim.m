%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 18, 14]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 2);
set(groot, 'defaultAxesFontSize', 12);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Helvetica'); % Font name for axes
set(groot, 'defaultTextFontSize', 12);      % Font size for text
set(groot, 'defaultTextFontName', 'Helvetica'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_orange,akz_green};
markers = {'o', 's', 'd', 'x', '*'};
figure(1); hold on; 
%% Simulate operations: Efficiency
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW"];
velocity=[1, 1.2, 1.5];
Transparent=[1,0.5,0.3];
%% Legend
legendHandles = []; % Speichert Handles für die Legende
legendEntries = {}; % Speichert die Legendentexte
work=["Mowing","Fertilizing","Seeding","Disc Harrow"];
% 1. Schleife: Markerformen erklären (gleiche Farbe für alle)
for i = 1:length(markers(1:4))
    h = scatter(nan, nan, 100, 'k', markers{i}); % Unsichtbare Punkte
    legendHandles = [legendHandles; h];
    legendEntries{end+1} = sprintf('Operation: %s', work(i));
end

% 2. Schleife: Farben erklären (gleiche Markerform für alle)
opt_goal=["Reference","Worst Case","One Gear"];
for j = 1:length(col)
    h = scatter(nan, nan, 100,'MarkerEdgeColor', col{j}, 'Marker','o'); % Unsichtbare Punkte
    legendHandles = [legendHandles; h];
    legendEntries{end+1} = sprintf('Optimized for: %s', opt_goal(j));
end
% 3. Schleife für Optimierungsziel
for j = 1:length(Transparent)
    h = scatter(nan, nan, 100,'filled','MarkerFaceColor',prim_blue,'MarkerEdgeColor', prim_blue, 'Marker','o','MarkerEdgeAlpha', Transparent(j),'MarkerFaceAlpha', Transparent(j)); % Unsichtbare Punkte
    legendHandles = [legendHandles; h];
    legendEntries{end+1} = sprintf('Velocity Variation = %.1f', velocity(j));
end
%% Data Plotting
Opt_Config_RC_2402
for i=1:length(Operation)
    for k=1:length(velocity)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(k),'MarkerEdgeColor',col{1}, 'Marker', markers{i});
    end
end
Opt_Config_WC_2402
for i=1:length(Operation)
    for k=1:length(velocity)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k)
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(k), 'MarkerEdgeColor',col{2}, 'Marker', markers{i});
    end
end
Opt_Config_1G_2502
for i=1:length(Operation)
    for k=1:length(velocity)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k)
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(k), 'MarkerEdgeColor',col{3}, 'Marker', markers{i});
    end
end

%xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'DiscHarrow', 'Fertilizing', 'Transport', ' '});
legend(legendHandles, legendEntries, 'Location', 'best');
ylim([0 35]); xlim([0 35])
grid on; xlabel("Energy Consumption [kWh/ha]");ylabel("Productivity [ha/h]")
