%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment2_Pr4.m                               %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (Fall 2026)                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


clear all;
clc;

dt = 0.01;

% noise
w_mean = [0;0];
w_var = dt^2*[0.1, 0; 0, 0.3];
v_mean = 0;
v_var = 0.1;

% initial guess
x_hat_0 = [2;2];
P = eye(2);

% simulation
time = 0:dt:0.35;
x = zeros(2,length(time));
y = zeros(2, length(time));
x_0 = [5;10];
x_hat = zeros(2,length(time));
u = -5; % control input;

for k = 1:length(time)
    if k == 1 % deal with the first time step at k=0
        % system
        x(:,k) = [0.98*x_0(1)+dt*x_0(2)^2; x_0(2)+dt*x_0(1)*u]+(sqrt(w_var)*randn(2,1));
        
        % prediction
        A = [0.98, 0.02*x_hat_0(2); -0.01*u, 1];
        x_hat(:,k) = [0.98*x_hat_0(1)+dt*x_hat_0(2)^2; x_hat_0(2)+dt*x_hat_0(1)*u];
    else
        % system
        x(:,k) = [0.98*x(1, k-1)+dt*x(2, k-1)^2; x(2,k-1)+dt*x(1, k-1)*u]+(sqrt(w_var)*randn(2,1));
        % prediction
        A = [0.98, 0.02*x_hat(2, k-1); -0.01*u, 1];
        x_hat(:,k) = [0.98*x_hat(1, k-1)+dt*x_hat(2, k-1)^2; x_hat(2, k-1)+dt*x_hat(1, k-1)*u];        
    end
    u=-x(1,k);
    P = A*P*A' + w_var;
    
    % measurement 
    y(k) = x(1, k)^2+x(2,k)^2+sqrt(v_var)*randn(1);
    
    % correction
    C = [2*x_hat(1, k); 2*x_hat(2, k)];
    K = P*C*(C'*P*C+v_var)^(-1);
    x_hat(:,k) = x_hat(:,k)+K*(y(k)-(x_hat(1, k)^2+x_hat(2,k)^2));
    P = (eye(2)-K*C')*P;
end

figure(1)
subplot(2,1,1);
plot(time, x(1,:), '--');
hold on;
plot(time, x_hat(1,:));
xlabel('t (sec)'); 
ylabel('$x_1$ and $\hat{x}_1$', 'interpreter','latex');
legend('$x_1$', '$\hat{x}_1$', 'interpreter','latex');
title('EKF Simulation');
grid on

subplot(2,1,2);
plot(time, x(2,:), '--');
hold on;
plot(time, x_hat(2,:));
xlabel('t (sec)'); 
ylabel('$x_2$ and $\hat{x}_2$', 'interpreter','latex');
legend('$x_2$', '$\hat{x}_2$', 'interpreter','latex');
grid on
