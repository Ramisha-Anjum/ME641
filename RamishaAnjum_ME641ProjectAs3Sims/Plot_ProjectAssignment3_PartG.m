% ME 641 Project Assignment3_Part(g)

t0 = partG_clean.Time(:);
t1 = partG_noisy.Time(:);
clean = samples(partG_clean);
noisy = samples(partG_noisy);
pRef = samples(partG_path);
% Logged columns: X(1:3), Xhat(4:6), pm(7:8), e(9), kappa(10),
%                 omega(11), kappa_c(12).

f = figure('Color','w','Position',[100,100,1000,650]);

subplot(2,2,1);
plot(pRef(:,1),pRef(:,2),'k--',clean(:,1),clean(:,2),'b-', ...
     noisy(:,1),noisy(:,2),'r-.','LineWidth',1.2);
axis equal;
grid on;
title('Robot trajectory');
xlabel('x (m)');
ylabel('y (m)');
legend('Path','No added noise','With noise','Location','southeast');

subplot(2,2,2);
plot(t0,clean(:,9),'b-',t1,noisy(:,9),'r-.','LineWidth',1.2);
yline(0,'k:');
grid on;
title('Lateral error');
xlabel('Time (s)');
ylabel('e (m)');

subplot(2,2,3);
stairs(t1,noisy(:,10),'k--','LineWidth',1.2);
hold on;
plot(t1,noisy(:,12),'r-.','LineWidth',1.2);
grid on;
title('Curvature with noise');
xlabel('Time (s)');
ylabel('Curvature (1/m)');
legend('True curvature','Estimate used for control','Location','best');

subplot(2,2,4);
plot(t0,clean(:,11),'b-',t1,noisy(:,11),'r-.','LineWidth',1.2);
yline(0.80,'k:');
yline(-0.80,'k:');
ylim([-0.9,0.9]);
grid on;
title('Applied yaw rate');
xlabel('Time (s)');
ylabel('\omega (rad/s)');

function x = samples(ts)
% Return one row per sample for either vector logging layout.
x = squeeze(ts.Data);
if size(x,1) ~= numel(ts.Time)
    x = x.';
end
end
