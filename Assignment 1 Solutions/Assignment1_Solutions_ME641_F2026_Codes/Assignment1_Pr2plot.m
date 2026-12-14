%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment1_Pr2Plot.m                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (October 2026)                                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

figure(1);
theta1s=[2 10 0.5];
subplot(311)
plot(t,theta1s(1)*ones(size(t)),'r--',t,kmB(:,1),'b');
xlabel('t (sec)');
ylabel('est(k)')
grid;
legend('actual','estimate');
subplot(312)
plot(t,theta1s(2)*ones(size(t)),'r--',t,kmB(:,2),'b');
xlabel('t (sec)');
ylabel('est(m)')
grid;
subplot(313)
plot(t,theta1s(3)*ones(size(t)),'r--',t,kmB(:,3),'b');
xlabel('t (sec)');
ylabel('est(\beta)')
grid;