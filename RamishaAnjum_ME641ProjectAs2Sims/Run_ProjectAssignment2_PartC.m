function results = Run_ProjectAssignment2_PartC()

folder = fileparts(mfilename('fullpath'));
mdl = 'ProjectAssignment2_partC';
modelFile = fullfile(folder, [mdl '.slx']);
if ~isfile(modelFile)
    error('Save %s.slx in the same folder as this run file.', mdl);
end
load_system(modelFile);

curvature = [0.4, 0, -0.4];
caseName = {'Positive circle', 'Straight line', 'Negative circle'};
for j = 1:numel(curvature)
    [cfg, pose0, id0, thetaTrue] = case_parameters(curvature(j));
    input = Simulink.SimulationInput(mdl);
    input = input.setBlockParameter([mdl '/Case data'], ...
        'Value', mat2str(cfg, 17));
    input = input.setBlockParameter([mdl '/Pose integrator'], ...
        'InitialCondition', mat2str(pose0, 17));
    input = input.setBlockParameter([mdl '/Identifier integrator'], ...
        'InitialCondition', mat2str(id0, 17));
    simResult = sim(input);

    log = simResult.get('id_log');
    if ~isa(log, 'timeseries')
        error('Set Identification log to variable id_log and format Timeseries.');
    end
    time = log.Time(:);
    values = log.Data;
    if numel(values) ~= 17*numel(time) || isempty(time)
        error('Connect the 17-element logData output to Identification log.');
    end
    if log.IsTimeFirst
        values = reshape(values, numel(time), 17);
    else
        values = reshape(values, 17, numel(time)).';
    end

    % Columns: thetaHat (3), z (1), filtered regressor (3), M(:) (9), xi (1).
    thetaHat = values(:, 1:3);
    residual = values(:, 4) - values(:, 5:7)*thetaTrue;
    minEig = zeros(numel(time), 1);
    for k = 1:numel(time)
        M = reshape(values(k, 8:16), 3, 3);
        minEig(k) = min(eig((M + M.')/2));
    end

    results(j).name = caseName{j}; %#ok<AGROW>
    results(j).time = time;
    results(j).thetaHat = thetaHat;
    results(j).thetaTrue = thetaTrue;
    results(j).signedDistance = values(:, 17);
    results(j).filteredResidual = residual;
    results(j).minEigM = minEig;

    fprintf('\n%s, t = %.2f s\n', caseName{j}, time(end));
    fprintf('  True  [kappa, nu_x, nu_y]: [% .6f % .6f % .6f]\n', thetaTrue);
    fprintf('  Final [kappa, nu_x, nu_y]: [% .6f % .6f % .6f]\n', thetaHat(end, :));
    fprintf('  Max filtered regression mismatch: %.3e\n', max(abs(residual)));
    fprintf('  Max and final minimum eigenvalue of M: %.3e, %.3e\n', ...
        max(minEig), minEig(end));
end

fig = figure('Color', 'w', 'Position', [100 100 1180 740]);
labels = {'\kappa [m^{-1}]', '\nu_x', '\nu_y'};
for j = 1:numel(results)
    for i = 1:3
        ax = subplot(3, 3, 3*(i-1)+j);
        t = results(j).time;
        plot(ax, t, results(j).thetaHat(:, i), 'b-', 'LineWidth', 1.3);
        hold(ax, 'on');
        plot(ax, [t(1) t(end)], results(j).thetaTrue(i)*[1 1], ...
            'k--', 'LineWidth', 1.1);
        grid(ax, 'on');
        if i == 1
            title(ax, results(j).name);
        end
        if i == 3
            xlabel(ax, 'Time [s]');
        end
        if j == 1
            ylabel(ax, labels{i});
        end
        if i == 1 && j == 1
            legend(ax, 'Estimate', 'True', 'Location', 'best');
        end
    end
end

figureFolder = fullfile(folder, 'figures');
if ~isfolder(figureFolder)
    mkdir(figureFolder);
end
plotFile = fullfile(figureFolder, 'part_c_parameter_estimates.png');
print(fig, plotFile, '-dpng', '-r200');
fprintf('\nSaved plot: %s\n', plotFile);
end

function [cfg, pose0, id0, thetaTrue] = case_parameters(kappa)
% [curvature; anchor x; anchor y; tangent angle; A; Omega; W; U]
A = 0.35;
Omega = 0.80;
W = 0.30;
U = 0.50;
if kappa == 0
    anchor = [-0.8; -0.5];
    beta = 25*pi/180;
    n = [-sin(beta); cos(beta)];
    p0 = anchor + A*n;
    psi0 = beta;
    xi0 = -n.'*(p0-anchor);
    thetaTrue = [0; n];
else
    anchor = [1.5; -0.8];
    beta = 0;
    radius = 1/abs(kappa);
    p0 = anchor + [radius+A; 0];
    psi0 = sign(kappa)*pi/2;
    xi0 = sign(kappa)*(norm(p0-anchor)-radius);
    thetaTrue = [kappa; kappa*anchor];
end

cfg = [kappa; anchor; beta; A; Omega; W; U];
pose0 = [p0; psi0];
phi0 = [0.5*(p0.'*p0-xi0^2); -p0];
id0 = [xi0; phi0; zeros(12,1); 0.10; 0.20; 0.10];
end
