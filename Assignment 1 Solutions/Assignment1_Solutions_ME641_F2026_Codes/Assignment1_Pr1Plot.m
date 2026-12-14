%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                 Assignment1_Pr1Plot.m                           %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ME 641 (Fall 2026)                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


t_final = 600;
dt = 0.05;
N_final = t_final/dt+1;
thetastar = [4 4 4 4]'*ones(1,N_final);
t_fix = [0:dt:t_final];

figure(1)

subplot(221)
plot(t_fix,thetastar(1,:),'b--',t,theta(:,1),'r')
grid
ylabel('b_1')
legend('actual','estimate')

subplot(222)
plot(t_fix,thetastar(2,:),'b--',t,theta(:,2),'r')
grid
ylabel('b_0')
legend('actual','estimate')

subplot(223)
plot(t_fix,thetastar(3,:),'b--',t,theta(:,3),'r')
grid
ylabel('a_2')
legend('actual','estimate')

subplot(224)
plot(t_fix,thetastar(4,:),'b--',t,theta(:,4),'r')
grid
ylabel('a_1')
xlabel('t (sec)')
legend('actual','estimate')

