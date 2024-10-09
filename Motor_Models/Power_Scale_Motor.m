function [motor_new] = Power_Scale_Motor(P_new, motor)
%POWER_SCALE_MOTOR scales the axis of the motor map to a required new motor
%power. This means, that nominal and maximum speed of the motor stay the
%same, while the torque is increased.

P_old = motor.settings.power;

scaleN = 1;
scaleT = P_new/P_old;

%150 kw - 540 Nm
motor_new = motor;
motor_new.eff_n_mot = motor.eff_n_mot*scaleN;
motor_new.eff_T_mot = motor.eff_T_mot*scaleT;

motor_new.T_max_n_mot = motor.T_max_n_mot*scaleN;
motor_new.T_max_mot = motor.T_max_mot * scaleT;

motor_new.settings.power = P_new;
end

