% Name des bereits geöffneten Modells
modelName = bdroot(gcs); % Holt sich den Namen des Modells, wenn es das aktive Modell ist

% Alle Scope-Blöcke im Modell finden
scopes = find_system(modelName, 'BlockType', 'Scope');

% Jeden Scope auskommentieren
for i = 1:length(scopes)
    set_param(scopes{i}, 'Commented', 'on');
end

disp('Alle Scope-Blöcke wurden auskommentiert.');