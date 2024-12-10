
% based on efficiencyMap.mat
n = Speed(:,1);
T_max = max(max(Shaft_Torque));
T = linspace(-T_max, T_max, 20);
eff = Efficiency/100;
figure
contourf(n, T, eff', [0.4,0.5,0.6,0.7,0.75,0.8,0.84,0.86,0.88,0.9,0.91,0.92,0.93,0.94,0.95,0.96,0.97,0.98])

% Data from motorDesignFinal.mat
% length: motorLength
% Diameter: HousingDiameter
% Mass:
% T_peak / T_continuous
% P_mN (mechanical nominal Power ?)