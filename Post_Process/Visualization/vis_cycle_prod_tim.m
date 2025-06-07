%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green};
markers = {'*', 'd','o', 's', 'x'};
figure(1); hold on; 
%% Simulate operations: Efficiency
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW"];
velocity=[0.8, 1, 1.2];
Transparent=[1,0.5,0.3];
%% Define colormap
cmap = colormap_VWteardown_vfinal; % Choose a colormap
% numColors = size(cmap, 1); % Number of colors
% cmin = min(velocity);
% cmax = max(velocity);
% colorIndices = round((velocity - cmin) / (cmax - cmin) * (numColors - 1))+1
z_norm = rescale(velocity, 1, size(cmap,1));
% c = colorbar;
% c.Label.String = 'Velocity Increase';
% caxis([cmin cmax]); % Match colorbar scale to velocity increase range
%% Legend
legendHandles = []; % Speichert Handles für die Legende
legendEntries = {}; % Speichert die Legendentexte
work=["Mowing","Fertilizing","Seeding","Disc Harrow"];
% 1. Schleife: Markerformen erklären (gleiche Farbe für alle)
for i = 1:length(markers(1:4))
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

% % 2. Schleife: Farben erklären (gleiche Markerform für alle)
% opt_goal=["Reference","Central Motor","One Gear"];
% for j = 1:length(col)
%     h = scatter(nan, nan, 100,'MarkerEdgeColor', col{j}, 'Marker','o'); % Unsichtbare Punkte
%     legendHandles = [legendHandles; h];
%     legendEntries{end+1} = sprintf('Optimized for: %s', opt_goal(j));
% end
% % 3. Schleife für Optimierungsziel
% for j = 1:length(Transparent)
%     h = scatter(nan, nan, 100,'filled','MarkerFaceColor',prim_blue,'MarkerEdgeColor', prim_blue, 'Marker','o','MarkerEdgeAlpha', Transparent(j),'MarkerFaceAlpha', Transparent(j)); % Unsichtbare Punkte
%     legendHandles = [legendHandles; h];
%     legendEntries{end+1} = sprintf('Velocity Variation = %.1f', velocity(j));
% end
%% Data Plotting
Opt_Config_2G_1604
for i=1:length(Operation)
    x=zeros(length(velocity),1);
    y=zeros(length(velocity),1);
    for k=1:length(velocity)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k);
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        if Prod_kwHIha>10000; Prod_kwHIha=nan; end
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(1),'MarkerEdgeColor',akz_orange, 'Marker', markers{i});
        x(k)=Prod_kwHIha;
        y(k)=Timeliness_hIha^-1;
    end
    for j=1:length(x)-1; 
        x_interp = linspace(x(j), x(j+1), 100);
        y_interp = linspace(y(j), y(j+1), 100);
        z_interp = linspace(z_norm(j), z_norm(j+1), 100); % Interpolated colors
        for c = 1:length(x_interp)-1
            plot(x_interp(c:c+1), y_interp(c:c+1), 'Color', cmap(round(z_interp(c)), :), 'LineWidth', 2);
        end
    end
end

% Opt_Config_1G_2502
% for i=1:length(Operation)
%     x=zeros(length(velocity),1);
%     y=zeros(length(velocity),1);
%     for k=1:length(velocity)
%         operation=Operation(i);
%         Single_Calculation;
%         vel_factor=velocity(k)
%         Longitudinal_init;
%         out=sim('Longitudinal_sim.slx');
%         LDS_PostP; clear out
%         if Prod_kwHIha>10000; Prod_kwHIha=nan; end
%         %scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(k), 'MarkerEdgeColor',col{3}, 'Marker', markers{i});
%         text(Prod_kwHIha, Timeliness_hIha^-1, repmat("1", size(Prod_kwHIha)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
%         x(k)=Prod_kwHIha;
%         y(k)=Timeliness_hIha^-1;
%     end
%     for j=1:length(x)-1; 
%         x_interp = linspace(x(j), x(j+1), 100);
%         y_interp = linspace(y(j), y(j+1), 100);
%         z_interp = linspace(z_norm(j), z_norm(j+1), 100); % Interpolated colors
%         for c = 1:length(x_interp)-1
%             plot(x_interp(c:c+1), y_interp(c:c+1), 'Color', cmap(round(z_interp(c)), :), 'LineWidth', 2);
%         end
%     end
% end

Opt_Config_CM_2G_2405
for i=1:length(Operation)
    x=zeros(length(velocity),1);
    y=zeros(length(velocity),1);
    for k=1:length(velocity)
        operation=Operation(i);
        Single_Calculation;
        vel_factor=velocity(k)
        Longitudinal_init;
        out=sim('Longitudinal_sim.slx');
        LDS_PostP; clear out
        if Prod_kwHIha>10000; Prod_kwHIha=nan; end
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(1), 'MarkerEdgeColor',sek_grey_middle, 'Marker', markers{i});
        x(k)=Prod_kwHIha;
        y(k)=Timeliness_hIha^-1;
    end
    for j=1:length(x)-1; 
        x_interp = linspace(x(j), x(j+1), 100);
        y_interp = linspace(y(j), y(j+1), 100);
        z_interp = linspace(z_norm(j), z_norm(j+1), 100); % Interpolated colors
        for c = 1:length(x_interp)-1
            plot(x_interp(c:c+1), y_interp(c:c+1), 'Color', cmap(round(z_interp(c)), :), 'LineWidth', 2);
        end
    end
end


%xticks([1 2 3 4 5 6 7]); xticklabels({' ','Mowing', 'Seeding', 'DiscHarrow', 'Fertilizing', 'Transport', ' '});
legend(legendHandles, legendEntries, 'Location', 'southoutside','NumColumns', 3);
ylim([0 40]); xlim([0 40])
grid on; box on; xlabel("Energy Consumption in kWh/ha");ylabel("Productivity in ha/h")
colormap(cmap);
c = colorbar;
c.Ticks = [0, 0.5, 1];         % Set tick locations
c.TickLabels = {'0.8', '1.0', '1.2'};
c.Label.String = 'Velocity Increase';
box off;
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_prod_tim.pdf', 'ContentType', 'vector','Resolution', 300)