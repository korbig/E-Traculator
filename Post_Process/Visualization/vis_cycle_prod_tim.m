%% Visualize Efficiency of RearDraft non-linearity
%% Figure Setup
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 12, 16]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 11);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 11);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_blue,akz_blue_light,akz_orange,akz_green};
markers = {'*', 'd','o', 's', 'x'};
figure(1); hold on; 
%% Simulate operations: Efficiency
Operation=["ReferenceCycle_Mowing_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Seeding_110_kW","ReferenceCycle_DiscHarrow_110_kW"];
velocity=[1, 1.2, 1.5];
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
    h = scatter(nan, nan, 100,'filled','MarkerFaceColor',col{i},'MarkerEdgeColor', col{i}, 'Marker','o'); % Unsichtbare Punkte
    legendHandles = [legendHandles; h];
    legendEntries{end+1} = sprintf('Operation: %s', work(i));
end

opt_goal=["Reference","One Gear","Central Motor"];

h = scatter(nan, nan, 100,'MarkerEdgeColor', 'k', 'Marker',markers{1}); % Unsichtbare Punkte
legendHandles = [legendHandles; h];
legendEntries{end+1} = sprintf('Optimized for: %s', opt_goal(1));

h = plot(nan, nan, 'w'); % Unsichtbare Punkte
legendHandles = [legendHandles; h];
legendEntries{end+1} = 'Optimized for: One Gear';

h = scatter(nan, nan, 100,'MarkerEdgeColor', 'k', 'Marker',markers{2}); % Unsichtbare Punkte
legendHandles = [legendHandles; h];
legendEntries{end+1} = sprintf('Optimized for: %s', opt_goal(3));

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
Opt_Config_RC_2402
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
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(1),'MarkerEdgeColor',col{i}, 'Marker', markers{1});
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

Opt_Config_1G_2502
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
        %scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(k), 'MarkerEdgeColor',col{3}, 'Marker', markers{i});
        text(Prod_kwHIha, Timeliness_hIha^-1, repmat("1", size(Prod_kwHIha)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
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

Opt_Config_CM_2602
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
        scatter(Prod_kwHIha,Timeliness_hIha^-1,100,'MarkerEdgeAlpha', Transparent(1), 'MarkerEdgeColor',col{i}, 'Marker', markers{2});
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
legend(legendHandles, legendEntries, 'Location', 'southoutside');
ylim([0 40]); xlim([0 40])
grid on; box on; xlabel("Energy Consumption [kWh/ha]");ylabel("Productivity [ha/h]")
colormap(cmap);
c = colorbar;
c.Label.String = 'Velocity Increase';