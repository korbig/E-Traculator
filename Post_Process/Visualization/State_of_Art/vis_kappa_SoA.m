%% General Settings
Corporate_design_colors;
load("colormap_VWteardown_final.mat");

set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 25, 15]);
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 12);
set(groot, 'defaultAxesFontName', 'Arial');
set(groot, 'defaultTextFontSize', 12);
set(groot, 'defaultTextFontName', 'Arial');

lineStyles = {'--', ':', '-', '--', '-.'};
col = {prim_black, prim_blue, akz_orange, akz_green, sek_grey_middle, akz_beige, akz_blue_light};
markers = {'*', 'd', 'o', 's', 'x'};

%% Plot preparation
s = linspace(0, 0.8, 500);   % Slip from 0 to 80%
Bn = 15;                     % Bodendruckindex

%% Traction coefficients (kappa)
kappa_WL = 0.75 .* (1 - exp(-0.3 * Bn .* s)) - (1.2 ./ Bn + 0.04);
kappa_GC = (0.796 - 0.92 ./ Bn) .* (1 - exp(-(4.838 + 0.061 * Bn) .* s));
kappa_B = 0.88 .* (1 - exp(-0.1 * Bn)) .* (1 - exp(-7.5 .* s)) - 1 ./ Bn - 0.5 .* s ./ sqrt(Bn);
kappa_ZG = 0.88 .* (1 - exp(-0.08 * Bn)) .* (1 - exp(-7 .* s)) - 1.2 ./ Bn - 0.5 .* s ./ sqrt(Bn);

%% Rolling resistance coefficients (rho)
rho_WL = (1.2 ./ Bn + 0.04) * ones(size(s));                    
rho_GC = (0.049 + 0.287 ./ Bn) * ones(size(s));                 
rho_B = 0.04 + 1 ./ Bn + 0.5 .* s ./ sqrt(Bn);                  
rho_ZG = 0.03 + 1.2 ./ Bn + 0.5 .* s ./ sqrt(Bn);               

%% Plot
figure; hold on; grid on; box on;

% Linienobjekte speichern, um Legendensortierung zu steuern
h1 = plot(s*100, kappa_WL, '-', 'Color', prim_black);   % \kappa_{W.L.}
h2 = plot(s*100, rho_WL,  '--', 'Color', prim_black);   % \rho_{W.L.}

h3 = plot(s*100, kappa_GC, '-', 'Color', prim_blue);    % \kappa_{GC}
h4 = plot(s*100, rho_GC,  '--', 'Color', prim_blue);    % \rho_{GC}

h5 = plot(s*100, kappa_B,  '-', 'Color', akz_green);    % \kappa_{B}
h6 = plot(s*100, rho_B,   '--', 'Color', akz_green);    % \rho_{B}

h7 = plot(s*100, kappa_ZG, '-', 'Color', akz_orange);   % \kappa_{Z.G.}
h8 = plot(s*100, rho_ZG,  '--', 'Color', akz_orange);   % \rho_{Z.G.}

xlim([0 80]);
ylim([0 1]);
xlabel('Slip s in %');
ylabel('Net traction coefficient \kappa');

% Legende mit Einträgen nebeneinander
legend([h1, h2, h3, h4, h5, h6, h7, h8], ...
       {'\kappa_{W.L.}', '\rho_{W.L.}', ...
        '\kappa_{GC}', '\rho_{GC}', ...
        '\kappa_{B}', '\rho_{B}', ...
        '\kappa_{Z.G.}', '\rho_{Z.G.}'}, ...
       'Location', 'southoutside', ...
       'NumColumns', 4, ...
       'Box', 'on');

% Export
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250409_kappa_rho_SdT.pdf', ...
               'ContentType', 'vector', 'Resolution', 300);
