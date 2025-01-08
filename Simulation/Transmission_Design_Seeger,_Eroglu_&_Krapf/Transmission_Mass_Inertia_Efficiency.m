 function [m_GTR, m_ZR, m_GH ,m_ZR_OD, m_Korb, J_red_GTR, eff_gears, d_Rad, b_Rad, V_TM, d1_TM, d2_TM, L_TM, x_TM] ... 
     = Transmission_Mass_Inertia_Efficiency(i_Gaenge, n_Gaenge, M_EM_max, ... 
     n_nenn_GTR, i_zweite_Stufe, i_differential, vzkonst)

%adapted by Sebastian Krapf
%07/02/2018

%adapted by Simon Mailhammer
%21/08/2023
 
 %% ÜBERSICHT

%Erweiterung der Pesce-Getriebeberechnung um eine Wirkungsgradberechnung
%und mehr Möglichkeiten, verschiedene Getriebe abzubilden: Mehrgängig mit
%bis zu drei Gängen und gemeinsamer letzter Stufe

%Berechnung der Breite und Durchmesser der verwendeten Zahnräder für das
%zweistufige Getriebe, um daraus das Trägheitsmoment und die Masse bestimmen zu können

%% Vorgaben
%maximale Übersetzung mit einer Stufe
%imax = vzkonst.imax_Stufe;
%% Berechnung der Hv und der Dimensionen, der Einzelmassen und -trägheiten

if n_Gaenge == 1
    if i_zweite_Stufe == 1  %bis imax einstufig
        [d1,d2,b,z1,m] = festigkeit_G1_S1(M_EM_max,i_Gaenge(1),n_nenn_GTR,vzkonst);
        B(1,1) = d1;
        B(1,2) = d2;
        d_Rad = d2;
        b_Rad = b;
        Hv.G1 = calchv(i_Gaenge(1), z1, vzkonst);
        %Zahnradmasse
        m_ZR = Masse_Zahnr_1stg(d1,b,d2);
        %Gehäusemasse
        [V_i_1,V_a_1, d1_TM, d2_TM, L_TM, x_TM]= Volumen_Geh_1stg(b,d1,i_Gaenge(1),m);
        V_TM = V_a_1;
        m_GH = Masse_Geh_1stg(V_i_1,V_a_1);
        %Trägheit
        J_red = calcJ_S1(b,d1,i_Gaenge(1));
        %save('.\mat-Files\Getriebedaten\Daten_1S1G','B');
    elseif i_zweite_Stufe > 1 %zweistufig
        i_Stufe_1 = 0.8*i_Gaenge(1)^(2/3);  %nach NWH S.261
        i_Stufe_2 = i_Gaenge(1)/i_Stufe_1;   %%% BIG CHANGES HERE %%%

%        i_Stufe_1 = i_Gaenge(1)/i_zweite_Stufe; %%% Changed %%%  %adapted by Sebastian Krapf, because TM has been designed already 
%        i_Stufe_2 = i_zweite_Stufe; %adapted by Sebastian Krapf, because TM has been designed already 
        
        A(1,1) = i_Stufe_1;
        A(1,2) = i_Stufe_2;
        [d1,d2,d3,d4,b12,b34,z1,z3,m] = festigkeit_G1_S2(M_EM_max, i_Stufe_1, i_Stufe_2, n_nenn_GTR, vzkonst);
        B(1,1) = d1;
        B(1,2) = d2;
        B(1,3) = d3;
        B(1,4) = d4;
        d_Rad = d4;
        B(1,5) = b12;
        B(1,6) = b34;
        b_Rad = b34;
        i_Stufen = [i_Stufe_1, i_Stufe_2];
        z_Ritzel = [z1, z3];
        Hv.G1 = calchv(i_Stufen, z_Ritzel, vzkonst);    %das gibt gleich nen 1x2-Vektor
        %Zahnradmasse
        m_ZR = Masse_Zahnr_2stg(d1,d2,d3,d4,b12,b34);
        C(1,1) = m_ZR;
        %Gehäusemasse
        [V_i_2,V_a_2, d1_TM, d2_TM, L_TM, x_TM]=Volumen_Geh_2stg(b12,b34,d1,d3,i_Stufe_1,i_Stufe_2,m);
        V_TM = V_a_2;
        m_GH = Masse_Geh_2stg(V_i_2,V_a_2);
        C(1,2) = m_GH;
        %Trägheit
        J_red = calcJ_S2(b12,b34,d1,d3,i_Stufe_1,i_Stufe_2);
        %save('.\mat-Files\Getriebedaten\Daten_2S1G','A','B','C');
    else
        disp('Transmission is not single-, nor two speed. Check Code!');
    end
else
    if i_zweite_Stufe == 1 %einstufig
        B = zeros(n_Gaenge,2);
        for j = 1:n_Gaenge
            [d1(j),d2(j),b(j),z1(j),m(j)] = festigkeit_G1_S1(M_EM_max,i_Gaenge(j),n_nenn_GTR,vzkonst);
            B(j,1) = d1(j);
            B(j,2) = d2(j);
            d_Rad = d2(1);
            b_Rad = b(1);
            Hv_Gang = calchv(i_Gaenge(j), z1(j), vzkonst);
            eval(['Hv.G' num2str(j) '=Hv_Gang;']);
            %Zahnradmasse pro Gang
            m_ZR_S1(j) = Masse_Zahnr_1stg(d1(j),b(j),d2(j));
            %Trägheit pro Gang: Trägheit ist gangabhängig, nur der
            %eingelegte Gang dreht mit, also keine Summierung wie in
            %früheren Versionen; stattdessen Vektor
            J_red_S1(j) = calcJ_S1(b(j),d1(j),i_Gaenge(j));
        end
        %Gehäusemasse
        %relevante Stufen: erste und letzte, plus Breiten b jedes Ganges
        [V_i_1,V_a_1, d1_TM, d2_TM, L_TM, x_TM]= Volumen_Geh_1stg_xG(b,d1,i_Gaenge,m,n_Gaenge);
        V_TM = V_a_1;
        m_GH = Masse_Geh_1stg(V_i_1,V_a_1);
        m_ZR = sum(m_ZR_S1);
        J_red = J_red_S1; %ist Vektor
        %save('.\mat-Files\Getriebedaten\Daten_1S2G','B');
    elseif i_zweite_Stufe > 1 %zweistufig
        %Problem: zweite Stufe muss gleich sein
          i_Stufe_1 = 0.8*i_Gaenge(1)^(2/3);  %die ist variabel    %%% BIG CHANGES HERE
          i_Stufe_2 = i_Gaenge(1)/i_Stufe_1;  %die bleibt jetzt

%        i_Stufe_1 = i_Gaenge/i_zweite_Stufe; %%% Changed %%%  %adapted by Sebastian Krapf, because TM has been designed already 
%        i_Stufe_2 = i_zweite_Stufe; %adapted by Sebastian Krapf, because TM has been designed already before

         A = zeros(n_Gaenge,2); %Speichermatrix für die Übersetzungen zum anschauen nachher
         B = zeros(n_Gaenge,6);%SpM für die Durchmesser aller vier ZR und der zwei Stufenbreiten jedes Gangs
         C = zeros(n_Gaenge,3);%SpM mit den Massen der ersten Stufen in der ersten Spalte, der zweiten Stufe in der zweiten und dem Geh. in der 3.
        for j = 1:n_Gaenge
            i_Stufe_1 = i_Gaenge(j)/i_Stufe_2; %%% Changed %%%  %adapted by Sebastian Krapf, because TM has been designed already 
%             i_Stufe_2 = i_Stufe_2_fix;
            A(j,1) = i_Stufe_1;
            A(j,2) = i_Stufe_2;
            [d1(j),d2(j),d3,d4,b12(j),b34,z1,z3,m] = festigkeit_G1_S2(M_EM_max, i_Stufe_1, i_Stufe_2,n_nenn_GTR,vzkonst);
            %d3, d4 bei Gang 2 und aufwärts mit den Werten von Gang 1
            %überschreiben
            if j >= 2
                d3 = B(1,3); d4 = B(1,4); b34 = B(1,6);
            end
            B(j,1) = d1(j);
            B(j,2) = d2(j);
            B(j,3) = d3;
            B(j,4) = d4;
            d_Rad = d4;
            B(j,5) = b12(j);
            B(j,6) = b34;
            b_Rad = b34;
            Hv_Stufe_1 = calchv(i_Stufe_1, z1, vzkonst);                         %Hv für die beiden Stufen
            Hv_Stufe_2 = calchv(i_Stufe_2, z3, vzkonst); 
            eval(['Hv.G' num2str(j) '=[Hv_Stufe_1, Hv_Stufe_2];']);             %Zuweisung zur Gangnummer
            %Masse der Zahnräder pro Gang
            m_ZR_S1(j) = Masse_Zahnr_1stg(d1(j),b12(j),d2(j));  %Vektor mit den Massen der ersten Stufen jedes Ganges
            m_ZR_S2 = Masse_Zahnr_1stg(d3,b34,d4);     %kein Vektor; wird zwar jedes Mal neu berechnet, aber die Übergabewerte sind nur von i_Stufe_2 abhängig und deshalb konstant
            C(j,1) = m_ZR_S1(j);
            C(1,2) = m_ZR_S2;
            %Trägheiten der Zahnräder pro Gang
            J_halbred_S1(j) = calcJ_S1(b12(j),d1(j),i_Stufe_1); %auf die Drehzahl des Rades 2 reduzierte Trägheit der ersten Stufen
            J_red_S1(j) = i_Stufe_2^2.*J_halbred_S1(j);      %auf die Abtriebsdrehzahl reduzierte Trägheiten der ersten Stufen, Vektor
            J_red_S2 = calcJ_S1(b34,d3,i_Stufe_2);          %auf die Abtriebsdrehzahl reduzierte Trägheit der zweiten Stufe, Skalar
        end
        %Gehäusemasse
        i_Stufe_1 = i_Gaenge(1)/i_Stufe_2;  %%% Changed %%%   %i_Stufe_1 wieder zurück auf den ersten Gang setzen
        [V_i_2,V_a_2, d1_TM, d2_TM, L_TM, x_TM]=Volumen_Geh_2stg_xG(b12,b34,d1,d3,i_Stufe_1,i_Stufe_2,m,n_Gaenge);
        V_TM = V_a_2;
        m_GH = Masse_Geh_2stg(V_i_2,V_a_2);
        C2(1,3) = m_GH;
        m_ZR = sum(m_ZR_S1)+m_ZR_S2; %Skalar
        J_red = J_red_S1 + J_red_S2;%Vektor
        %save('.\mat-Files\Getriebedaten\Daten_2S2G','A','B','C');
    else
        disp('Transmission is not single-, nor two speed. Check Code!');
    end   
end

%% WKG berechnen und ausgeben
mu = vzkonst.mu;
eff_gears = calcwkg(Hv, mu);
%mitlaufende Gänge berücksichtigen -> jeder maximale Gangwirkungsgrad wird
%um n_mitlaufendeGänge*eta_leer verschlechtert
eta_leer = 0.99;    %Pesce/Literatur
eff_gears = eff_gears.*eta_leer^(n_Gaenge-1);
%Kein Getriebe vorhanden? Dann:
if all(i_Gaenge == 1)
    eff_gears = 1;
end

%% Berechnung der Getriebemasse
m_GTR = m_ZR + m_GH;
%  if all(i_Gaenge == 1)
%      m_GTR = 0;
%  end

%% Berechnung des auf die Raddrehzahl reduzierten Trägheitsmoments
J_red_GTR = J_red;
if all(i_Gaenge == 1)
    J_red_GTR = 0;
end

%% Massenberechnung der Komponenten Planeten, Sonnen, Ausgleichswellen und Körbe über (abgespeicherte) Regressionen, weil besser als Modell
m_ZR_OD = 0; %init mass of differential and adapt only if there is a differential
m_Korb = 0; %init mass of differential and adapt only if there is a differential
if i_differential > 1
    M_Diff_max = M_EM_max*i_differential;   % SM: Fehler hier? Laut SA Seeger wird hier das Eingangsdrehmoment des Diffs berechnet. 
                                            %     Müsste aber theoretisch
                                            %     mit der Übersetzung des
                                            %     Getriebes berechnet
                                            %     werden. 

    load('Massenkoeffizienten_OD_planet.mat');
    load('Massenkoeffizienten_OD_sun.mat');
    load('Massenkoeffizienten_OD_shaft.mat');
    load('Massenkoeffizienten_OD_case.mat');
    %load('./mat-Files/Regressionen/Massenkoeffizienten_OD_Komp.mat');
    
    m_Planeten = p_planet(1)*M_Diff_max + p_planet(2);
    m_Sonnen = p_sun(1)*M_Diff_max + p_sun(2);
    m_Ausgleichswelle = p_shaft(1)*M_Diff_max + p_shaft(2);
    m_Korb = p_case(1)*M_Diff_max + p_case(2);
    m_OD = m_Planeten + m_Sonnen + m_Ausgleichswelle + m_Korb;
    %m_OD = p_Komp(1)*M_Diff_max + p_Komp(2);
    m_ZR_OD= m_Sonnen+m_Planeten+m_Ausgleichswelle;
end
end

 

