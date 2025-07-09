% MATLAB Plot: Tractive Force vs. Slip (nach Renius)
clear
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 10);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 10);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
col={prim_black,prim_blue,akz_orange,akz_green,sek_grey_middle,akz_beige,akz_blue_light};
% Schlupf-Bereich
slip = linspace(0, 0.60, 500); % in %

% Beispielhafte Kurven (idealisierte Funktionen)
FU = 5+60* (1 - exp(-0.1 * slip));                    % Bruttoschubkraft (% Reifenlast)
FT =  55 * (1-exp(-0.1* (slip - 3)));          % Rollwiderstandskraft (% Reifenlast)
FR= FU - FT;                                        % Nettoschubkraft
% FR(FR<0)=0;
% FR(FR<10)=10;
etaT = FT ./ (FT+FR) .* (1-slip./100)*100;                               % Traktionswirkungsgrad in %
%% real data
tractor_config;
CI_f=900;
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN);

b=Tire_f(1);
d=Tire_f(2);
CI=Tire_f(3);
delta=Tire_f(4);
h=Tire_f(5);
s=slip;
Bn = (b*d*CI)/VEH.Fwf_kN*(1+5*delta/h)/(1+3*b/d);
kappa_ZG = 0.88 .* (1 - exp(-0.08 * Bn)) .* (1 - exp(-7 .* s)) - 1.2 ./ Bn - 0.5 .* s ./ sqrt(Bn);
rho_ZG = 0.03 + 1.2 ./ Bn + 0.5 .* s ./ sqrt(Bn);  
FU=(kappa_ZG+rho_ZG)*VEH.m_kg*9.81./1000; 
FT=(kappa_ZG)*VEH.m_kg*9.81./1000; 
FR= FU - FT;   
etaT = FT ./ (FT+FR) .* (1-slip)*100; 
%%
% Plot
figure; hold on; grid on; box on;
plot(slip*100, FU, 'Color',prim_black, 'LineWidth', 2);

plot(slip*100, FT, 'Color',prim_blue, 'LineWidth', 2);
plot(slip*100, FR, 'Color',akz_green, 'LineWidth', 2);
plot(slip*100, etaT, 'Color',akz_orange, 'LineWidth', 2);

% Achsenbeschriftung
xlabel('Travel reduction (slip) in %');
ylabel('F_{gross}, F_t and F_r in % of tire load');

% Bereich und Achsen
xlim([0 60]);
ylim([0 100]);
legend({'Gross traction F_{gross}', 'Net traction F_t','Rolling resistance F_r','Tractive efficiency \eta_T'}, ...
    'Location', 'northeast')

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250409_Gross_Traction.pdf', 'ContentType', 'vector','Resolution', 300)