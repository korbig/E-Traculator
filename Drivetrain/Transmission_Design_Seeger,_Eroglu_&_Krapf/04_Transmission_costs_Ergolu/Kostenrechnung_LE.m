% In diesem Skript werden die Kosten der Leistungselektronik auf Basis
% erweiterter und optimierter parametrischer Modelle berechnet. Details
% dazu in der Masterarbeit von Eroglu.


%%

if Stkzahl<=5000
    Kosten_LE_VA=800+8*P_n_VA;
elseif Stkzahl>5000 && Stkzahl<=100000
    Kosten_LE_VA=145+7.5*P_n_VA;
elseif Stkzahl>100000 && Stkzahl<=250000
    Kosten_LE_VA=100+7*P_n_VA;
elseif Stkzahl>250000
    Kosten_LE_VA=90+6.5*P_n_VA;
end

if Stkzahl<=5000
    Kosten_LE_HA=800+8*P_n_HA;
elseif Stkzahl>5000 && Stkzahl<=100000
    Kosten_LE_HA=145+7.5*P_n_HA;
elseif Stkzahl>100000 && Stkzahl<=250000
    Kosten_LE_HA=100+7*P_n_HA;
elseif Stkzahl>250000
    Kosten_LE_HA=90+6.5*P_n_HA;
end
    
%%
clearvars P_n_VA P_n_HA