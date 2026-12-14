% ME 641 Assignment 3, Problem 1(c)

t = t(:);
if ndims(x) == 3
    x = reshape(x,3,[]).';
end
if ndims(xhat) == 3
    xhat = reshape(xhat,3,[]).';
end
if ndims(theta) == 3
    theta = reshape(theta,5,[]).';
end

thetaTrue = [2 2 -0.5 -1 0.5];
labels = {'b_2','b_1','a_2','a_1','a_0'};

figure(1);
clf;
for i = 1:3
    subplot(2,2,i);
    plot(t,x(:,i),'b',t,xhat(:,i),'r--');
    xlabel('Time (s)');
    ylabel(['x_' num2str(i)]);
    legend('Actual','Estimate');
    xlim([0 15]);
    grid on;
end
subplot(2,2,4);
stairs(t,u,'b');
xlabel('Time (s)');
ylabel('Input u');
xlim([0 15]);
grid on;

figure(2);
clf;
for i = 1:5
    subplot(3,2,i);
    plot(t,thetaTrue(i)*ones(size(t)),'r--',t,theta(:,i),'b');
    xlabel('Time (s)');
    ylabel(labels{i});
    legend('Actual','Estimate');
    xlim([0 15]);
    grid on;
end

stateNorm = sqrt(sum(x.^2,2));
observerError = sqrt(sum((x-xhat).^2,2));
parameterError = sqrt(sum((theta-thetaTrue).^2,2));
subplot(3,2,6);
semilogy(t,stateNorm,'b',t,observerError,'r--',t,parameterError,'k:');
xlabel('Time (s)');
ylabel('Euclidean norm');
legend('State','Observer error','Parameter error');
grid on;
