% in diesem Skript werden die Materialkosten des Motors berechnet

%% Materialdaten

Di_EB=7600; %Dichte Elektroblech in kg/m^3          Quelle: [12]
Di_KD=8920; %Dichte Kupferdraht in kg/m^3           Quelle: [12]
Di_AL=2700; %Dichte Aluminium in kg/m^3             Quelle: [34]
Di_ST=7700; %Dichte Stahllegierung in kg/m^3        Quelle: [34]
Di_MG=7400; %Dichte Magnetwerkstoff in kg/m^3       Quelle: [94]

Ko_EB=1;    %Kosten Elektroblech in €/kg            Quelle: [12]
Ko_KD=10;   %Kosten Kupferdraht in €/kg             Quelle: [12]
Ko_AL=3.6;  %Kosten Aluminium in €/kg               Quelle: [34]
Ko_ST=1.5;  %Kosten Stahllergierung in €/kg         Quelle: [12]
Ko_KU=8;    %Kosten von reinem Kupfer in €/kg       Quelle: [12]

if Magnetpreise==1                         
    Ko_MG=81;   %Kosten Magnete bei stabilem Preisniveau €/kg 
elseif Magnetpreise==2
    Ko_MG=40;    %Kosten Magnete bei sinkendem Preisniveau €/kg
elseif Magnetpreise==3
    Ko_MG=200;  %Kosten Magnete bei steigendem Preisniveau €/kg 
end
% Szenarien wurden auf Grundlage des aktuellen Preises [94] und zukünftigen Szenarien berechnet [93]

Ko_KL=0.2*P_n_HA;      %Kosten in € Kleber skaliert mit Nennleistung             Quelle: in Anlehnung an [12]
Ko_HZ=0.15*P_n_HA;     %Kosten in € Harz skaliert mit Nennleistung               Quelle: in Anlehnung an [12]
Ko_IS=0.015*P_n_HA;    %Kosten in € Isoliermaterial skaliert mit Nennleistung    Quelle: in Anlehnung an [12]

%% Materialverluste

Ve_EB=0.4;          %Stanzverluste in %                                     Quelle: [12]
Ve_KD=0.5;          %Kupferverluste in den Wicklköpfen in % -->resultiert aus der empirisch ermittelten Wickelkopflänge
Ve_AL=0.15;         %Aluminiumverluste durch spanende Bearbeitung in %      Quelle: [80]
Ve_ST=0.1;          %Stahlverluste durch spanende Bearbeitung in %          Quelle: [80]


%% Kosten Elektroblech in €

    MK_EB=MV*Di_EB*Ko_EB*(1+Ve_EB);   

%% Kosten Kupferdraht in €

    MK_KD=(A_wS/1000000)*l_WK*Di_KD*Ko_KD*(1+Ve_KD);   

%% Kosten Aluminiumlegierung in €

if config.em.typ_EM_HA=='PSM';
    MK_AL=((((D_a+0.04)^2*pi/4)-(D_a^2*pi/4))+((D_a+0.04)^2*pi/4*0.02*2))*l_fe*Di_AL*Ko_AL*(1+Ve_AL);   
else  
    MK_AL=((((D_a+0.04)^2*pi/4)-(D_a^2*pi/4))+((D_a+0.04)^2*pi/4*0.02*2))*l_fe*Di_AL*Ko_AL*(1+Ve_AL)*1.5;
end
%% Kosten Stahllegierung in €

if config.em.typ_EM_HA=='PSM'; %Allgemeiner Längenfaktor für Wellen=2-->Leichte Adaptierung der Wellenlänge von ursprünglich Faktor 2 für die Motorentypen, da PSM kleiner baut (Verhältnis wurde in Relation zur Leistungsdichte der Maschinentypen gewählt)
    MK_ST=((D_a*0.5)^2*pi/4)*l_fe*1.8*Di_ST*Ko_ST*(1+Ve_ST);   
else  
    MK_ST=((D_a*0.5)^2*pi/4)*l_fe*2.1*Di_ST*Ko_ST*(1+Ve_ST); 
end

%% Kosten Magnete in € (nur PSM)

if config.em.typ_EM_HA=='PSM'; % Quelle für Magnethöhe [96] und [12]. 
    MK_MG=(((D+0.008)^2*pi/4)-(D^2*pi/4))*l_fe*Di_MG*Ko_MG;   
else  
    MK_MG=0; 
end

%% Kosten Rotorkäfig aus Aluminium (nur ASM)

if config.em.typ_EM_HA=='PSM';
    MK_RK=0;   
else  
    MK_RK=(A_wL*l_WK/1000000)*Di_KD*Ko_KU*(1+Ve_ST); 
end

%% Kosten Isolierung, Harz und Kleber in €

if config.em.typ_EM_HA=='PSM';
    MK_KL=Ko_KL+Ko_HZ+Ko_IS;   
else  
    MK_KL=Ko_HZ+Ko_IS; 
end
MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL);
%% Gesamte Materialkosten in € inkl. MGK-Zuschlag (Stückzahlabhängig)
%Zuschlagskosten nach [98] adabtiert für verschiedene Stückzahlen nach [99]

if config.em.typ_EM_HA=='PSM'
    if Stkzahl>=20000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.1;
    elseif Stkzahl<20000 && Stkzahl>=3000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.16;  
    else Stkzahl<3000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.18;
    end
else %Aufgrund der höheren Materialquantität sind die MGK-Zuschläge für ASM leicht erhöht
     if Stkzahl>=20000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.12;
    elseif Stkzahl<20000 && Stkzahl>=3000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.17;  
    else Stkzahl<3000
        MK_gesamt_HA=(MK_AL+MK_EB+MK_KD+MK_MG+MK_RK+MK_ST+MK_KL)*1.28;
    end
end
%%

clearvars A_wL A_wS D D_a Di_AL Di_EB Di_KD Di_MG Di_ST Ko_AL Ko_EB Ko_HZ...
    Ko_IS Ko_KD Ko_KL Ko_KU Ko_MG Ko_ST l_fe MK_AL MK_EB MK_KD MK_KL MK_MG...
    MK_RK MK_ST Motorvolumen N_S Ve_AL Ve_EB Ve_KD Ve_ST P_n
