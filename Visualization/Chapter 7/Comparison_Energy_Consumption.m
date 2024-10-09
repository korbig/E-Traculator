
% Field operations
Y1 = [48.6 33.2];
Y2 = [72.6 32 ];
Y3 = [49.3 11.2 10.5 22.9 26.5];
X1 = [1 2];
X2 = [3.5 4.5];
X3 = 6:10;
X = [X1 X2 X3];

figure
bar(X1, Y1)
hold on
bar(X2, Y2)
hold on
bar(X3, Y3)
grid on
ylabel('Energy consumption in kWh/ha')
xticks(X);
xticklabels({'Medium tillage (Large tractor)', 'Light tillage (Base tractor)', 'First tillage', 'Second tillage', 'Plow', 'Cultivator', 'Mower', 'Power Harrow', 'Seeder'})
xtickangle(45)

% Transport
Y1 = 1.72;
Y2 = 1.9;
Y3 = [1 2 1 2 1 2];
X1 = 1;
X2 = 2.5;
X3 = 4:9;
X = [X1 X2 X3];

figure
bar(X1, Y1)
hold on
bar(X2, Y2)
hold on
bar(X3, Y3)
grid on
xlim([0.5 3])
ylabel('Energy consumption in kWh/km')
xticks(X);
xticklabels({'Road cycle (Base tractor)', 'Transport'})
xtickangle(45)
