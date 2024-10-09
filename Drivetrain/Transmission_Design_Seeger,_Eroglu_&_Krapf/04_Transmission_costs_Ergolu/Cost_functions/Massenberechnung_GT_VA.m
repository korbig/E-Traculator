% in diesem Skript werden die Materialkosten des Getriebes berechnet

%% Materialdaten

Di_AL=2700; %Dichte Aluminium in kg/m^3
Di_ST=7700; %Dichte Stahllegierung in kg/m^3
Di_SL=7700; %Dichte Stahllegierung in kg/m^3

Ko_AL=2;    %Kosten Aluminium in €/kg
Ko_ST=1.5;  %Kosten Stahllergierung in €/kg
Ko_SL=2;    %Kosten Stahllergierung (einsatzgehärtet) in €/kg

%% Materialverluste

Ve_AL=0.1;          %Aluminiumverluste durch spanende Bearbeitung in %
Ve_ST=0.1;          %Stahlverluste durch spanende Bearbeitung in %
Ve_SL=0.1;          %Stahlverluste durch spanende Bearbeitung in %


%% Kosten der einzelnen Komponenten in €

MK_GH=m_GH*Ko_AL*(1+Ve_AL);

MK_ZR=m_ZR*Ko_SL*(1+Ve_SL)*0.66;

MK_OD_ZR=m_ZR_OD*Ko_SL*(1+Ve_SL);

MK_OD_KO=m_Korb*Ko_ST*(1+Ve_ST);

MK_eTV=m_eTV*Ko_SL*(1+Ve_SL);

%% Berechnung der Materialgesamtkosten abhängig von gewählter Topologie

   MK_gesamt_GT_OD=MK_GH+MK_ZR+MK_OD_ZR+MK_OD_KO;  

   MK_gesamt_GT_eTV=MK_GH+MK_ZR+MK_eTV;  


%% Gesamte Materialkosten in € inkl. MGK-Zuschlag (Stückzahlabhängig)

    if Stkzahl>=20000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.1;
        MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.1;
    elseif Stkzahl<20000 && Stkzahl>=3000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.15;
        MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.15;
    else Stkzahl<3000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.18;
        MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.18;
    end
    
%% Berechnung der Materialgesamtkosten abhängig von gewähltem Getriebetyp

if config.akt.az_VA==1 && config.akt.OD_VA==1
    MK_gesamt_GT=MK_gesamt_GT_OD;
elseif config.akt.az_VA==1 && config.akt.OD_VA==0
    MK_gesamt_GT=MK_gesamt_GT_eTV*1.1;
elseif config.akt.az_VA==0
    MK_gesamt_GT=MK_gesamt_GT_OD*0.9;
end

%%

clearvars delta_M_max deltaM_TV Di_SL imax Ko_SL m_eTV m_GH m_Korb...
    m_ZR m_ZR_OD Magnetpreise MK_eTV MK_gesamt_GT_eTV MK_gesamt_GT_OD...
    MK_GH MK_OD_KO MK_OD_ZR MK_ZR Ve_SL
