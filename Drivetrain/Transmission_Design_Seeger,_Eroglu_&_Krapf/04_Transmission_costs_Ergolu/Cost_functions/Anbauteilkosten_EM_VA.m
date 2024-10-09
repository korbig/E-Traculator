%in diesem Skript werden die Anbaukosten für einen Elektromotor berechnet.
%Es erfolgt eine stückzahlvariable Auswahl der Anbauteile und die Lager
%skalieren mit der Nennleistung (aus SKF-Lagerkatalog).
%Quelle für stückzahlabhängige Anbauteilkosten von Elektromotoren [12].

if config.akt.az_VA==1 %Berechnung der korrekten Nennleistung je Motor abhängig von der gewählten Topologie
    P_n_VA_ANB=P_n_VA;
else 
    P_n_VA_ANB=P_n_VA*2;
end


if Stkzahl>=20000
    Resolver=29;
    Stecker=3;
    NTC=0.8;
    Schrauben=1+0.0111*P_n_VA_ANB;
    Lager=8+0.133*P_n_VA_ANB;
    Uebriges=3+0.02*P_n_VA_ANB;
    
    K_Anbauteile=Resolver+Stecker+NTC+Schrauben+Lager+Uebriges;
      
elseif Stkzahl<20000 && Stkzahl>=3000
    Resolver=32;
    Stecker=4;
    NTC=1;
    Schrauben=3;
    Lager=20+0.333*P_n_VA_ANB;
    Uebriges=5;
    
    K_Anbauteile=Resolver+Stecker+NTC+Schrauben+Lager+Uebriges;
      
else Stkzahl<3000
    Resolver=40;
    Stecker=10;
    NTC=2;
    Schrauben=3;
    Lager=40+0.333*P_n_VA_ANB;
    Uebriges=7;
    
    K_Anbauteile=Resolver+Stecker+NTC+Schrauben+Lager+Uebriges;
end
  %%  
clearvars Resolver Stecker NTC Schrauben Lager Uebriges P_n_VA_ANB