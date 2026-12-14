% Workspace data for Assignment2_P4c_Simulink.slx.
p4_h = 0.01;
p4_Tend = 0.35;
p4_t = (0:round(p4_Tend/p4_h)).'*p4_h;
p4_nSamples = numel(p4_t);

p4_x0 = [5; 10];
p4_Q = diag([0.1 0.3]);
p4_Qd = p4_h^2*p4_Q;
p4_R = 0.1;

% Use the same process and measurement noise as Assignment2_P4c.m.
rng(1, 'twister');
p4_normal = sqrt(2)*erfinv(2*rand(3, p4_nSamples) - 1);
p4_w = chol(p4_Q, 'lower')*p4_normal(1:2, 1:end-1);

% The final row's process increment is for the step beyond the stop time.
p4_eta = [p4_t, [p4_h*p4_w, zeros(2,1)].'];
p4_v = [p4_t, sqrt(p4_R)*p4_normal(3,:).'];
