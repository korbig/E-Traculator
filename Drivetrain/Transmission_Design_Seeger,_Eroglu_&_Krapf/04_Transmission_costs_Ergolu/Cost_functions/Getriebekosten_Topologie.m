% in diesem Skript werden die Motoreinzelkosten abhängig von der gewählten
% Topologie aufsummiert.

if config.akt.az_VA==1
    Kosten_Getriebe_VA=Kosten_Getriebe_VA;
else 
    Kosten_Getriebe_VA=2*Kosten_Getriebe_VA;
end

if config.akt.az_HA==1
    Kosten_Getriebe_HA=Kosten_Getriebe_HA;
else 
    Kosten_Getriebe_HA=2*Kosten_Getriebe_HA;
end 

Kosten_Getriebe_Topologie=Kosten_Getriebe_VA+Kosten_Getriebe_HA;
%%
if Stkzahl<=100000
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie;
elseif Stkzahl>100000 && Stkzahl<=250000
    x=(1-0.90)/(100001-250000);
    y=1-x*(100001-Stkzahl);
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie*y;
elseif Stkzahl>250000 && Stkzahl<=500000
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie*0.90;
    x=(1-0.90)/(250001-500000);
    y=1-x*(250001-Stkzahl);
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie*y;
elseif Stkzahl>500000
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie*0.81
    x=(1-0.92)/(500001-2000000);
    y=1-x*(500001-Stkzahl);
    Kosten_Getriebe_Topologie=Kosten_Getriebe_Topologie*y;
end

clearvars Kosten_Getriebe_VA Kosten_Getriebe_HA x y