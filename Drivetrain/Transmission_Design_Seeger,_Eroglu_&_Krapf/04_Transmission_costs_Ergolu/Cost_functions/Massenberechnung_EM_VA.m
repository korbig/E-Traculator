1% in diesem Skript werden die Materialkosten des Motors berechnet

%% Materialdaten

Di_EB=7600; %Dichte Elektroblech in kg/m^3          Quelle: [12]
Di_KD=8920; %Dichte Kupferdraht in kg/m^3           Quelle: [12]
Di_AL=2700; %Dichte Aluminium in kg/m^3             Quelle: [36]
Di_ST=7700; %Dichte Stahllegierung in kg/m^3        Quelle: [108]
Di_MG=7400; %Dichte Magnetwerkstoff in kg/m^3       Quelle: [107]



%% Materialverluste

Ve_EB=0.4;          %Stanzverluste in %                                 Quelle: [12]
Ve_AL=0.15;         %Aluminiumverluste durch spanende Bearbeitung in %  Quelle: [93]
Ve_ST=0.1;          %Stahlverluste durch spanende Bearbeitung in %      Quelle: [93]
Ve_KU=0.1;          %Kupferverluste in %                                Quelle: [93]
    

%% Masse Elektroblech in kg

    Masse_EB=MV*Di_EB*(1-Ve_EB);   

%% Masse Kupferdraht in kg

    Masse_KD=(A_wS/1000000)*l_WK*Di_KD;   

%% Masse Aluminiumlegierung in kg

    Masse_AL=((((D_a+0.015)^2*pi/4)-(D_a^2*pi/4))+((D_a+0.04)^2*pi/4*0.01*2))*l_fe*Di_AL;   

%% Masse Stahllegierung in kg

    Masse_ST=((D*0.5)^2*pi/8)*l_fe*Di_ST;   

%% Masse Magnete in kg (nur PSM)

if config.em.typ_EM_VA=='PSM';
    Masse_MG=(((D+0.008)^2*pi/4)-(D^2*pi/4))*l_fe*0.9*Di_MG;   
else  
    Masse_MG=0; 
end

%% Masse Rotorkäfig in kg (nur ASM)

if config.em.typ_EM_VA=='PSM';
    Masse_RK=0;   
else  
    Masse_RK=(A_wL*l_fe/1000000)*Di_KD; 
end

%% Gesamtmasse

Masse_Motor_VA=(Masse_AL+Masse_EB+Masse_KD+Masse_MG+Masse_RK+Masse_ST);



