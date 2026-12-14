function out = run_P2c_Simulink
% Simulate Assignment2_P2c.slx

folder = fileparts(mfilename('fullpath'));
addpath(folder);
run(fullfile(folder, 'setup_P2c_Simulink.m'));
model = 'Assignment2_P2c';
modelFile = fullfile(folder, [model '.slx']);
if ~isfile(modelFile)
    error('Save your Simulink model as %s in the same folder as this file.', ...
        modelFile);
end
load_system(modelFile);

simIn = Simulink.SimulationInput(model);
simIn = simIn.setVariable('p2_Ad', p2_Ad);
simIn = simIn.setVariable('p2_Bd', p2_Bd);
simIn = simIn.setVariable('p2_H', p2_H);
simIn = simIn.setVariable('p2_x0', p2_x0);
simIn = simIn.setVariable('p2_Ts', p2_Ts);
simIn = simIn.setVariable('p2_Tend', p2_Tend);
simIn = simIn.setModelParameter('SimulationMode', 'normal', ...
    'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', num2str(p2_Ts), 'StartTime', '0', ...
    'StopTime', num2str(p2_Tend));
out = sim(simIn);

[t, x] = readLog(out, 'p2_x_log', 3);
[tHat, xhat] = readLog(out, 'p2_xhat_log', 3);
[tTheta, theta] = readLog(out, 'p2_theta_log', 5);
[tU, u] = readLog(out, 'p2_u_log', 1);
[tGain, gains] = readLog(out, 'p2_K_log', 3);
[tStats, stats] = readLog(out, 'p2_stats_log', 2);
otherTimes = {tHat, tTheta, tU, tGain, tStats};
for k = 1:numel(otherTimes)
    if numel(otherTimes{k}) ~= numel(t) || ...
            any(abs(otherTimes{k} - t) > 1e-9)
        error(['The logged signals have different sample times. ', ...
            'Set every To Workspace block to Decimation 1 and Sample time -1.']);
    end
end
if abs(t(1)) > 1e-9 || abs(t(end) - p2_Tend) > 1e-9
    error(['The logs must include the full simulation. ', ...
        'Set Limit data points to last to inf in each To Workspace block.']);
end

stateNorm = sqrt(sum(x.^2, 2));
observerError = sqrt(sum((xhat - x).^2, 2));
parameterError = sqrt(sum((theta - p2_thetaTrue.').^2, 2));
cost = trapz(t, x(:, 1).^2 + 0.5 * u.^2);
[Ktrue, Ptrue, polesTrue] = lqr(p2_A, p2_B, p2_H.' * p2_H, 0.5);

fprintf('\nProblem 2(c), Simulink adaptive output feedback\n');
fprintf('Open-loop plant poles:');
fprintf(' %.6f', sort(eig(p2_A)));
fprintf('\nKnown-parameter full-state gain:');
fprintf(' %.6f', Ktrue);
fprintf('\nKnown-parameter full-state poles:\n');
disp(polesTrue);
fprintf('Final parameter estimates [b2 b1 a2 a1 a0]:');
fprintf(' %.6f', theta(end, :));
fprintf('\nFinal adaptive gain:');
fprintf(' %.6f', gains(end, :));
fprintf('\nFinal state norm: %.6g\n', stateNorm(end));
fprintf('Final observer error norm: %.6g\n', observerError(end));
fprintf('Final parameter error norm: %.6g\n', parameterError(end));
fprintf('Maximum state norm: %.6g\n', max(stateNorm));
fprintf('Maximum absolute input: %.6g\n', max(abs(u)));
fprintf('Adaptive cost over 0-60 s: %.6g\n', cost);
fprintf('Known-parameter full-state optimal cost: %.6g\n', p2_x0.' * Ptrue * p2_x0);
fprintf('Projection steps: %d\n', round(stats(end, 1)));
fprintf('Covariance cap holds: %d\n', round(stats(end, 2)));

fig = figure('Name', 'P2(c) Simulink - States and input', ...
    'Color', 'w', 'Position', [100 100 1000 700]);
for j = 1:3
    subplot(2, 2, j);
    plot(t, x(:, j), 'k-', t, xhat(:, j), 'b--', 'LineWidth', 1.1);
    xlabel('Time (s)');
    ylabel(sprintf('State x_%d', j));
    legend('True', 'Estimate', 'Location', 'best');
    grid on;
end
subplot(2, 2, 4);
plot(t, u, 'LineWidth', 1.1);
xlabel('Time (s)');
ylabel('Input u');
grid on;
print(fig, fullfile(folder, 'P2c_states.png'), '-dpng', '-r180');

fig = figure('Name', 'P2(c) Simulink - Parameters and errors', ...
    'Color', 'w', 'Position', [100 100 1000 850]);
parameterNames = {'b_2', 'b_1', 'a_2', 'a_1', 'a_0'};
for j = 1:5
    subplot(3, 2, j);
    plot(t, p2_thetaTrue(j) * ones(size(t)), 'k:', ...
        t, theta(:, j), 'b-', 'LineWidth', 1.1);
    xlabel('Time (s)');
    ylabel(parameterNames{j});
    grid on;
    if j == 1
        legend('True', 'Estimate', 'Location', 'best');
    end
end
subplot(3, 2, 6);
semilogy(t, max(stateNorm, eps), 'b-', ...
    t, max(observerError, eps), 'k--', ...
    t, max(parameterError, eps), 'r:', 'LineWidth', 1.1);
xlabel('Time (s)');
ylabel('Norm');
legend('State norm', 'Observer error norm', ...
    'Parameter error norm', 'Location', 'best');
grid on;
print(fig, fullfile(folder, 'P2c_parameters.png'), '-dpng', '-r180');
end

function [t, values] = readLog(out, name, width)
signal = out.get(name);
if ~isa(signal, 'timeseries')
    error('For log %s, set its To Workspace block to Save format Timeseries.', name);
end
t = signal.Time(:);
if signal.IsTimeFirst
    values = reshape(double(signal.Data), numel(t), []);
else
    values = reshape(double(signal.Data), [], numel(t)).';
end
if size(values, 2) ~= width
    error('Signal %s must have %d components.', name, width);
end
end
