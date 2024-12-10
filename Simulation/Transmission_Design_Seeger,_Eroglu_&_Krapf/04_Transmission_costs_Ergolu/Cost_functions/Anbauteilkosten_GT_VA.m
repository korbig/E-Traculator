%in diesem Skript werden die Anbaukosten für einen Elektromotor berechnet.
%Es erfolgt eine stückzahlvariable Auswahl der Anbauteile und die Lager
%skalieren mit der Nennleistung  
%Für die Anbauteile wurden Getriebe in A2Mac1 weitesgehend analysiert und
%mit Preisen für Massenfertigung in Anlehnung an [12] und [99] beziffert.


if config.akt.az_VA==1 && config.akt.OD_VA==1 && config.akt.eTV_VA==0 && n_Gaenge==1 && i_Gaenge<=6
    Anbauteile_1_Stufe_1_Gang_OD;
elseif config.akt.az_VA==1 && config.akt.OD_VA==1 && config.akt.eTV_VA==0 && n_Gaenge==1 && i_Gaenge>6
    Anbauteile_2_Stufen_1_Gang_OD;
elseif config.akt.az_VA==1 && config.akt.OD_VA==1 && config.akt.eTV_VA==0 && n_Gaenge>=2
    Anbauteile_2_Stufen_2_Gang_OD;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==1 && n_Gaenge==1 && i_Gaenge<=6
    Anbauteile_1_Stufen_1_Gang_eTV;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==1 && n_Gaenge==1 && i_Gaenge>6
    Anbauteile_2_Stufen_1_Gang_eTV;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==1 && n_Gaenge>=2
    Anbauteile_2_Stufen_2_Gang_eTV; 
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==0 && n_Gaenge==1 && i_Gaenge<=6
    Anbauteile_1_Stufen_1_Gang_TS;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==0 && n_Gaenge==1 && i_Gaenge>6
    Anbauteile_2_Stufen_1_Gang_TS;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0 && config.akt.eTV_VA==0 && n_Gaenge>=2
    Anbauteile_2_Stufen_2_Gang_TS;   
elseif config.akt.az_VA==0 && n_Gaenge==1 && i_Gaenge<=6
    Anbauteile_1_Stufen_1_Gang;
elseif config.akt.az_VA==0 && n_Gaenge==1 && i_Gaenge>6
    Anbauteile_2_Stufen_1_Gang;
elseif config.akt.az_VA==0 && n_Gaenge>=2
    Anbauteile_2_Stufen_2_Gang;
end
%%
%Verteuerung der Anbauteilkosten für Kleinserienfertigung nach Ehrlenspiel [99]
%Kommt nur bei Stückzahlen <20.000 zum Tragen.

if Stkzahl>=20000
    K_Anbauteile=Anbauteile;    
elseif Stkzahl<20000 && Stkzahl>=3000
    K_Anbauteile=Anbauteile*1.1;    
else Stkzahl<3000
    K_Anbauteile=Anbauteile*1.2;
end

%%  
clearvars Anbauteile