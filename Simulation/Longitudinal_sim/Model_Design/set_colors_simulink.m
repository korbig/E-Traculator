% Simulink Modell auswählen
model = bdroot;

% Blocktypen und zugehörige Farben definieren
blockColors = {
    'Inport',        'red';           % Input -> Rot
    'Outport',       'green';         % Output -> Hellgrün (direkt)
    'Gain',          'yellow';        % Gain -> Gelb
    'Constant',      'yellow';        % Constant -> Gelb
    'ToWorkspace',   'darkgreen';     % To Workspace -> Dunkelgrün
};

% Alle Blöcke im Modell suchen
blocks = find_system(model, 'FindAll', 'on', 'Type', 'Block');

% Über alle Blöcke iterieren und Farbe setzen
for i = 1:length(blocks)
    block = blocks(i);
    blockType = get_param(block, 'BlockType');
    blockName = get_param(block, 'Name');

    % Bus Element Out ignorieren
    if contains(blockName, 'Bus Element Out')
        continue;
    end

    % Passende Farbe setzen
    for j = 1:size(blockColors, 1)
        if strcmp(blockType, blockColors{j,1})
            try
                % Direkt Hintergrundfarbe setzen (KEINE Maskierung!)
                set_param(block, 'BackgroundColor', blockColors{j,2});
            catch ME
                % Falls der Fehler von einer fehlenden Variablen stammt, nur warnen
                if contains(ME.message, 'Error evaluating parameter')
                    warning('Variable fehlt im Workspace für Block %s.', blockName);
                else
                    warning('Konnte Farbe für Block %s nicht setzen: %s', blockName, ME.message);
                end
            end
        end
    end
end

% Erzwinge eine Aktualisierung des Modells
set_param(model, 'SimulationCommand', 'update');

disp('✅ Design-Richtlinie erfolgreich angewendet.');
