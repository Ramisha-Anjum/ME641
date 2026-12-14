% Workspace variables for Assignment2_P1b_Simulink.slx.
Ts = 0.01;
Tstop = 120;
tP1 = (0:round(Tstop/Ts)).' * Ts;

A = [-2 1 0; -2 0 1; -2 0 0];
B = [5; 5; 1];
x0 = [3; -3; 2];
thetaTrue = [5; 5; 2; 2; 2];       % [b2; b1; a2; a1; a0]

% Exact plant update for an input held constant during each interval.
E = expm(Ts * [A B; zeros(1, 4)]);
Ad = E(1:3, 1:3);
Bd = E(1:3, 4);
Cx = eye(3);                     % Expose true states for comparison.
Dx = zeros(3, 1);

uCase1 = timeseries(2*sin(0.6*tP1) + 1.5*sin(1.3*tP1) + sin(2.1*tP1), tP1);
uCase2 = timeseries(2*sin(0.6*tP1), tP1);
uInput = uCase1;
