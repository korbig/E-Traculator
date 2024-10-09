clc,
clear all;

vzks;

v_max = 40;  % in km/h
tire_diam_r = 1.5;  % in m.   
n_r_max = v_max * 60 /(3.6 * 2 * pi * tire_diam_r/2);

[motor_r] = load_motor(mot_pwr_r, mot_type);

% Design Inverter rear
[inverter_r] = load_inverter(mot_pwr_r, mot_type);

%Call Drivetrain Design function rear
[FD_r, TM_r, shift_map_r] = Drivetrain_Design(motor_r, inverter_r, n_r_max, n_i, topo, phi, 'rear', shift_mode);