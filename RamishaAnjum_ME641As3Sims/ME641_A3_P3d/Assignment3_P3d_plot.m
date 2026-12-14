% ME 641 Assignment 3, Problem 3(d)

rP3 = [rConstant rSinusoidal rPiecewise];
yP3 = [yConstant ySinusoidal yPiecewise];
ymP3 = [ymConstant ymSinusoidal ymPiecewise];
eP3 = yP3 - ymP3;
commands = {'Constant','Sinusoidal','Piecewise linear'};

figure(3);
clf;

for k = 1:3
    subplot(3,2,k);
    plot(t,rP3(:,k),'k:',t,yP3(:,k),'b',t,ymP3(:,k),'r--');
    title(commands{k});
    xlabel('Time (s)');
    ylabel('Command and outputs');
    legend('r','y','y_m','Location','best');
    grid on;
end

subplot(3,2,4);
plot(t,eP3(:,1),'b',t,eP3(:,2),'r--',t,eP3(:,3),'k-.');
xlabel('Time (s)');
ylabel('Tracking error y - y_m');
legend(commands,'Location','best');
grid on;

subplot(3,2,5);
plot(t,uConstant,'b',t,uSinusoidal,'r--',t,uPiecewise,'k-.');
xlabel('Time (s)');
ylabel('Input u');
legend(commands,'Location','best');
grid on;

subplot(3,2,6);
plot(t,pHatConstant,'b',t,pHatSinusoidal,'r--',t,pHatPiecewise,'k-.', ...
    t,ones(size(t)),'k:');
xlabel('Time (s)');
ylabel('Estimate of p_1');
legend([commands {'True value'}],'Location','best');
ylim([-0.05 1.05]);
grid on;
