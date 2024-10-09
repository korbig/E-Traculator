% In diesem Skript werden die einzelnen Kostenbestandteile auf Basis der
% Maschinendimensionierung berechnet. 


%% Maschinendimensionierung

Maschinenauslegung_HA;              %Ausleung der Drehstrommaschine (Detaillierte Informationen hierzu finden sich in der MA und [23];[30];[88])

%% Materialkostenrechnung

Materialkostenrechnung_EM_HA;       %An dieser Stelle werden den den dimensionierten Komponenten Materialkosten zugeordnet.

%% Anbauteilkostenrechnung

Anbauteilkosten_EM_HA;              %Stückzahabhängige Berechnung der Anbauteilkosten

%% Fertigungskostenrechnung

Fertigungskosten_EM_HA;             %Stückzahabhängige Berechnung der Fertigungskosten

%% Berechnung der gesamten Herstellkosten eines Motors
Kosten_Motor_HA=MK_gesamt_HA+K_Anbauteile+cpp;

clearvars K_Anbauteile MK_gesamt_HA cpp