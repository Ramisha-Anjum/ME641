%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment2_Pr1Plot.m                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (Fall 2026)                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

theta1s=[5 5 2 2 2];
figure(1);
subplot(321)
plot(t,theta1s(1)*ones(size(t)),'r--',t,theta(:,1),'b');
xlabel('t (sec)');
ylabel('\theta_1')
grid;
subplot(322)
plot(t,theta1s(2)*ones(size(t)),'r--',t,theta(:,2),'b');
xlabel('t (sec)');
ylabel('\theta_2')
grid;
subplot(323)
plot(t,theta1s(3)*ones(size(t)),'r--',t,theta(:,3),'b');
xlabel('t (sec)');
ylabel('\theta_3')
grid;
figure(1);
subplot(324)
plot(t,theta1s(4)*ones(size(t)),'r--',t,theta(:,4),'b');
xlabel('t (sec)');
ylabel('\theta_4')
grid;
subplot(325)
plot(t,theta1s(5)*ones(size(t)),'r--',t,theta(:,5),'b');
xlabel('t (sec)');
ylabel('\theta_5')
grid;

figure(2);
subplot(311)
plot(t,x(:,1),'r--',t,xhat(:,1),'b');
xlabel('t (sec)');
ylabel('x_1')
legend('actual','estimate')
grid;
subplot(312)
plot(t,x(:,2),'r--',t,xhat(:,2),'b');
xlabel('t (sec)');
ylabel('x_2')
grid;
subplot(313)
plot(t,x(:,3),'r--',t,xhat(:,3),'b');
xlabel('t (sec)');
ylabel('x_3')
grid;