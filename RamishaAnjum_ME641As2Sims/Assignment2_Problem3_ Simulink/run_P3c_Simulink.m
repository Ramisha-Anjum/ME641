% Run the completed Simulink model for both P3(c) inputs.
setup_P3c_Simulink
model = 'Assignment2_P3c';
load_system(model);
simIn = Simulink.SimulationInput(model);
simIn = setModelParameter(simIn, 'StartTime', '0', 'StopTime', 'p3_Tend', ...
    'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', 'p3_h', 'SimulationMode', 'normal', ...
    'LoadInitialState', 'off', 'ReturnWorkspaceOutputs', 'on');

t = p3_t;
tail = t >= 10;
caseNames = {'Three sinusoids', 'Single sinusoid'};
outputFolder = fileparts(mfilename('fullpath'));
errorNorm = zeros(numel(t), 2);

for c = 1:2
    out = sim(setVariable(simIn, 'p3_u', p3_inputs{c}));
    x = readSamples(out.p3_x_log, t, 3, 'p3_x_log');
    xHat = readSamples(out.p3_xhat_log, t, 3, 'p3_xhat_log');
    y = readSamples(out.p3_y_log, t, 1, 'p3_y_log');
    u = p3_inputs{c}(:, 2);

    stateError = x - xHat;
    errorNorm(:, c) = sqrt(sum(stateError.^2, 2));
    stateRMSE = sqrt(mean(stateError(tail, :).^2, 1));
    rawRMSE = sqrt(mean((y(tail) - x(tail, 1)).^2));
    fprintf('\n%s, 10 to 60 s\n', caseNames{c});
    fprintf('State RMSE [x1 x2 x3]: %.4f %.4f %.4f\n', stateRMSE);
    fprintf('Raw measurement RMSE for x1: %.4f\n', rawRMSE);

    fig = figure('Name', caseNames{c}, 'Color', 'w', ...
        'Position', [100 100 1000 620]);
    subplot(2, 2, 1);
    plot(t, u, 'LineWidth', 1.1);
    xlabel('Time (s)');
    ylabel('Input u');
    title(caseNames{c});
    grid on;

    for j = 1:3
        subplot(2, 2, j+1);
        hold on;
        if j == 1
            plot(t, y, '.', 'Color', [0.65 0.65 0.65], ...
                'MarkerSize', 5, 'DisplayName', 'Measurement y');
        end
        plot(t, x(:, j), 'k-', 'LineWidth', 1.1, 'DisplayName', 'True');
        plot(t, xHat(:, j), 'b--', 'LineWidth', 1.1, 'DisplayName', 'Estimate');
        hold off;
        xlabel('Time (s)');
        ylabel(sprintf('State x_%d', j));
        legend('Location', 'best');
        grid on;
    end
    print(fig, fullfile(outputFolder, sprintf('P3c_case%d_states.png', c)), ...
        '-dpng', '-r180');
end

fig = figure('Name', 'State errors for both inputs', 'Color', 'w');
plot(t, errorNorm(:,1), 'k-', t, errorNorm(:,2), 'r--', 'LineWidth', 1.1);
xlabel('Time (s)');
ylabel('State error norm');
legend(caseNames, 'Location', 'best');
grid on;
print(fig, fullfile(outputFolder, 'P3c_error_norms.png'), '-dpng', '-r180');

function values = readSamples(signal, expectedTime, width, name)
loggedTime = signal.Time(:);
n = numel(loggedTime);
if n ~= numel(expectedTime) || any(abs(loggedTime - expectedTime) > 1e-9)
    error('%s logged %d samples. Expected %d at 0.1 s intervals from 0 to 60 s.', ...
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
