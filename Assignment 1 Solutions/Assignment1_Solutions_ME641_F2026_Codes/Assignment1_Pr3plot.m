%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment1_Pr3Plot.m                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (October 2026)                                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

figure(1);
theta1s=[-0.5 2 2];
theta2s=[-3 1.5];
subplot(311)
plot(t,theta1s(1)*ones(size(t)),'r--',t,theta1(:,1),'b');
xlabel('t (sec)');
ylabel('\theta_1_1')
grid;
subplot(312)
plot(t,theta1s(2)*ones(size(t)),'r--',t,theta1(:,2),'b');
xlabel('t (sec)');
ylabel('\theta_1_2')
grid;
subplot(313)
plot(t,theta1s(3)*ones(size(t)),'r--',t,theta1(:,3),'b');
xlabel('t (sec)');
ylabel('\theta_1_3')
grid;

figure(2);
subplot(211)
plot(t,theta2s(1)*ones(size(t)),'r--',t,theta2(:,1),'b');
xlabel('t (sec)');
ylabel('\theta_2_1')
grid;
subplot(212)
plot(t,theta2s(2)*ones(size(t)),'r--',t,theta2(:,2),'b');
xlabel('t (sec)');
ylabel('\theta_2_2')
grid;