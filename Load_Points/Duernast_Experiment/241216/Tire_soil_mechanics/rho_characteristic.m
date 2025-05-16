% Rollwiderstandskoeffizient c_r aus FrontAxleSpeed-Daten berechnen

% Parameter definieren
m = 6380; % Fahrzeugmasse in kg (anpassen)
g = 9.81; % Erdbeschleunigung in m/s^2
speed_threshold = 0.5; % Geschwindigkeitsschwelle für plausibles c_r in m/s 

% Luftwiderstandsparameter
drag_coefficient = 1; % Luftwiderstandsbeiwert (c_d, anpassen)
frontal_area = 5; % Stirnfläche des Fahrzeugs in m^2 (A, anpassen)
air_density = 1.225; % Dichte der Luft in kg/m^3 (bei 15°C auf Meereshöhe)

% Daten einlesen (CSV-Datei, Spaltennamen anpassen)
input_file = 'T024_Ausrollen.csv'; % Name der CSV-Datei (anpassen)
time_column = 'timestamps'; % Spaltenname für Zeit (anpassen)
data = readtable(input_file);

% Front axle speed (Drehzahl) in Fahrzeuggeschwindigkeit umrechnen
VehicleSpeed = data.GroundBasedMachineSpeed(data.timestamps>20 & data.timestamps<35); % Fahrzeuggeschwindigkeit in m/s

% Zeit extrahieren
time = data.timestamps(data.timestamps>20&data.timestamps<35)-20; % Zeit in Sekunden

% Geschwindigkeit glätten (falls Messrauschen)
%VehicleSpeed = smooth(VehicleSpeed,'loess');

% Numerische Ableitung der Geschwindigkeit (dv/dt)
dv_dt = movmean(gradient(VehicleSpeed, time),50);

% Luftwiderstandskraft berechnen
F_air = 0.5 * drag_coefficient * frontal_area * air_density .* (VehicleSpeed .^ 2);

% Rollwiderstandskoeffizient berechnen
% Bewegungsgleichung: m * dv/dt = - F_roll - F_air
% F_roll = c_r * m * g
% => c_r = (- m * dv/dt - F_air) / (m * g)
F_total = -m * dv_dt - F_air;
c_r = F_total / (m * g);

% c_r filtern (unplausible Werte entfernen, z. B. bei sehr kleinen Geschwindigkeiten)
c_r(VehicleSpeed < speed_threshold) = NaN; % Geschwindigkeitsschwelle anpassen
%% Plot Settings
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 20]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text

%% Ergebnisse plotten
figure; 
subplot(3,1,1);
plot(time, VehicleSpeed,'Color',prim_blue);
title('Tractor velocity');
xlabel('Time in s');
ylabel('Velocity in m/s');grid on

ylim([0 max(VehicleSpeed)*1.1]);

subplot(3,1,2);
plot(time, dv_dt,'Color',prim_blue);
title('Velocity derivative dv/dt');
xlabel('Time (s)');
ylabel('Acceleration in m/s^2');grid on

ylim([-max(abs(dv_dt))*1.1 max(abs(dv_dt))*1.1]);

% subplot(4,1,3);
% plot(time, F_air);
% title('Air resistance F_{air}');
% xlabel('Time in s');
% ylabel('Force in N');
% 
% ylim([0 max(F_air)*1.1]);

subplot(3,1,3);
plot(time, c_r);
title('Rolling resitance ');
xlabel('Time in s');
ylabel('rolling resistance coefficient c_r');grid on

ylim([0 max(c_r(~isnan(c_r)))*1.1]);
xlim([0 15]);
% Mittelwert von c_r (unter Ausschluss von NaN)
c_r_mean = nanmean(c_r(100:500));
yline(c_r_mean,'Color',akz_orange) ,legend('c_r','mean c_r','Location', 'southeast')
% Ausgabe des Ergebnisses
disp(['Mean rolling resistance coefficient c_r: ', num2str(c_r_mean)]);

exportgraphics(gcf, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_Rolling_resistance.pdf', 'ContentType', 'vector','Resolution', 300)