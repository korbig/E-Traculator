%% Auswertung Feldversuche
currentScriptPath = fileparts(mfilename('fullpath'));
addpath(genpath(currentScriptPath));
Corporate_design_colors;
set(groot, 'defaultFigureUnits', 'centimeters');
set(groot, 'defaultFigurePosition', [2, 2, 14, 10]); % Standardgröße für alle neuen Figuren
set(groot, 'defaultLineLineWidth', 1);
set(groot, 'defaultAxesFontSize', 8);      % Font size for axes
set(groot, 'defaultAxesFontName', 'Arial'); % Font name for axes
set(groot, 'defaultTextFontSize', 8);      % Font size for text
set(groot, 'defaultTextFontName', 'Arial'); % Font name for text
col={prim_blue,akz_blue_light,akz_orange,akz_green,sek_grey_middle};
%% Set Constants
offset_s=+12.5; % 
factor_RD= 1.82;%1.82;
Fendt_offset_kN=4.2; 
g=9.81; % Erdbeschleunigung
% veh
m_kg=6380;
F_w = m_kg * g / 1000;
split_r_f=4060/6380;
VEH.Fwf_kN=(1-split_r_f)*0.5*m_kg*g/1000;
VEH.Fwr_kN=split_r_f*0.5*m_kg*g/1000;
CI_f=900;
%% Read Data
Fendt=load('10-54_Hitch_Mitte_Ackerschiene.mat');
data = readtable('10-54-hitch-mitte_ackerschiene.csv', 'HeaderLines', 5, 'Delimiter', ',', 'TextType', 'string');
time_main = seconds(datetime(data{:,1}, 'InputFormat', 'dd.MM.yyyy HH:mm:ss.SSSSS') - datetime(data{1,1}, 'InputFormat', 'dd.MM.yyyy HH:mm:ss.SSSSS'))-offset_s;
Dose_Draft_kN=data{:,2}*g;
%% Resample and add Offsets
Fendt_Draft_kN = interp1(Fendt.RHS__RearDraft(:,1), Fendt.RHS__RearDraft(:,2), time_main, 'linear', 'extrap')./1000; %Resample Fendt and add offset
v_WB_mIs= interp1(Fendt.WheelBasedVehicleSp(:,1), Fendt.WheelBasedVehicleSp(:,2), time_main, 'linear', 'extrap')./3.6;
v_GB_mIs= interp1(Fendt.GroundBasedMachineS(:,1), Fendt.GroundBasedMachineS(:,2), time_main, 'linear', 'extrap');
%% Draft Forces
figure()
plot(time_main,Fendt_Draft_kN,'Color', akz_blue_light);hold on
plot(time_main,(Fendt_Draft_kN+Fendt_offset_kN)*factor_RD,'Color', prim_blue); 
plot(time_main,Dose_Draft_kN,'Color', akz_orange)
xlim([0 inf]); box on; grid on; 
xlabel('Time in s'); ylabel('Rear Draft in kN')
legend('Traktor rear draft','Tractor rear draft with offset','Load cell rear draft'); hold off
exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_RearDraft_skaling.pdf', 'ContentType', 'vector','Resolution', 300)
%% Slip Plots
sl = (v_WB_mIs - v_GB_mIs) ./ v_WB_mIs;
s = sl((isinf(sl) | isnan(sl) | sl < 0) == 0); % Filter 
RearDraft = Dose_Draft_kN((isinf(sl) | isnan(sl) | sl < 0) == 0); % Filter Draft accordingly 
% Sort slip and corresponding RearDraft values
[s_sort, index_s] = sort(s);
normalized_force = - RearDraft(index_s)/ F_w;
exp_fit = fit(s_sort, normalized_force, 'exp2');
fitted_values = exp_fit(s_sort);
fitted_kappa=@(s) exp_fit(s);
%plot
figure();
scatter(s_sort, normalized_force, 20, 'Marker', '*', 'MarkerEdgeColor', col{1},  'MarkerFaceColor', col{1}, 'DisplayName', 'Measured'); hold on
plot(s_sort, fitted_values, 'DisplayName', 'exp. fit to measurement ','Color', prim_black);
%plot tire model
Tire_f=Front_540I65R24(CI_f,VEH.Fwf_kN);
[kf, rhof] = tire_model(VEH.Fwf_kN, s_sort, Tire_f);
plot(s_sort,kf,'Color',akz_orange,'DisplayName','Zoz & Grisso, CI=900')
CI_r=CI_f*(1+1.8*exp(-0.11*Tire_f(6))); % Multi Pass Brixius
Tire_r=VF650I60R38(CI_r);
[kr, rhor] = tire_model(VEH.Fwr_kN, s_sort, Tire_r);
% plot(s_sort,kr,'Color',akz_green,'DisplayName','Zoz & Grisso rear, CI=900')
xlabel('Slip'); box on;
ylabel('Net traction coefficient \kappa');
% title('Net Traction Coefficient');
% xlim([0 0.5]); 
ylim([0 1])
legend('Location', 'southeast');
grid on;hold off;

exportgraphics(gca, '/Users/markuspointner/LRZ Sync+Share/FTM-Masterarbeit/Abbildungen/Figures/250509_kappa_val.pdf', 'ContentType', 'vector','Resolution', 300)