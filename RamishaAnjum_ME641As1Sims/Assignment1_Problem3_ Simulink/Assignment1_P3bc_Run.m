%% ME641 Assignment 1: Problem 3(b,c)
clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end

mdl = 'Assignment1_P3bc';
load_system(fullfile(scriptDir,[mdl '.slx']));

Tf = 1500;

% Reporting order: [a11 a12 a21 b1 b2]
thetaTrue = [-0.5 2 -3 2 1.5];
names = {'a_{11}','a_{12}','a_{21}','b_1','b_2'};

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
    'MaxStep','0.02', ...
    'RelTol','1e-9', ...
    'AbsTol','1e-11');

results = struct([]);

for k = 1:2

    set_param([mdl '/CaseID'],'Value',num2str(k));

    fprintf('Running P3, case %d...\n',k);
    out = sim(mdl,'StopTime',num2str(Tf));

    % Extract logs
    [t,theta1] = readLog(out.theta1_log,3);
    [t2,theta2] = readLog(out.theta2_log,2);
    [te,e] = readLog(out.error_log,2);
    [tx,x] = readLog(out.x_log,2);
    [tu,u] = readLog(out.u_log,1);

    assert(isequal(t,t2), ...
           'The two parameter logs must use the same time samples.');

    % Convert row-wise estimates to the reporting order
    estimates = [theta1(:,1:2), theta2(:,1), ...
                 theta1(:,3), theta2(:,2)];

    error1 = sqrt(sum((theta1-[-0.5 2 2]).^2,2));
    error2 = sqrt(sum((theta2-[-3 1.5]).^2,2));
    totalError = sqrt(sum((estimates-thetaTrue).^2,2));

    fprintf('Final [a11 a12 a21 b1 b2]:\n');
    disp(estimates(end,:));

    fprintf('Row 1 parameter-error norm: %.6g\n',error1(end));
    fprintf('Row 2 parameter-error norm: %.6g\n',error2(end));
    fprintf('Total parameter-error norm: %.6g\n\n',totalError(end));

    results(k).caseID = k;
    results(k).finalEstimates = estimates(end,:);
    results(k).row1Error = error1(end);
    results(k).row2Error = error2(end);
    results(k).totalError = totalError(end);

    % Save numerical data
    save(fullfile(outDir, ...
        sprintf('Assignment1_P3_Case%d_Data.mat',k)), ...
        't','theta1','theta2','estimates','thetaTrue', ...
        'te','e','tx','x','tu','u', ...
        'error1','error2','totalError');

    % Parameter plots
    f1 = figure('Color','w', ...
                'Position',[100 100 1100 850], ...
                'Name',sprintf('P3 case %d: parameters',k));

    for j = 1:5
        subplot(3,2,j);

        plot(t,estimates(:,j),'b','LineWidth',1.2);
        hold on;
        plot([0 Tf],thetaTrue(j)*[1 1],'k--');

        grid on;
        xlabel('Time (s)');
        ylabel(['Estimate of ',names{j}]);
        title(sprintf('Case %d: %s',k,names{j}));
        legend('Estimate','True value','Location','best');
    end

    subplot(3,2,6);
    semilogy(t,max(totalError,1e-14),'b','LineWidth',1.2);
    grid on;
    xlabel('Time (s)');
    ylabel('Total parameter-error norm');
    title('All five parameters');

    savefig(f1,fullfile(outDir, ...
        sprintf('Assignment1_P3_Case%d_Parameters.fig',k)));

    % Plant response and errors
    f2 = figure('Color','w', ...
                'Position',[140 120 1000 800], ...
                'Name',sprintf('P3 case %d: errors',k));

    subplot(3,1,1);
    ix = tx<=30;
    iu = tu<=30;

    plot(tu(iu),u(iu),'k', ...
         tx(ix),x(ix,1),'b', ...
         tx(ix),x(ix,2),'r');

    grid on;
    xlabel('Time (s)');
    ylabel('Signal value');
    title(sprintf('Case %d: first 30 s',k));
    legend('u','x_1','x_2','Location','best');

    subplot(3,1,2);
    semilogy(te,max(abs(e(:,1)),1e-14),'b', ...
             te,max(abs(e(:,2)),1e-14),'r--');

    grid on;
    xlabel('Time (s)');
    ylabel('Absolute prediction error');
    legend('|e_1|','|e_2|','Location','best');

    subplot(3,1,3);
    semilogy(t,max(error1,1e-14),'b', ...
             t,max(error2,1e-14),'r--');

    grid on;
    xlabel('Time (s)');
    ylabel('Parameter-error norm');
    legend('Row 1','Row 2','Location','best');

    savefig(f2,fullfile(outDir, ...
        sprintf('Assignment1_P3_Case%d_Errors.fig',k)));

    drawnow;
end

save(fullfile(outDir,'Assignment1_P3_Summary.mat'),'results');

% Restore case 1 and save the model
set_param([mdl '/CaseID'],'Value','1');
save_system(mdl);

modelFile = get_param(mdl,'FileName');
copyfile(modelFile,fullfile(outDir,[mdl '.slx']));

copyfile(fullfile(scriptDir,'Assignment1_P3bc_Run.m'), ...
         fullfile(outDir,'Assignment1_P3bc_Run.m'));

% Include all files currently in the results folder
zipFile = fullfile(scriptDir,[folderName '.zip']);
zip(zipFile,folderName,scriptDir);

fprintf('Results folder:\n%s\n\n',outDir);
fprintf('ZIP file:\n%s\n',zipFile);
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