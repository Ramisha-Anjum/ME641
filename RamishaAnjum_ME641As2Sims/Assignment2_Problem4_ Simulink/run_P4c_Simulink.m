% Run the completed P4(c) model and plot its logged signals.
setup_P4c_Simulink
model = 'Assignment2_P4c';
load_system(model);
simIn = Simulink.SimulationInput(model);
simIn = setModelParameter(simIn, 'StartTime', '0', 'StopTime', 'p4_Tend', ...
    'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', 'p4_h', 'SimulationMode', 'normal', ...
    'LoadInitialState', 'off', 'ReturnWorkspaceOutputs', 'on');
out = sim(simIn);

t = p4_t;
x = readSamples(out.p4_x_log, t, 2, 'p4_x_log');
xHat = readSamples(out.p4_xhat_log, t, 2, 'p4_xhat_log');
u = readSamples(out.p4_u_log, t, 1, 'p4_u_log');
if norm(x(1,:).' - p4_x0, inf) > 1e-10
    error('Check the Unit Delay initial condition and log its output as p4_x_log.');
end
if any(abs(u + x(:,1)) > 1e-10)
    error('Check that p4_u_log is connected to the applied input u = -x_1.');
end

stateError = x - xHat;
stateRMSE = sqrt(mean(stateError.^2, 1));
errorNorm = sqrt(sum(stateError.^2, 2));
fprintf('State RMSE [x1 x2]: %.4f %.4f\n', stateRMSE);
fprintf('Initial corrected error norm: %.4f\n', errorNorm(1));
fprintf('Final error norm: %.4f\n', errorNorm(end));

fig = figure('Name', 'P4(c) Extended Kalman Filter', 'Color', 'w', ...
    'Position', [100 100 1000 620]);
for j = 1:2
    subplot(2, 2, j);
    plot(t, x(:,j), 'k-', t, xHat(:,j), 'b--', 'LineWidth', 1.2);
    xlabel('Time (s)');
    ylabel(sprintf('State x_%d', j));
    legend('True', 'EKF estimate', 'Location', 'best');
    grid on;
end

subplot(2, 2, 3);
stairs(t, u, 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Input u');
grid on;

subplot(2, 2, 4);
plot(t, errorNorm, 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('State error norm');
grid on;

outputFolder = fileparts(mfilename('fullpath'));
print(fig, fullfile(outputFolder, 'P4c_results.png'), '-dpng', '-r180');

function values = readSamples(signal, expectedTime, width, name)
if ~isa(signal, 'timeseries')
    error('Set the Save format of %s to Timeseries.', name);
end
loggedTime = signal.Time(:);
n = numel(loggedTime);
if n ~= numel(expectedTime) || any(abs(loggedTime - expectedTime) > 1e-9)
    error('%s logged %d samples. Expected %d samples from 0 to 0.35 s at 0.01 s intervals.', ...
        name, n, numel(expectedTime));
end
if signal.IsTimeFirst
    values = reshape(signal.Data, n, []);
else
    values = reshape(signal.Data, [], n).';
end
if size(values, 2) ~= width
    error('%s has %d channels. Expected %d. Check its input connection.', ...
        name, size(values, 2), width);
end
end
