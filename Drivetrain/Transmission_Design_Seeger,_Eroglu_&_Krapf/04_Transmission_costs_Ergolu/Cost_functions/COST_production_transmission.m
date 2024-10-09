% adapted by Sebastian Krapf
% 07/02/2018

% adapted by Simon Mailhammer
% 23/11/2023

n_Gaenge = nGears; 
i_Gaenge = iGears;
Standort = 1;                       %location of production plant, "2" means USA

%% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% START %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% %%
%in diesem Skript werden die Fertigungskosten des Getriebes berechnet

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

%%% Mögliches Update der Lohnwerte %%%
% --> wurde umgangen durch Einberechnung des Inflationsfaktors
% Neue Quelle für Lohnkosten: IW-Trends 2/2019: Industrielle Arbeitskosten 
% im internationalen Vergleich
% if Standort==1      %Deutschland
%     Ko_MA=41;     %Stundenlohn  !!! geändert !!! vorher: 25.5
%     Ko_BB=3152;     %Kosten für Bebauung
% elseif Standort==2  %USA
%     Ko_MA=33.5;     %Stundenlohn  !!! geändert !!! vorher: 18
%     Ko_BB=3000;     %Kosten für Bebauung
% elseif Standort==3  %Rumänien
%     Ko_MA=5.8;      %Stundenlohn  !!! geändert !!! vorher: 2.7
%     Ko_BB=1492;     %Kosten für Bebauung
% elseif Standort==4  %Tschechien
%     Ko_MA=12.5;     %Stundenlohn  !!! geändert !!! vorher: 6.7
%     Ko_BB=1629;     %Kosten für Bebauung
% end



%% Fertigungskostenstrukturen

%Getriebe mit OD (Achszentrale Anordnung)
if n_Gaenge==1 && i_Gaenge<=6 && is_OD==1
     
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=11;                          %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.8;                        %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.05;                   %Energiekostenanteil
    Investitionen_GS_GT_1_1_OD_AD;  %Investitionskosten
       
elseif n_Gaenge==1 && i_Gaenge>6 && is_OD==1
    
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=12;                          %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.80;                       %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.05;                   %Energiekostenanteil
    Investitionen_GS_GT_2_1_OD_AD;  %Investitionskosten
    
elseif n_Gaenge>=2 && is_OD==1
    
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=15;                          %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.80;                       %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.10;                   %Energiekostenanteil
    Investitionen_GS_GT_2_1_OD_AD;  %Investitionskosten
    
% %Getriebe ohne OD (Radnahe Anordnung)

elseif n_Gaenge==1 && i_Gaenge<=6 && is_OD==0
     
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=8;                           %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.8;                        %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.05;                   %Energiekostenanteil
    Investitionen_GS_GT_1_1_AD;     %Investitionskosten
       
elseif n_Gaenge==1 && i_Gaenge>6 && is_OD==0
    
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=9;                           %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.80;                       %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.05;                   %Energiekostenanteil 
    Investitionen_GS_GT_2_1_AD;     %Investitionskosten
    
elseif n_Gaenge>=2 && is_OD==0
    
    Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
    Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
    Tage=220;                       %Arbeitstage pro Jahr
    Schichten=2;                    %Schichten pro Tag
    Stunden=8;                      %Stunden pro Schicht
    MA=12;                          %Produzierende MA pro Schicht
    OV_MA=0.4;                      %Overhead für Personal in %
    Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
    OEE=0.80;                       %Maschinen-OEE in %
    Zins=0.02;                      %Kapitalzinssatz
    Energie=0.10;                   %Energiekostenanteil
    Investitionen_GS_GT_2_2_AD;     %Investitionskosten
        
% %Getriebe mit eTV    
% 
% elseif n_Gaenge==1 && i_Gaenge<=6 && config.akt.eTV_HA==1
%     
%     Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
%     Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
%     Tage=220;                       %Arbeitstage pro Jahr
%     Schichten=2;                    %Schichten pro Tag
%     Stunden=8;                      %Stunden pro Schicht
%     MA=19;                          %Produzierende MA pro Schicht
%     OV_MA=0.4;                      %Overhead für Personal in %
%     Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
%     OEE=0.80;                       %Maschinen-OEE in %
%     Zins=0.02;                      %Kapitalzinssatz
%     Energie=0.15;                   %Energiekostenanteil
%     Investitionen_GS_GT_1_1_eTV_AD; %Investitionskosten  
% 
% elseif n_Gaenge==1 && i_Gaenge>6 && config.akt.eTV_HA==1
%     
%     Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
%     Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
%     Tage=220;                       %Arbeitstage pro Jahr
%     Schichten=2;                    %Schichten pro Tag
%     Stunden=8;                      %Stunden pro Schicht
%     MA=20;                          %Produzierende MA pro Schicht
%     OV_MA=0.4;                      %Overhead für Personal in %
%     Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
%     OEE=0.80;                       %Maschinen-OEE in %
%     Zins=0.02;                      %Kapitalzinssatz
%     Energie=0.15;                   %Energiekostenanteil
%     Investitionen_GS_GT_2_1_eTV_AD; %Investitionskosten   
%     
% elseif n_Gaenge>=2 && config.akt.eTV_HA==1    
%     
%     Abs_GB=25;                      %Abschreibungszeitraum für Gebäude
%     Abs_MA=15;                      %Abschreibungszeitraum für Maschinen
%     Tage=220;                       %Arbeitstage pro Jahr
%     Schichten=2;                    %Schichten pro Tag
%     Stunden=8;                      %Stunden pro Schicht
%     MA=22;                          %Produzierende MA pro Schicht
%     OV_MA=0.4;                      %Overhead für Personal in %
%     Flaeche=20000;                  %Erforderliche Hallenfläche in m^2
%     OEE=0.80;                       %Maschinen-OEE in %
%     Zins=0.02;                      %Kapitalzinssatz
%     Energie=0.15;                   %Energiekostenanteil
%     Investitionen_GS_GT_2_2_eTV_AD; %Investitionskosten 
%     
end

%% Fertigungskostenstruktur berechnen

Ko_Personal=Schichten*Tage*Stunden*Ko_MA*MA*(1+OV_MA);
Ko_Maschinen=Invest/Abs_MA;
Ko_Instandhaltung=(1-OEE)*Ko_Maschinen;
Ko_Kapital=(Flaeche*0.8*Ko_BB+Invest)*Zins;
Ko_Abs=(Flaeche*Ko_BB)/Abs_GB;
Ko_Energie=Invest*Energie;

Ko_Fertigung=Ko_Personal+Ko_Maschinen+Ko_Instandhaltung+Ko_Kapital+Ko_Abs+Ko_Energie;

cpp=Ko_Fertigung/100000;


if Stkzahl>=90000
        cpp=cpp;
elseif Stkzahl>=80000 && Stkzahl<90000
        cpp=cpp*1.1;  
elseif Stkzahl>=70000 && Stkzahl<80000
        cpp=cpp*1.15;  
elseif Stkzahl>=50000 && Stkzahl<70000
        cpp=cpp*1.2;  
elseif Stkzahl>=30000 && Stkzahl<50000
        cpp=cpp*1.25;   
elseif Stkzahl>=20000 && Stkzahl<30000
        cpp=cpp*1.3;  
elseif Stkzahl>=10000 && Stkzahl<20000
        cpp=cpp*1.35; 
elseif Stkzahl>=6000 && Stkzahl<10000
        cpp=cpp*1.4; 
elseif Stkzahl>=5000 && Stkzahl<6000
        cpp=cpp*1.45; 
elseif Stkzahl>=3000 && Stkzahl<5000
        cpp=cpp*1.5; 
elseif Stkzahl<3000
        cpp=cpp*1.55;
end


%% Löschen nicht benötigter Variablen.

clearvars Abs_GB Abs_MA Di_AL Di_ST Energie Flaeche i_Gaenge Invest ...
    Ko_Abs Ko_AL Ko_BB Ko_Energie Ko_Fertigung Ko_Instandhaltung Ko_Kapital...
    Ko_MA Ko_Maschinen Ko_Personal Ko_ST MA n_Gaenge OEE OV_MA Schichten Stunden...
    Tage Ve_AL Ve_ST Zins