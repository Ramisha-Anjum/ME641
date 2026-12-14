function [u, xhat, theta, Khat, stats] = P2c_ControllerStep(y, uPrevious, t)
% One sampled ALQC update for the Simulink MATLAB Function block.
% The Digital Clock and the plant use a sample time of 0.01 s.

persistent observer lastTime

if isempty(observer) || t == 0
    observer = Assignment2_Observer([], y, 0);
    lastTime = t;
elseif t > lastTime
    if abs((t - lastTime) - observer.h) > 1e-8
        error(['The controller requires samples spaced by 0.01 s. ', ...
            'Check the Digital Clock, plant, Unit Delay, and solver settings.']);
    end
    observer = Assignment2_Observer(observer, y, uPrevious);
    lastTime = t;
end

% A repeated output evaluation at the same time leaves the estimator state alone.
H = [1 0 0];
J = [0 1 0; 0 0 1; 0 0 0];
Ahat = J - observer.theta(3:5) * H;
Bhat = [observer.theta(1:2); 1];
gainRow = lqr(Ahat, Bhat, H.' * H, 0.5);

xhat = observer.xhat;
theta = observer.theta;
Khat = gainRow.';
u = -gainRow * xhat;
stats = [observer.projectionCount; observer.covarianceHoldCount];
end

function obs = Assignment2_Observer(obs, y, uPrevious)
% Advance the P1 observer using the latest y and the preceding held input.
if isempty(obs)
    obs = struct();
    obs.h = 0.01;
    obs.nu = 2;
    obs.lambda = exp(-0.10 * obs.h);
    obs.alpha = 0.05;
    obs.bMin = 0.5;
    obs.pMax = 1e4;
    obs.theta = [1; 1; 3; 3; 1];
    obs.P = 50 * eye(5);             % RLS covariance S in the derivation
    obs.xhat = zeros(3, 1);
    obs.wu = zeros(3, 1);
    obs.wy = zeros(3, 1);
    obs.yPrevious = y;
    obs.residual = y;
    obs.projectionCount = 0;
    obs.covarianceHoldCount = 0;

    J = [0 1 0; 0 0 1; 0 0 0];
    obs.aStar = [15; 75; 125];
    Astar = J - obs.aStar * [1 0 0];
    F = -obs.nu * eye(3) + [0 0 0; 1 0 0; 0 1 0];
    [obs.Ad, obs.A0, obs.A1] = holdMatrices(Astar, obs.h);
    [obs.Fd, F0, F1] = holdMatrices(F, obs.h);
    obs.F0 = F0(:, 1);
    obs.F1 = F1(:, 1);
    return
end

ySlope = (y - obs.yPrevious) / obs.h;
obs.wu = obs.Fd * obs.wu + obs.F0 * uPrevious;
obs.wy = obs.Fd * obs.wy + obs.F0 * obs.yPrevious + obs.F1 * ySlope;

% Use the preceding estimates to propagate the observer over that interval.
aHat = obs.theta(3:5);
bHat = [obs.theta(1:2); 1];
Lobs = obs.aStar - aHat;
obs.xhat = obs.Ad * obs.xhat ...
    + obs.A0 * (Lobs * obs.yPrevious + bHat * uPrevious) ...
    + obs.A1 * (Lobs * ySlope);

nu = obs.nu;
wu = obs.wu;
wy = obs.wy;
f1u = wu(2) - nu * wu(3);
f2u = wu(1) - 2 * nu * wu(2) + nu^2 * wu(3);
f1y = wy(2) - nu * wy(3);
f2y = wy(1) - 2 * nu * wy(2) + nu^2 * wy(3);
f3y = y - 3 * nu * wy(1) + 3 * nu^2 * wy(2) - nu^3 * wy(3);
phi = [f2u; f1u; -f2y; -f1y; -wy(3)];
z = f3y - wu(3);

% Normalized least squares with forgetting and parameter projection.
m2 = 1 + obs.alpha * (phi.' * phi);
p = obs.P * phi;
gain = p / (obs.lambda * m2 / obs.h + phi.' * p);
trial = obs.theta + gain * (z - phi.' * obs.theta);
PTrial = (obs.P - gain * p.') / obs.lambda;
PTrial = (PTrial + PTrial.') / 2;

[obs.theta, projected] = projectNumerator(trial, obs.P, obs.bMin);
if projected
    obs.projectionCount = obs.projectionCount + 1;
elseif norm(PTrial, 2) > obs.pMax
    obs.covarianceHoldCount = obs.covarianceHoldCount + 1;
else
    obs.P = PTrial;
end
obs.residual = z - phi.' * obs.theta;
obs.yPrevious = y;
end

function [theta, projected] = projectNumerator(trial, P, lowerBound)
% Metric projection onto b2 >= lowerBound and b1 >= lowerBound.
theta = trial;
projected = any(trial(1:2) < lowerBound);
if ~projected
    return
end

activeSets = {1, 2, [1 2]};
tolerance = 1e-12;
for k = 1:numel(activeSets)
    active = activeSets{k};
    multiplier = P(active, active) \ (lowerBound - trial(active));
    candidate = trial + P(:, active) * multiplier;
    candidate(active) = lowerBound;
    if all(multiplier >= -tolerance) && ...
            all(candidate(1:2) >= lowerBound - tolerance)
        candidate(1:2) = max(candidate(1:2), lowerBound);
        theta = candidate;
        return
    end
end
error('The numerator projection did not find a feasible active set.');
end

function [Ad, D0, D1] = holdMatrices(A, h)
% Exact update for qdot = A*q + v0 + tau*vSlope, 0 <= tau <= h.
Z = zeros(3);
I = eye(3);
E = expm(h * [A I Z; Z Z I; Z Z Z]);
Ad = E(1:3, 1:3);
D0 = E(1:3, 4:6);
D1 = E(1:3, 7:9);
end

