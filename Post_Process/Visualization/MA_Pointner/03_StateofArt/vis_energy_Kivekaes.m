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
% Kategorien
labels = {'RWD1', 'RWD2', 'FWD1', 'FWD2', 'AWD'};

% Energieverbräuche (Beispieldaten)
Motor        = [30 32 34 31 33];
Drivetrain   = [10 10 10 10 10];
RobotTires   = [280 290 330 285 285];
HarrowTires  = [90 90 85 90 90];
Tines        = [30 30 30 30 30];
Aux          = [60 60 65 60 60];

% Datenmatrix für gestapeltes Balkendiagramm
data = [Motor; Drivetrain; RobotTires; HarrowTires; Tines; Aux]';

% Balkendiagramm zeichnen
figure;
b = bar(data, 'stacked');

% Farben zuweisen
for i = 1:length(b)
    b(i).FaceColor = col{i};
end

% Achsen und Legende
set(gca, 'XTickLabel', labels)
ylabel('Energy in Wh/km')
ylim([0 600])
box on

legend({'Motor(s)', 'Drivetrain', 'Robot tires', 'Harrow tires', 'Tines', 'Aux'}, ...
    'Location', 'southoutside')
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250408_Kiv_Energy.pdf', 'ContentType', 'vector','Resolution', 300)