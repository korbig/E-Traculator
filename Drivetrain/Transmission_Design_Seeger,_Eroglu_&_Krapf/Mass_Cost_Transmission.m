function [C_TM] = Mass_Cost_Transmission(TM, n_n_mot, T_max_mot, is_OD, ratio_diff)
% This function calculates the costs of a Transmission. Therefore
% it uses the work of Ergolu (costs) and is in German.
% The program has been adapted by Sebatian Krapf for the use case without
% torque vecotoring

%07/02/2018

%adapted by Simon Mailhammer
%21/08/2023

%% Initialozation
%Amount of gears
% TM.
iGears= TM.i;                  %Übersetzung
i_zweite_Stufe = TM.i2; 
%i_differential = TM.i_differential; 
iGmax = iGears(1)/iGears(end);      %maximum gear ratio, needed for Naunheimer calculation
nGears= numel(iGears);           	%Anzahl
Max_M_Torque= T_max_mot;            %Nm
n_nominal_Trans=n_n_mot;            %min-1
is_OD = is_OD;                     	%open differential exist [binary]
vzks;                               %Initialisierung des vzks struct
Stkzahl = 1000;                     %production number  %% adabpted by Mailhammer

%% 1) Mass Calculation

% % add all inputs
% 
[m_GTR, m_ZR, m_GH ,m_ZR_OD, m_Korb, J_red_GTR, eff_gears, d_Rad, b_Rad, V_TM, ~, ~, ~, ~] ... 
    = Transmission_Mass_Inertia_Efficiency(iGears, nGears, Max_M_Torque, ... 
    n_nominal_Trans, i_zweite_Stufe, ratio_diff, vzkonst);
%  
% m_TM = m_GTR;
% %J_red_TM = J_red_GTR;
% %V_TM = pi*(d_Rad/2)^2 * b_Rad;  %%% Calculation is wrong! %%%
% 
% %Alternative regression function from Naunheimer
% m_GTR_Naunheimer = 0.1998*((Max_M_Torque*iGmax)^0.669 * numel(iGears)^0.334);


%% 2) Cost calculation
%% Material costs
COST_Material_transmission;      %An dieser Stelle werden den den dimensionierten Komponenten Materialkosten zugeordnet.

%% Fertigungskostenrechnung
COST_production_transmission;            %Stückzahabhängige Berechnung der Fertigungskosten

%% Combined costs
C_TM = 1.22 * (MK_gesamt_GT+cpp);  % !!! CHANGES HERE !!!  The factor 1.22 is the price index from 2017 to 2023

%Alternative regression function from Naunheimer
%This formula should return 1, for T=350, iGmax=5.5, n_gears = 6, BUT it doesnt
%C_TM_Naunheimer = 0.0183*((Max_M_Torque*iGmax)^0.512) * nGears^0.256; 

end