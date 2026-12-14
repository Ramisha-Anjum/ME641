%% ME641 Assignment 1: Problem 1(d)
clear; clc; close all;

mdl = 'Assignment1_P1d';
load_system(mdl);

Tf = 40000;
thetaTrue = [4 4 4 4];
names = {'b_1','b_0','a_2','a_1'};

% Save results beside this script
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

folderName = 'RamishaAnjum_ME780As1Sims';
outDir = fullfile(scriptDir,folderName);

if ~exist(outDir,'dir')
    mkdir(outDir);
end

fprintf('Results will be saved to:\n%s\n\n',outDir);

% Return logged data in one SimulationOutput object
set_param(mdl,'ReturnWorkspaceOutputs','on');

% Solver settings
set_param(mdl, ...
    'StartTime','0', ...
    'SolverType','Variable-step', ...
    'Solver','ode15s', ...
    'MaxStep','0.1', ...
    'RelTol','1e-8', ...
    'AbsTol','1e-10');

results = struct([]);

for k = 1:2

    %% Select input and run simulation
    set_param([mdl '/CaseID'],'Value',num2str(k));

    fprintf('Running case %d...\n',k);
    out = sim(mdl,'StopTime',num2str(Tf));

    %% Extract parameter estimates
    t = out.theta_log.Time(:);
    theta = squeeze(out.theta_log.Data);

    % Rows: time samples. Columns: [b1 b0 a2 a1].
    if size(theta,1) ~= numel(t)
        theta = theta.';
    end

    %% Extract errors
    te = out.error_log.Time(:);
    errors = squeeze(out.error_log.Data);

    if size(errors,1) ~= numel(te)
        errors = errors.';
    end

    e = errors(:,1);
    epsilon = errors(:,2);

    %% Extract input and output
    tu = out.u_log.Time(:);
    u = out.u_log.Data(:);

    ty = out.y_log.Time(:);
    y = out.y_log.Data(:);

    %% Check dimensions
    assert(size(theta,1) == numel(t) && ...
           size(theta,2) == 4, ...
           'theta must have one row per time sample and four columns.');

    assert(size(errors,1) == numel(te) && ...
           size(errors,2) == 2, ...
           'errors must have one row per time sample and two columns.');

    assert(numel(u) == numel(tu), ...
           'Input data and time have different lengths.');

    assert(numel(y) == numel(ty), ...
           'Output data and time have different lengths.');

    %% Parameter-error norm
    parameterError = sqrt(sum((theta-thetaTrue).^2,2));

    fprintf('Final [b1 b0 a2 a1]:\n');
    disp(theta(end,:));

    fprintf('Final parameter-error norm: %.6g\n\n', ...
            parameterError(end));

    results(k).caseID = k;
    results(k).thetaFinal = theta(end,:);
    results(k).parameterErrorFinal = parameterError(end);

    %% Save data for this case
    dataFile = fullfile(outDir, ...
        sprintf('Assignment1_P1d_Case%d_Data.mat',k));

    save(dataFile, ...
         'k','Tf','thetaTrue', ...
         't','theta','te','e','epsilon', ...
         'tu','u','ty','y','parameterError');

    %% Plot parameter estimates
    f1 = figure('Color','w', ...
                'Name',sprintf('Case %d: Parameters',k));

    for j = 1:4
        subplot(2,2,j);

        plot(t,theta(:,j),'b','LineWidth',1.2);
        hold on;
        plot([0 Tf],[4 4],'k--','LineWidth',1);

        grid on;
        xlabel('Time (s)');
        ylabel(['Estimate of ',names{j}]);
        title(sprintf('Case %d: %s',k,names{j}));
        legend('Estimate','True value','Location','best');
    end

    parameterFigure = fullfile(outDir, ...
        sprintf('Assignment1_P1d_Case%d_Parameters.fig',k));

    savefig(f1,parameterFigure);

    %% Plot input/output and errors
    f2 = figure('Color','w', ...
                'Name',sprintf('Case %d: Errors',k));

    % Input and output during the first 40 seconds
    subplot(3,1,1);

    iu = tu <= 40;
    iy = ty <= 40;

    plot(tu(iu),u(iu),'b', ...
         ty(iy),y(iy),'r','LineWidth',1);

    grid on;
    xlabel('Time (s)');
    ylabel('Signal value');
    title(sprintf('Case %d: first 40 s',k));
    legend('Input u','Output y','Location','best');

    % Prediction and normalized errors
    subplot(3,1,2);

    % A small positive floor allows logarithmic plotting
    semilogy(te,max(abs(e),1e-14),'b', ...
             te,max(abs(epsilon),1e-14),'r--');

    grid on;
    xlabel('Time (s)');
    ylabel('Absolute error');
    legend('Prediction error','Normalized error', ...
           'Location','best');

    % Parameter-error norm
    subplot(3,1,3);

    semilogy(t,max(parameterError,1e-14), ...
             'b','LineWidth',1.2);

    grid on;
    xlabel('Time (s)');
    ylabel('Parameter-error norm');

    errorFigure = fullfile(outDir, ...
        sprintf('Assignment1_P1d_Case%d_Errors.fig',k));

    savefig(f2,errorFigure);

    drawnow;

    fprintf('Saved data and plots for case %d.\n\n',k);
end

%% Save summary
save(fullfile(outDir,'Assignment1_P1d_Summary.mat'), ...
     'results','Tf','thetaTrue');

%% Save and collect the model
set_param([mdl '/CaseID'],'Value','1');
save_system(mdl);

modelFile = get_param(mdl,'FileName');
copyfile(modelFile,fullfile(outDir,[mdl '.slx']));

%% Collect this run script
scriptFile = fullfile(scriptDir,'Assignment1_P1d_Run.m');

if isfile(scriptFile)
    copyfile(scriptFile, ...
             fullfile(outDir,'Assignment1_P1d_Run.m'));
else
    warning('Save this script as Assignment1_P1d_Run.m to include it.');
end

%% Create the submission ZIP
zipFile = fullfile(scriptDir,[folderName '.zip']);
zip(zipFile,folderName,scriptDir);

fprintf('\nCompleted both cases.\n');
fprintf('Results folder:\n%s\n\n',outDir);
fprintf('ZIP file:\n%s\n\n',zipFile);

dir(outDir)