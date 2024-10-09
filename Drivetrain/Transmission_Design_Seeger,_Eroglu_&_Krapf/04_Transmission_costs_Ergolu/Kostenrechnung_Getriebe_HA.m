% In diesem Skript werden die einzelnen Kostenbestandteile auf Basis der
% Maschinendimensionierung berechnet. 


%% Maschinendimensionierung

Getriebeauslegung_HA;              %Auslegung der Getriebekomponenten nach Seeger 

%% Materialkostenrechnung

Materialkostenrechnung_GT_HA;      %An dieser Stelle werden den den dimensionierten Komponenten Materialkosten zugeordnet.

%% Anbauteilkostenrechnung

Anbauteilkosten_GT_HA;             %Berechnung der Anbauteilkosten          

%% Fertigungskostenrechnung

Fertigungskosten_GT_HA;            %Stückzahabhängige Berechnung der Fertigungskosten

%%
Kosten_Getriebe_HA=MK_gesamt_GT+K_Anbauteile+cpp;

clearvars K_Anbauteile MK_gesamt_GT cpp