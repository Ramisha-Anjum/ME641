%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment2_Pr3Plot.m                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (Fall 2026)                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

figure(1)
subplot(221)
plot(t,y,'b');
grid;
ylabel('y')
xlabel('t(sec)')
subplot(222)
plot(t,x(:,1),'b',t,xhat(:,1),'r--');
grid;
ylabel('x_1')
xlabel('t(sec)')
legend('x','xhat')
subplot(223)
plot(t,x(:,1),'b',t,xhat(:,1),'r--');
grid;
ylabel('x_2')
xlabel('t(sec)')
subplot(224)
plot(t,x(:,1),'b',t,xhat(:,1),'r--');
grid;
ylabel('x_3')
xlabel('t(sec)')

figure(2)
theta1s=[2 2 -0.5 -1 0.5];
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