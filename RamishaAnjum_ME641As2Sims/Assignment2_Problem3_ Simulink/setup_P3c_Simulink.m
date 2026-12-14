% Workspace variables for Assignment2_P3c_Simulink.slx.
p3_h = 0.1;
p3_Tend = 60;
p3_t = (0:round(p3_Tend/p3_h)).'*p3_h;
p3_nSamples = numel(p3_t);

p3_A = [-2 1 0; -2 0 1; -2 0 0];
p3_B = [5; 5; 1];
p3_H = [1 0 0];
p3_x0 = [3; -3; 2];
p3_Q = diag([0.1 0.2 0.3]);
p3_R = 0.1;

p3_Ad = eye(3) + p3_h*p3_A;
p3_Bd = p3_h*p3_B;
p3_Qd = p3_h^2*p3_Q;
p3_Bplant = [p3_Bd eye(3)];

p3_inputs = {
    [p3_t, 2*sin(0.6*p3_t) + 1.5*sin(1.3*p3_t) + sin(2.1*p3_t)]
    [p3_t, 2*sin(0.6*p3_t)]
};
p3_u = p3_inputs{1};

% Match the noise sequence in Assignment2_P3c.m.
rng(1, 'twister');
p3_normal = sqrt(2)*erfinv(2*rand(4, p3_nSamples) - 1);
p3_w = chol(p3_Q, 'lower')*p3_normal(1:3, 1:end-1);
p3_eta = [p3_t, [p3_h*p3_w, zeros(3,1)].'];
p3_v = [p3_t, sqrt(p3_R)*p3_normal(4,:).'];
