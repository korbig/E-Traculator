% In diesem Skript werden die Motoreinzelkosten abhängig von der gewählten
% Topologie aufsummiert.

if config.akt.az_VA==1
    Kosten_Motor_VA=Kosten_Motor_VA;
else 
    Kosten_Motor_VA=2*Kosten_Motor_VA;
end

if config.akt.az_HA==1
    Kosten_Motor_HA=Kosten_Motor_HA;
else 
    Kosten_Motor_HA=2*Kosten_Motor_HA;
end 

Kosten_Motor_Topologie=Kosten_Motor_VA+Kosten_Motor_HA;


%Modell wurde auf Stückzahlen zwischen 2.000 und 100.000 analytisch
%ausgelegt. Hier erfolgt parametrische Projektion nach Ehrlenspiel[99, S. 175] 
%für Stückzahlen bis 2.000.000 wobei eine konservative Einstufung erfolgte.
if Stkzahl<=100000
    Kosten_Motor_Topologie=Kosten_Motor_Topologie;
elseif Stkzahl>100000 && Stkzahl<=250000
    x=(1-0.92)/(100001-250000);
    y=1-x*(100001-Stkzahl);
    Kosten_Motor_Topologie=Kosten_Motor_Topologie*y;
elseif Stkzahl>250000 && Stkzahl<=500000
    Kosten_Motor_Topologie=Kosten_Motor_Topologie*0.92;
    x=(1-0.97)/(250001-500000);
    y=1-x*(250001-Stkzahl);
    Kosten_Motor_Topologie=Kosten_Motor_Topologie*y;
elseif Stkzahl>500000
    Kosten_Motor_Topologie=Kosten_Motor_Topologie*0.8924;
    x=(1-0.92)/(500001-2000000);
    y=1-x*(500001-Stkzahl);
    Kosten_Motor_Topologie=Kosten_Motor_Topologie*y;
end

clearvars Kosten_Motor_VA Kosten_Motor_HA Magnetpreise x y