%% ME641 Assignment 1: Problem 2(d)
clear; clc; close all;

mdl = 'Assignment1_P2d';
load_system([mdl '.slx']);

Tf = 300;
thetaTrue = [2 10 0.5];

lowerBound = [0.2 5 0.3];
upperBound = [Inf Inf 1.2];

names = {'k','m','\beta'};
labels = {'k (N/m)','m (kg)','\beta (N s/m)'};

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

folderName = 'RamishaAnjum_ME780As1Sims';
outDir = fullfile(scriptDir,folderName);

if ~exist(outDir,'dir')
    mkdir(outDir);
end

fprintf('Saving results to:\n%s\n\n',outDir);

set_param(mdl, ...
    'ReturnWorkspaceOutputs','on', ...
    'StartTime','0', ...
    'SolverType','Variable-step', ...
    'Solver','ode45', ...
    'MaxStep','0.05', ...
    'RelTol','1e-9', ...
    'AbsTol','1e-11');

results = struct([]);

for k = 1:2

    set_param([mdl '/CaseID'],'Value',num2str(k));

    fprintf('Running P2, case %d...\n',k);
    out = sim(mdl,'StopTime',num2str(Tf));

    % Extract logs as samples-by-channels matrices
    [t,thetaG] = readLog(out.thetaG_log,3);
    [tp,thetaP] = readLog(out.thetaP_log,3);
    [teG,eG] = readLog(out.errorG_log,2);
    [teP,eP] = readLog(out.errorP_log,2);

    errorG = sqrt(sum((thetaG-thetaTrue).^2,2));
    errorP = sqrt(sum((thetaP-thetaTrue).^2,2));

    % Check projected parameter bounds
    assert(all(all(thetaP >= lowerBound-1e-12)) && ...
           all(all(thetaP <= upperBound+1e-12)), ...
           'Projected estimates left the admissible set.');

    fprintf('Final [k m beta], ordinary gradient:\n');
    disp(thetaG(end,:));

    fprintf('Final [k m beta], projected gradient:\n');
    disp(thetaP(end,:));

    fprintf('Final error norms: ordinary %.6g, projected %.6g\n', ...
            errorG(end),errorP(end));

    fprintf('Ordinary damping range:  [%.6f, %.6f]\n', ...
            min(thetaG(:,3)),max(thetaG(:,3)));

    fprintf('Projected damping range: [%.6f, %.6f]\n\n', ...
            min(thetaP(:,3)),max(thetaP(:,3)));

    results(k).caseID = k;
    results(k).gradientFinal = thetaG(end,:);
    results(k).projectedFinal = thetaP(end,:);
    results(k).gradientError = errorG(end);
    results(k).projectedError = errorP(end);

    % Save numerical data
    save(fullfile(outDir, ...
        sprintf('Assignment1_P2d_Case%d_Data.mat',k)), ...
        't','tp','thetaG','thetaP','teG','teP','eG','eP', ...
        'errorG','errorP','thetaTrue','lowerBound','upperBound');

    % Parameter plots
    f1 = figure('Color','w', ...
                'Name',sprintf('P2 case %d: parameters',k));

    for j = 1:3
        subplot(3,1,j);

        plot(t,thetaG(:,j),'b','LineWidth',1.2);
        hold on;
        plot(tp,thetaP(:,j),'r--','LineWidth',1.2);
        plot([0 Tf],thetaTrue(j)*[1 1],'k--');
        plot([0 Tf],lowerBound(j)*[1 1],'k:');

        if isfinite(upperBound(j))
            plot([0 Tf],upperBound(j)*[1 1],'k:');
            legend('Gradient','Projected gradient','True value', ...
                   'Lower bound','Upper bound','Location','best');
        else
            legend('Gradient','Projected gradient','True value', ...
                   'Lower bound','Location','best');
        end

        grid on;
        xlabel('Time (s)');
        ylabel(labels{j});
        title(sprintf('Case %d: %s',k,names{j}));
    end

    savefig(f1,fullfile(outDir, ...
        sprintf('Assignment1_P2d_Case%d_Parameters.fig',k)));

    % Error plots
    f2 = figure('Color','w', ...
                'Name',sprintf('P2 case %d: errors',k));

    subplot(3,1,1);
    semilogy(teG,max(abs(eG(:,1)),1e-14),'b', ...
             teP,max(abs(eP(:,1)),1e-14),'r--');
    grid on;
    xlabel('Time (s)');
    ylabel('|e_k|');
    title(sprintf('Case %d: spring regression error',k));
    legend('Gradient','Projected gradient','Location','best');

    subplot(3,1,2);
    semilogy(teG,max(abs(eG(:,2)),1e-14),'b', ...
             teP,max(abs(eP(:,2)),1e-14),'r--');
    grid on;
    xlabel('Time (s)');
    ylabel('|e_d|');
    title('Mass-damping regression error');
    legend('Gradient','Projected gradient','Location','best');

    subplot(3,1,3);
    semilogy(t,max(errorG,1e-14),'b', ...
             tp,max(errorP,1e-14),'r--');
    grid on;
    xlabel('Time (s)');
    ylabel('Parameter-error norm');
    legend('Gradient','Projected gradient','Location','best');

    savefig(f2,fullfile(outDir, ...
        sprintf('Assignment1_P2d_Case%d_Errors.fig',k)));

    drawnow;
end

save(fullfile(outDir,'Assignment1_P2d_Summary.mat'),'results');

% Save model and include source files
set_param([mdl '/CaseID'],'Value','1');
save_system(mdl);

modelFile = get_param(mdl,'FileName');
copyfile(modelFile,fullfile(outDir,[mdl '.slx']));

copyfile(fullfile(scriptDir,'Assignment1_P2d_Run.m'), ...
         fullfile(outDir,'Assignment1_P2d_Run.m'));

% Include existing P1 files if they are in the same results folder
zip(fullfile(scriptDir,[folderName '.zip']), ...
    folderName,scriptDir);

fprintf('Results saved to:\n%s\n',outDir);
dir(outDir);

function [t,data] = readLog(ts,nChannels)

    t = ts.Time(:);
    raw = ts.Data;

    if ts.IsTimeFirst
        data = reshape(raw,numel(t),[]);
    else
        data = reshape(raw,[],numel(t)).';
    end

    assert(size(data,1) == numel(t) && ...
           size(data,2) == nChannels, ...
           'Unexpected dimensions in a logged signal.');

end