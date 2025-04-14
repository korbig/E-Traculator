% MATLAB Plot: Tractive Force vs. Slip (nach Renius)
Corporate_design_colors;
set(groot, 'defaultFigurePosition', [2, 2, 25, 15]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 12);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 12);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
col={prim_black,prim_blue,akz_orange,akz_green,sek_grey_middle,akz_beige,akz_blue_light};
% Schlupf-Bereich
slip = linspace(0, 60, 500); % in %

% Beispielhafte Kurven (idealisierte Funktionen)
FU = 5+60* (1 - exp(-0.1 * slip));                    % Bruttoschubkraft (% Reifenlast)
FT =  55 * (1-exp(-0.1* (slip - 3)));          % Rollwiderstandskraft (% Reifenlast)
FR= FU - FT;                                        % Nettoschubkraft
% FR(FR<0)=0;
% FR(FR<10)=10;
etaT = FT ./ (FT+FR) .* (1-slip./100)*100;                               % Traktionswirkungsgrad in %

% Plot
figure; hold on; grid on; box on;
plot(slip, FU, 'Color',prim_black, 'LineWidth', 2);
% plot(slip, FR, 'k', 'LineWidth', 2);
plot(slip, FT, 'Color',prim_blue, 'LineWidth', 2);
plot(slip, etaT, 'Color',akz_orange, 'LineWidth', 2);

% Achsenbeschriftung
xlabel('Travel reduction (slip) in %');
ylabel('F_{gross}, F_t and F_r in % of tire load');

% Bereich und Achsen
xlim([0 60]);
ylim([0 80]);
legend({'Gross traction F_{gross}', 'Net traction F_t', 'Tractive efficiency \eta_T'}, ...
    'Location', 'southeast')

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250409_Gross_Traction.pdf', 'ContentType', 'vector','Resolution', 300)