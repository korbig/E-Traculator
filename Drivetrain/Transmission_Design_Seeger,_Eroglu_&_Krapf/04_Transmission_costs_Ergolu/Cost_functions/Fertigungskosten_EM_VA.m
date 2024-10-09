%in diesem Skript werden die Fertigungskosten des Motors berechnet

%% Initialisierung der Fertigungsparameter abhängig von der gewählten Stückzahl
%Quelle: Obermayer [14] und Batpac [17]

if Standort==1      %Deutschland
    Ko_MA=25.5;     %Stundenlohn
    Ko_BB=3152;     %Kosten für Bebauung
elseif Standort==2  %USA
    Ko_MA=18;       %Stundenlohn
    Ko_BB=3000;     %Kosten für Bebauung
elseif Standort==3  %Rumänien
    Ko_MA=2.7;      %Stundenlohn
    Ko_BB=1492;     %Kosten für Bebauung
elseif Standort==4  %Tschechien
    Ko_MA=6.7;      %Stundenlohn
    Ko_BB=1629;     %Kosten für Bebauung
end


if Stkzahl>=20000
     
    Abs_GB=25;          %Abschreibungszeitraum für Gebäude
    Abs_MA=15;          %Abschreibungszeitraum für Maschinen
    Tage=220;           %Arbeitstage pro Jahr
    Schichten=3;        %Schichten pro Tag
    Stunden=8;          %Stunden pro Schicht
    MA=9;               %Produzierende MA pro Schicht (nur MA die tatsächlich Maschinen bedienen)
    OV_MA=0.4;          %Overhead für Personal in %
    Flaeche=20000;      %Erforderliche Hallenfläche in m^2
    OEE=0.8;            %Maschinen-OEE in %
    Zins=0.02;          %Kapitalzinssatz
    Energie=0.05;       %Energiekostenanteil
    
   if config.em.typ_EM_VA=='PSM'
    Investitionen_GS_PSM_AD;    %Investitionskosten für Anlagen
   else 
    Investitionen_GS_ASM_AD;    %Investitionskosten für Anlagen
   end
       
elseif Stkzahl<20000 && Stkzahl>=3000
    
    Abs_GB=25;          %Abschreibungszeitraum für Gebäude
    Abs_MA=15;          %Abschreibungszeitraum für Maschinen
    Tage=220;           %Arbeitstage pro Jahr
    Schichten=1;        %Schichten pro Tag
    Stunden=8;          %Stunden pro Schicht
    MA=9;               %Produzierende MA pro Schicht (nur MA die tatsächlich Maschinen bedienen)
    OV_MA=0.3;          %Overhead für Personal in %
    Flaeche=10000;      %Erforderliche Hallenfläche in m^2
    OEE=0.91;           %Maschinen-OEE in %
    Zins=0.02;          %Kapitalzinssatz
    Energie=0.04;       %Energiekostenanteil
       
   if config.em.typ_EM_VA=='PSM'
    Investitionen_KS_PSM_AD;     %Investitionskosten für Anlagen
   else 
    Investitionen_KS_ASM_AD;     %Investitionskosten für Anlagen
   end
   
   
else Stkzahl<3000
    
    Abs_GB=25;          %Abschreibungszeitraum für Gebäude
    Abs_MA=15;          %Abschreibungszeitraum für Maschinen
    Tage=220;           %Arbeitstage pro Jahr
    Schichten=1;        %Schichten pro Tag
    Stunden=8;          %Stunden pro Schicht
    MA=6;               %Produzierende MA pro Schicht
    OV_MA=0.2;          %Overhead für Personal in %
    Flaeche=8000;       %Erforderliche Hallenfläche in m^2
    OEE=0.91;           %Maschinen-OEE in %
    Zins=0.02;          %Kapitalzinssatz
    Energie=0.015;      %Energiekostenanteil

   if config.em.typ_EM_VA=='PSM'
    Investitionen_PT_PSM_AD;    %Investitionskosten für Anlagen
   else 
    Investitionen_PT_ASM_AD;    %Investitionskosten für Anlagen
   end
    
end

%% Fertigungskostenstruktur berechnen

Ko_Personal=Schichten*Tage*Stunden*Ko_MA*MA*(1+OV_MA); %Personalkosten pro Jahr
Ko_Maschinen=Invest/Abs_MA;                            %Maschinenkosten pro Jahr
Ko_Instandhaltung=(1-OEE)*Ko_Maschinen;                %Instandhaltungskosten pro Jahr
Ko_Kapital=(Flaeche*Ko_BB+Invest)*Zins;                %Kapitalkosten pro Jahr
Ko_Abs=(Flaeche*Ko_BB)/Abs_GB;                         %Abschreibungskosten pro Jahr
Ko_Energie=Invest*Energie;                             %Energiekosten pro Jahr

%Gesamte Fertigungskosten pro Jahr
Ko_Fertigung=Ko_Personal+Ko_Maschinen+Ko_Instandhaltung+Ko_Kapital+Ko_Abs+Ko_Energie; 

%aufgeteilt auf die Stkzahl
cpp=Ko_Fertigung/Stkzahl;

%% Skalierung der Fertigungskosten auf Nennleistung
%Skalierung der Fertigungskosten auf die Nennleistung der Maschine. Mit
%größer werdender Nennleistung steigen die Fertigungskosten andeutungsweise
%logarithmisch nach Ehrlenspiel [99] (Auslegung erfolgt auf 30 kW
%Nennleistung)

if P_n_VA<=20
    cpp=cpp*0.9;
elseif P_n_VA>20 && P_n_VA<=35
    cpp=cpp;
elseif P_n_VA>35 && P_n_VA<=50
    cpp=cpp*1.1;
elseif P_n_VA>50 && P_n_VA<=60
    cpp=cpp*1.15;
elseif P_n_VA>60 && P_n_VA<=70
    cpp=cpp*1.2;
elseif P_n_VA>70 && P_n_VA<=85
    cpp=cpp*1.25;
elseif P_n_VA>85 && P_n_VA<=100
    cpp=cpp*1.33;
elseif P_n_VA>100 && P_n_VA<=130
    cpp=cpp*1.40;
elseif P_n_VA>130
    cpp=cpp*1.48;    
end

%%

clearvars Abs_GB Abs_MA Energie Flaeche Invest Ko_Abs Ko_BB Ko_Energie Ko_Fertigung...
    Ko_Instandhaltung Ko_Kapital Ko_MA Ko_Maschinen Ko_Personal MA OEE OV_MA Stunden...
    Tage Zins Schichten