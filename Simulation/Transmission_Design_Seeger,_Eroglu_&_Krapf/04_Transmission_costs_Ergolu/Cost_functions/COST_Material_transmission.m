% in diesem Skript werden die Materialkosten des Getriebes berechnet

%% Materialdaten

Di_AL=2700; %Dichte Aluminium in kg/m^3         Quelle: [34]
Di_ST=7700; %Dichte Stahllegierung in kg/m^3    Quelle: [34]
Di_SL=7700; %Dichte Stahllegierung in kg/m^3    Quelle: [34]

Ko_AL=3.6;  %Kosten Aluminium in €/kg  Quelle: [34]
Ko_ST=1.5;  %Kosten Stahllergierung in €/kg  Quelle: [12]
Ko_SL=2.0;  %Kosten Stahllergierung (einsatzgehärtet) in €/kg  Quelle: [12]

%%% Mögliches Update der Kostenwerte %%%
% --> wurde umgangen durch Einberechnung des Inflationsfaktors
% Quelle für neue Kostenwerte: Diss. König: Methodik zur Auslegung von
% autonomen Fahrzeugkonzepten (Anhang)
% (Alternative Kostenquelle mit deutlich höheren Preisen: Fries et. al.
% (2017): An Overview of Costs for Vehicle Components, Fuels, Greenhouse
% Gas Emissions and Total Cost of Ownership (Update 2017))
% Ko_AL=3.7;  %Kosten Aluminium in €/kg  !!! geändert !!! vorher: 3.6  Quelle: [34]
% Ko_ST=2.7;  %Kosten Stahllergierung in €/kg  !!! geändert !!! vorher: 1.5 Quelle: [12]
% Ko_SL=3.2;  %Kosten Stahllergierung (einsatzgehärtet) in €/kg  !!! geändert !!! vorher: 2.0  Quelle: [12]



%% Materialverluste

Ve_AL=0.1;          %Aluminiumverluste durch spanende Bearbeitung in %   Quelle: [80]
Ve_ST=0.1;          %Stahlverluste durch spanende Bearbeitung in %       Quelle: [80]
Ve_SL=0.1;          %Stahlverluste durch spanende Bearbeitung in %       Quelle: [80]


%% Kosten der einzelnen Komponenten in €

MK_GH=m_GH*Ko_AL*(1+Ve_AL);             %Materialkosten Gehäuse
    
MK_ZR=m_ZR*Ko_SL*(1+Ve_SL);             %Materialkosten Getriebezahnräder

MK_OD_ZR=m_ZR_OD*Ko_SL*(1+Ve_SL);       %Materialkosten OD-Zahnräder

MK_OD_KO=m_Korb*Ko_ST*(1+Ve_ST);        %Materialkosten OD-Korb  

% MK_eTV=m_eTV*Ko_SL*(1+Ve_SL);           %Materialkosten eTV-Zahnräder

%% Berechnung der Materialgesamtkosten abhängig von gewählter Topologie

   MK_gesamt_GT_OD=MK_GH+MK_ZR+MK_OD_ZR+MK_OD_KO;  
   
   MK_gesamt_GT_ohne_OD=MK_GH+MK_ZR;
%    
%    MK_gesamt_GT_eTV=MK_GH+MK_ZR+MK_eTV;  
% 

%% Gesamte Materialkosten in € inkl. MGK-Zuschlag (Stückzahlabhängig)
%Zuschlagskosten nach Ehrenspiel adabtiert für verschiedene Stückzahlen [99]

    if Stkzahl>=20000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.1;
        MK_gesamt_GT_ohne_OD=MK_gesamt_GT_ohne_OD*1.1;
%         MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.1;
    elseif Stkzahl<20000 && Stkzahl>=3000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.15;
        MK_gesamt_GT_ohne_OD=MK_gesamt_GT_ohne_OD*1.15;
%         MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.15;
    elseif Stkzahl<3000
        MK_gesamt_GT_OD=MK_gesamt_GT_OD*1.18;
        MK_gesamt_GT_ohne_OD=MK_gesamt_GT_ohne_OD*1.18;
%         MK_gesamt_GT_eTV=MK_gesamt_GT_eTV*1.18;
    end
    
%% Zuordnung der Materialgesamtkosten abhängig von gewähltem Getriebetyp

if is_OD == 1
    MK_gesamt_GT=MK_gesamt_GT_OD;
% elseif config.akt.az_HA==1 && config.akt.OD_HA==0 && config.akt.eTV_HA==1
%     MK_gesamt_GT=MK_gesamt_GT_eTV;
elseif is_OD == 0
    MK_gesamt_GT=MK_gesamt_GT_ohne_OD;
% elseif config.akt.az_HA==0
%     MK_gesamt_GT=MK_gesamt_GT_ohne_OD;
end

%%

clearvars delta_M_max deltaM_TV Di_SL imax Ko_SL m_eTV m_GH m_Korb...
    m_ZR m_ZR_OD Magnetpreise MK_eTV MK_gesamt_GT_eTV MK_gesamt_GT_OD...
    MK_GH MK_OD_KO MK_OD_ZR MK_ZR Ve_SL MK_gesamt_GT_ohne_OD
