% in diesem Skript werden die Einzelkosten der LE abhängig von der gewählten
% Topologie aufsummiert.

if config.akt.az_VA==1
    Kosten_LE_VA=Kosten_LE_VA;
else 
    Kosten_LE_VA=2*Kosten_LE_VA;
end

if config.akt.az_HA==1
    Kosten_LE_HA=Kosten_LE_HA;
else 
    Kosten_LE_HA=2*Kosten_LE_HA;
end 

Kosten_LE_Topologie=Kosten_LE_VA+Kosten_LE_HA;

clearvars Kosten_LE_VA Kosten_LE_HA  