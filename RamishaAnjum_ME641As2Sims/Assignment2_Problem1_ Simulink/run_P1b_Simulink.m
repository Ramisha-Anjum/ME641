% Run the completed Simulink model for both inputs and plot its logged data.
setup_P1b_Simulink
model = 'Assignment2_P1b';
inputCases = {uCase1, uCase2};
caseNames = {'Three sinusoids', 'Single sinusoid'};
parameterNames = {'b_2', 'b_1', 'a_2', 'a_1', 'a_0'};
outputFolder = fileparts(mfilename('fullpath'));
simResults = cell(1, 2);

for i = 1:2
    uInput = inputCases{i};
    out = sim(model);
    simResults{i} = out;
    t = out.x_log.Time(:);
    assert(numel(t) == numel(tP1) && all(abs(t - tP1) < 1e-9), ...
        'Expected all samples from 0 to 120 s at intervals of 0.01 s.');
    x = samplesByRow(out.x_log);
    xHat = samplesByRow(out.xhat_log);
    thetaHat = samplesByRow(out.theta_log);
    residual = samplesByRow(out.residual_log);
    u = samplesByRow(out.u_log);

    stateError = vecnorm(xHat - x, 2, 2);
    parameterError = vecnorm(thetaHat - thetaTrue.', 2, 2);
    tail = t >= 100;
    fprintf('\n%s\n', caseNames{i});
    fprintf('Final estimates [b2 b1 a2 a1 a0]:');
    fprintf(' %.6f', thetaHat(end, :));
    fprintf('\nFinal parameter error norm: %.6g\n', parameterError(end));
    fprintf('Final state error norm: %.6g\n', stateError(end));
    fprintf('RMS state error over 100-120 s: %.6g\n', ...
        sqrt(mean(stateError(tail).^2)));

    fig = figure('Name', [caseNames{i} ' - Input and states'], ...
        'Color', 'w', 'Position', [100 100 900 640]);
    subplot(2, 2, 1);
    plot(t, u, 'LineWidth', 1.1);
    xlabel('Time (s)'); ylabel('u'); title(caseNames{i}); grid on;
    for j = 1:3
        subplot(2, 2, j+1);
        plot(t, x(:, j), 'k-', t, xHat(:, j), 'b--', 'LineWidth', 1.1);
        xlabel('Time (s)'); ylabel(sprintf('State x_%d', j)); grid on;
        legend('True', 'Estimate', 'Location', 'best');
    end
    print(fig, fullfile(outputFolder, sprintf('P1b_case%d_states.png', i)), ...
        '-dpng', '-r180');

    fig = figure('Name', [caseNames{i} ' - Parameters and errors'], ...
        'Color', 'w', 'Position', [100 100 900 700]);
    for j = 1:5
        subplot(3, 2, j);
        plot(t, thetaTrue(j)*ones(size(t)), 'k:', ...
            t, thetaHat(:, j), 'b-', 'LineWidth', 1.1);
        xlabel('Time (s)'); ylabel(parameterNames{j}); grid on;
        if j == 1
            legend('True', 'Estimate', 'Location', 'best');
        end
    end
    subplot(3, 2, 6);
    semilogy(t, max(parameterError, eps), 'b-', ...
        t, max(stateError, eps), 'k--', ...
        t, max(abs(residual), eps), 'r:', 'LineWidth', 1.1);
    xlabel('Time (s)'); ylabel('Error magnitude'); grid on;
    legend('Parameter error norm', 'State error norm', ...
        'Absolute filtered residual', 'Location', 'best');
    print(fig, fullfile(outputFolder, sprintf('P1b_case%d_parameters.png', i)), ...
        '-dpng', '-r180');
end

function values = samplesByRow(loggedSignal)
% Both vector and column-matrix signals become samples-by-channels arrays.
n = numel(loggedSignal.Time);
if loggedSignal.IsTimeFirst
    values = reshape(loggedSignal.Data, n, []);
else
    values = reshape(loggedSignal.Data, [], n).';
end
end
