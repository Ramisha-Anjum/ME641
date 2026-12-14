out = sim('ME641_ProjectAs1_PartF');

t = out.state_log.Time;
states = out.state_log.Data;

ti = out.input_log.Time;
inputs = out.input_log.Data;

ts = out.sensor_log.Time;
sensor = out.sensor_log.Data;

folder = fullfile(pwd,'part_f_results');
if ~exist(folder,'dir')
    mkdir(folder);
end

% Figure 1: robot trajectory and test path
lambda = linspace(-0.5,20.5,1500);

figure('Color','w');
plot(lambda,0.6*sin(0.7*lambda),'k--','LineWidth',1.5);
hold on;
plot(states(:,1),states(:,2),'b','LineWidth',1.5);
grid on; axis equal;
xlabel('x [m]'); ylabel('y [m]');
legend('Test path','Robot trajectory','Location','best');
title('Open-loop robot motion');

print(gcf,fullfile(folder,'part_f_trajectory.png'), ...
      '-dpng','-r200');

% Figure 2: states and inputs
figure('Color','w');

labels = {'x [m]','y [m]','theta [rad]','v [m/s]'};

for k = 1:4
    subplot(3,2,k);
    plot(t,states(:,k),'LineWidth',1.3);
    grid on;
    xlabel('Time [s]');
    ylabel(labels{k});
end

subplot(3,2,5);
plot(ti,inputs(:,1),'LineWidth',1.3);
grid on;
xlabel('Time [s]'); ylabel('a [m/s^2]');

subplot(3,2,6);
plot(ti,inputs(:,2),'LineWidth',1.3);
grid on;
xlabel('Time [s]'); ylabel('omega [rad/s]');

print(gcf,fullfile(folder,'part_f_states_inputs.png'), ...
      '-dpng','-r200');

% Figure 3: signed distance and true local curvature
figure('Color','w');

subplot(2,1,1);
plot(ts,sensor(:,1),'b','LineWidth',1.4);
grid on;
xlabel('Time [s]'); ylabel('xi [m]');
title('Signed distance');

subplot(2,1,2);
plot(ts,sensor(:,2),'r','LineWidth',1.4);
hold on;
plot([0 40],[0 0],'k:');
grid on;
xlabel('Time [s]'); ylabel('kappa [1/m]');
title('True local curvature');

print(gcf,fullfile(folder,'part_f_sensor.png'), ...
      '-dpng','-r200');

save(fullfile(folder,'part_f_simulink_data.mat'),'out');