% In diesem Skript werden die einzelnen Kostenbestandteile auf Basis der
% Maschinendimensionierung berechnet. 

%% Maschinendimensionierung

Getriebeauslegung_VA;              %Auslegung der Getriebekomponenten nach Seeger 

%% Materialkostenrechnung

Materialkostenrechnung_GT_VA;      %An dieser Stelle werden den den dimensionierten Komponenten Materialkosten zugeordnet.

%% Anbauteilkostenrechnung

Anbauteilkosten_GT_VA;             %Berechnung der Anbauteilkosten

%% Fertigungskostenrechnung

Fertigungskosten_GT_VA;            %Stückzahabhängige Berechnung der Fertigungskosten

%%
Kosten_Getriebe_VA=MK_gesamt_GT+K_Anbauteile+cpp;


clearvars K_Anbauteile MK_gesamt_GT cpp