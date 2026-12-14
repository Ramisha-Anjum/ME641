% ME 641 Assignment 2, Problem 2(c), Simulink workspace settings.
% Run this script before opening or updating Assignment2_P2c.slx.

p2_Ts = 0.01;
p2_Tend = 60;
p2_thetaTrue = [1; 1; 2; -1; -2];     % [b2; b1; a2; a1; a0]
p2_x0 = [2; -2; 2];
p2_H = [1 0 0];
p2_J = [0 1 0; 0 0 1; 0 0 0];
p2_A = p2_J - p2_thetaTrue(3:5) * p2_H;
p2_B = [p2_thetaTrue(1:2); 1];

% Exact zero-order-hold plant matrices for the 0.01 s control interval.
p2_transition = expm(p2_Ts * [p2_A p2_B; zeros(1, 4)]);
p2_Ad = p2_transition(1:3, 1:3);
p2_Bd = p2_transition(1:3, 4);
