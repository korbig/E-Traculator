%% General Settings
Corporate_design_colors;
load("colormap_VWteardown_final.mat");
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 25, 15]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 10);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 10);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
lineStyles = {'--',':','-', '--', '-.'};
col={prim_black,prim_blue,akz_orange,akz_green,sek_grey_middle,akz_beige,akz_blue_light};
markers = {'*', 'd','o', 's', 'x'};
%% plot
% Schlupf-Achse (x-Achse)
i = linspace(0, 0.8, 300); % 0–80% Schlupf

% Leicht abfallende Traktionskurven mit Exponential-Dämpfung
k_concrete            = 1.05*i ./ (0.03 + i) .* exp(-0.3*i);
k_dry_loam            = 0.9*i ./ (0.05 + i)  .* exp(-0.4*i);
k_loamy_sand_stubble  = 0.9*i ./ (0.10 + i)  .* exp(-0.45*i);
k_loamy_sand_moist    = 0.8*i ./ (0.10 + i)  .* exp(-0.5*i);
k_clay_loam_wet       = 0.5*(i-0.05) ./ (0.10 + (i-0.05))  .* exp(-0.3*i);
k_silt                = 0.3*(i-0.1) ./ (0.10 + (i-0.1)) .* exp(-0.3*i);
i(i<0.1)=0.1;
k_soil_slurry         = 0.15*(i-0.15) ./ (0.1 + (i-0.15))   .* exp(-0.3*i);
i = linspace(0, 0.8, 300); 

% Plot
figure;
hold on; grid on;

plot(i*100, k_concrete,           'Color', col{1});
plot(i*100, k_dry_loam,           'Color', col{2});
plot(i*100, k_loamy_sand_stubble, 'Color', col{3});
plot(i*100, k_loamy_sand_moist,   'Color', col{4});
plot(i*100, k_clay_loam_wet,      'Color', col{5});
plot(i*100, k_silt,               'Color', col{6});
plot(i*100, k_soil_slurry,        'Color', col{7});

xlabel('Travel reduction (slip) i [%]');
ylabel('Coefficient of net traction \kappa');
title('Net traction coefficient');
xlim([0 80]);
ylim([0 1]);

legend({'Concrete, tarmac, dry', ...
        'Dry loam, stubble', ...
        'Loamy sand, stubble', ...
        'Loamy sand, moist', ...
        'Clay loam, very wet', ...
        'Silt', ...
        'Soil slurry'}, ...
        'Location', 'southoutside');

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250408_CI_Ren.pdf', 'ContentType', 'vector','Resolution', 300)