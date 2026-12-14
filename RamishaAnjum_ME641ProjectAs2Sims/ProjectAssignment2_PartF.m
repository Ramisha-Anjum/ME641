function results = ProjectAssignment2_PartF()
% Part (f): position-only EKF for the differential-drive robot.
% The plant heading is kept for scoring and is not passed to the EKF.

folder = fileparts(mfilename('fullpath'));
figureFolder = fullfile(folder, 'figures');
if ~isfolder(figureFolder)
    mkdir(figureFolder);
end

Ts = 0.10;
t = 0:Ts:25;
N = numel(t);
v = 0.55*ones(1, N-1);
omega = 0.12 + 0.24*sin(0.60*t(1:end-1));
H = [1 0 0; 0 1 0];
Q = diag([0.002, 0.002, 0.005].^2);
R = diag([0.05, 0.05].^2);

% Independent process and position measurement errors.
stream = RandStream('mt19937ar', 'Seed', 641);
w = chol(Q, 'lower')*randn(stream, 3, N-1);
noise = chol(R, 'lower')*randn(stream, 2, N);

X = zeros(3, N);
X(:, 1) = [0.70; -0.40; 0.60];
for k = 1:N-1
    X(:, k+1) = pose_step(X(:, k), v(k), omega(k), Ts) + w(:, k);
    X(3, k+1) = wrap_angle(X(3, k+1));
end
pMeasured = H*X + noise;

% Start from the first position measurement and a heading guess.
Xhat = zeros(3, N);
Xhat(:, 1) = [pMeasured(:, 1); 0];
P = diag([R(1, 1), R(2, 2), 0.60^2]);
I = eye(3);

for k = 1:N-1
    [Xminus, F] = pose_step(Xhat(:, k), v(k), omega(k), Ts);
    Pminus = F*P*F.' + Q;

    innovation = pMeasured(:, k+1) - H*Xminus;
    S = H*Pminus*H.' + R;
    K = (Pminus*H.')/S;

    Xhat(:, k+1) = Xminus + K*innovation;
    Xhat(3, k+1) = wrap_angle(Xhat(3, k+1));
    A = I - K*H;
    P = A*Pminus*A.' + K*R*K.';   % covariance update.
    P = (P + P.')/2;
end

errPosition = Xhat(1:2, :) - X(1:2, :);
errMeasured = pMeasured - X(1:2, :);
errHeading = wrap_angle(Xhat(3, :) - X(3, :));
posError = sqrt(sum(errPosition.^2, 1));
rawPosError = sqrt(sum(errMeasured.^2, 1));
rmsePosition = sqrt(mean(posError.^2));
rmseMeasured = sqrt(mean(rawPosError.^2));
rmseHeading = (180/pi)*sqrt(mean(errHeading.^2));

fprintf('Raw position RMSE: %.4f m\n', rmseMeasured);
fprintf('EKF position RMSE: %.4f m\n', rmsePosition);
fprintf('EKF heading RMSE:  %.3f deg\n', rmseHeading);
fprintf('Final heading error: %+.3f deg\n', (180/pi)*errHeading(end));

fig = figure('Color', 'w', 'Position', [100 100 1080 730]);
ax = subplot(2, 2, 1, 'Parent', fig);
plot(ax, pMeasured(1, :), pMeasured(2, :), '.', ...
    'Color', [0.65 0.65 0.65]);
hold(ax, 'on');
plot(ax, X(1, :), X(2, :), 'k-', 'LineWidth', 1.4);
plot(ax, Xhat(1, :), Xhat(2, :), 'b--', 'LineWidth', 1.4);
axis(ax, 'equal');
grid(ax, 'on');
xlabel(ax, 'x [m]'); ylabel(ax, 'y [m]');
title(ax, 'Robot trajectory');
legend(ax, 'Position samples', 'True', 'EKF', 'Location', 'best');

ax = subplot(2, 2, 2, 'Parent', fig);
plot(ax, t, (180/pi)*unwrap(X(3, :)), 'k-', 'LineWidth', 1.4);
hold(ax, 'on');
plot(ax, t, (180/pi)*unwrap(Xhat(3, :)), 'b--', 'LineWidth', 1.4);
grid(ax, 'on');
xlabel(ax, 'Time [s]'); ylabel(ax, 'Heading [deg]');
title(ax, 'Heading estimate');
legend(ax, 'True', 'EKF', 'Location', 'best');

ax = subplot(2, 2, 3, 'Parent', fig);
plot(ax, t, rawPosError, '-', 'Color', [0.65 0.65 0.65]);
hold(ax, 'on');
plot(ax, t, posError, 'b', 'LineWidth', 1.3);
grid(ax, 'on');
xlabel(ax, 'Time [s]'); ylabel(ax, 'Position error norm [m]');
legend(ax, 'Position samples', 'EKF', 'Location', 'best');

ax = subplot(2, 2, 4, 'Parent', fig);
plot(ax, t, (180/pi)*errHeading, 'b', 'LineWidth', 1.3);
grid(ax, 'on');
xlabel(ax, 'Time [s]'); ylabel(ax, 'Heading error [deg]');

print(fig, fullfile(figureFolder, 'part_f_pose_estimates.png'), ...
    '-dpng', '-r200');

results.time = t;
results.truePose = X;
results.measuredPosition = pMeasured;
results.estimatedPose = Xhat;
results.positionRMSE = rmsePosition;
results.measuredPositionRMSE = rmseMeasured;
results.headingRMSEDeg = rmseHeading;
results.finalCovariance = P;
end

function [Xnext, F] = pose_step(X, v, omega, Ts)
% Exact integration with constant v and omega over one sample.
z = 0.5*Ts*omega;
if abs(z) < 1e-6
    s0 = 1 - z^2/6;  % Limit of sin(z)/z near zero.
else
    s0 = sin(z)/z;
end
d = v*Ts*s0;
psiMid = X(3) + z;
Xnext = X + [d*cos(psiMid); d*sin(psiMid); Ts*omega];
Xnext(3) = wrap_angle(Xnext(3));
F = [1 0 -d*sin(psiMid); 0 1 d*cos(psiMid); 0 0 1];
end

function a = wrap_angle(a)
a = atan2(sin(a), cos(a));
end
