% ME 641 Assignment 3, Problem 2(c)

c = 5;
p1 = 1;

figure(1);
clf;

subplot(3,1,1);
plot(t,yPpc,'b',t,yAppc,'r--',t,c*ones(size(t)),'k:');
xlabel('Time (s)');
ylabel('Output y');
legend('PPC','APPC','Reference');
grid on;

subplot(3,1,2);
plot(t,uPpc,'b',t,uAppc,'r--');
xlabel('Time (s)');
ylabel('Input u');
legend('PPC','APPC');
grid on;

subplot(3,1,3);
plot(t,pHat,'b',t,p1*ones(size(t)),'k:');
xlabel('Time (s)');
ylabel('Parameter p_1');
legend('APPC estimate','True value');
ylim([-0.05 1.05]);
grid on;
