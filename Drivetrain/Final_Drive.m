function [FD] = Final_Drive(FD, topo, side)
%% Mass and Cost of Final drives
% Calculate the mass and cost of all different final drive Versions:
% Rear: 1. wheel-near motors
%       2. axle-near motors
% Front: 1. wheel-near motors
%        2. axle-near motors
%        3. 2WD  --> no motors at all.

% Efficiency is calculated in the Drivetrain design function

% Size components for maximum 50 kW, because this is the overall tractor
% power
if FD.pwr > 50
    FD.pwr = 50;
end

WH_weight = 14.53; % [kg] Wheel hub mass calculated in Appendix based on Liebherr technical drawing
WH_cost = WH_weight * 3.2; % [€] derived from Dissertation Adrian König - Anhang E  (Getriebe)

is_2WD = FD.i_diff == 0;

if topo == 4 && side == "rear"   % Base version rear: empty axle (without differential and shaft) but with planetary wheel-hubs
    FD.m = 2* WH_weight;                    % Here needed: only planetary wheel-hubs which are part of all configurations
    FD.C = 2* WH_cost;                            
elseif topo == 2 && side == "rear"  % Here needed: Differential + shaft (+ wheel-hub planetarys)
    [FD.m_diff, FD.C_diff, l_diff] = Differential_Calculation(FD); % Mass of differential gear wheels but without housing, because gear wheels are integrated in axle
    [shaft_weight, shaft_cost] = Shaft_Calculation(FD.T_input * FD.i_diff, l_diff);
    FD.m = FD.m_diff + 2* shaft_weight + 2* WH_weight;
    FD.C = FD.C_diff + 2* shaft_cost + 2* WH_cost;
elseif topo == 4 && side == "front" && not(is_2WD)
    FD.m = 2* WH_weight;  % motors are integrated into empty axle that is part of all topologies
    FD.C = 2* WH_cost;    % --> only wheel hub planetary needed
elseif topo == 2 && side == "front" && not(is_2WD)
    [FD.m_diff, FD.C_diff, l_diff] = Differential_Calculation(FD); % Mass of differential gear wheels but without housing, because gear wheels are integrated in axle
    [shaft_weight, shaft_cost] = Shaft_Calculation(FD.T_input * FD.i_diff, l_diff);
    FD.m = FD.m_diff + 2* shaft_weight + 2* WH_weight;
    FD.C = FD.C_diff + 2* shaft_cost + 2* WH_cost;
elseif side == "front" && is_2WD  % 2WD front is similar for all topologies   
    FD.m = 0;  
    FD.C = 0;
end

end


    