clear
Corporate_design_colors
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Palatino'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Palatino'); % Font name for text
% --- Daten vorbereiten ---
% ReferenceCycle = load('Load_Points/ReferenceCycle_110_kW.mat').cycle;
% speed = ReferenceCycle.speed;
% force = -(ReferenceCycle.RearDraft_N + 4200) / 1000 * 1.82;
% 
% tractor_config;
% g = 9.81;
% m_trailer_kg = 17000 - VEH.m_kg;
% roll = 0.1;
% 
% dist = diff(ReferenceCycle.distance_m(2250:3150));
% grad = atan(smooth(diff(ReferenceCycle.altitude_m(2250:3150))) ./ smooth(dist));
% slopeF = m_trailer_kg * g * sin(grad);
% v_mps = ReferenceCycle.speed_over_ground_kmh(2250:3150)/3.6;
% accelF = m_trailer_kg * diff(v_mps);
% rollF = m_trailer_kg * g * roll * ones(length(2251:3150),1);
% force(2251:3150) = slopeF + accelF + rollF;
% force(2251:3150) = force(2251:3150)/1000;
% 
% % --- Operationen definieren ---
% operations = {
%     'Disc Harrow', 1, 2250;
%     'Transport', 2251, 3150;
%     %'Fertilizing', 3151, 3750;
%     'Seeding', 3751, 4250
%     %'Mowing', 4251, 5000;
% };
colors = [     
    hex2rgb(akz_orange);     
    hex2rgb('#7030A0');    
    hex2rgb(sek_grey_middle);
    hex2rgb(prim_blue);     
    hex2rgb(akz_green) 
];
names = {
    'Disc Harrow';    
    'Fertilizing';
    'Transport';
    'Mowing';
    'Seeding'
};
% 
figure;
hold on
box on
xlabel('Speed in km/h')
ylabel('Force in kN')

% title('Operation-specific Force')
%% Plot Resistance Forces
Operation=["ReferenceCycle_DiscHarrow_110_kW","ReferenceCycle_Fertilizing_110_kW","ReferenceCycle_Transport_110_kW","ReferenceCycle_Mowing_110_kW","ReferenceCycle_Seeding_110_kW"];
for i=1:length(Operation)
    name = names{i};
    % idx_start = operations{i,2};
    % idx_end = operations{i,3};
    % 
    % v = speed(idx_start:idx_end);
    % f = force(idx_start:idx_end);
    % data = [v(:), f(:)];
    operation=Operation(i);
    Opt_Config_2G_1604
    Single_Calculation;
    vel_factor=1;
    Longitudinal_init;
    out=sim('Longitudinal_sim.slx');
    LDS_PostP; clear out
    v=lds.v_COG_mIs.*3.6;
    f=lds.sum_F_res_N./1000;
    f(f<0.5)=-2;
    data = [v(:), f(:)];
    % --- Fläche mit alphaShape (konkav) ---
    shp = alphaShape(v, f, 2);  % Alpha-Wert anpassen! (z.B. 1.5–5)
    plot(shp, ...
    'FaceColor', colors(i,:), ...
    'FaceAlpha', 0.2, ...
    'EdgeColor', 'none', ...
    'HandleVisibility', 'off');

    % --- Dichte & Punkttransparenz ---
    [density, Xi] = ksdensity(data, data);
    alpha_vals = rescale(density, 0.8, 1.0);

    scatter(v, f, 15, colors(i,:), ...
        'filled', ...
        'Marker', 'd', ...
        'MarkerFaceAlpha', 'flat', ...
        'AlphaData', alpha_vals, ...
        'DisplayName', name);
end

legend('Location', 'northeast')
grid on; box on
xlim([0 50]);
ylim([0 40]);

% exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250507_RearDraft.pdf', 'ContentType', 'vector','Resolution', 300)