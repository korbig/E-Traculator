label = {'Plow', 'Cultivator', 'Power harrow', 'Seeder', 'Mower', 'Transport'};
X_base = [1/6, 1/6, 1/6, 1/6, 1/6, 1/6];
figure
pie(X_base, label)
title('Even split of operations')

label = {'Plow', 'Cultivator', 'Power harrow', 'Seeder', '', 'Transport'};
X_grain = [0.264, 0.226, 0.094, 0.226, 0.0, 0.189];
sum(X_grain)
figure
pie(X_grain, label)
title('Grain farm')

label = {'Plow', 'Cultivator', 'Power harrow', 'Seeder', 'Mower', 'Transport'};
X_vineyard = [0.05, 0.1, 0.05, 0.1, 0.4, 0.3];
sum(X_vineyard)
figure
pie(X_vineyard, label)
title('Vineyard and orchard')