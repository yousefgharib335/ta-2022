function [metrics, fig, trace] = runPanda2022(controller, caseNumber, showFigure)
% Use exactly the seeded tuning sequence used by runTD3Demo2022.
validateattributes(caseNumber, {'numeric'}, {'scalar', 'integer', '>=', 1, '<=', 10});
folder = fileparts(fileparts(mfilename('fullpath')));
addpath(fileparts(folder));
setupProject();
cfg = teamConfig();
oldRng = rng;
restoreRng = onCleanup(@() rng(oldRng));
[~, model] = createTrackingEnvironment(cfg);
rng(cfg.validationSeed, 'twister');
for k = 1:caseNumber
    reset(model);
end
taskCase = struct('q', model.q, 'targetStart', model.targetStart, ...
    'targetVelocity', model.targetVelocity);
if strcmp(controller,'DDPG')
    saved = load(fullfile(folder,'ddpg_policy_r2022.mat'));
    assert(strcmp(saved.policy.algorithm,'DDPG') && saved.policy.trainingSteps == 300000);
    actions = ddpgAction2022(saved.policy,saved.sampleObservations);
    assert(max(abs(actions(:)-saved.expectedActions(:))) < 1e-7, ...
        'Portable DDPG actor failed its reference-action check.');
    [metrics, trace] = runControllerEpisode(model, taskCase, ...
        @(obs, ~) ddpgAction2022(saved.policy, obs));
elseif strcmp(controller,'Planned IK')
    [metrics, trace] = runPlannedIK2022(model, taskCase);
else
    error('Unexpected controller.');
end
trace.taskCase = taskCase;
fprintf('%s case %d: %s, success %d, %d steps, final-window max %.6g mm.\n', ...
    controller, caseNumber, char(metrics.Status), metrics.Success, metrics.Steps, ...
    1000 * metrics.FinalWindowMaxError_M);

fig = [];
if ~showFigure || metrics.Steps == 0, return; end
fig = figure('Name', sprintf('%s | Panda case %d', controller, caseNumber), 'Color', 'white');
layout = tiledlayout(fig, 2, 2, 'Padding', 'compact');
showPose(nexttile(layout), model, taskCase.q, taskCase.targetStart, 'Start');
showPose(nexttile(layout), model, model.q, model.targetPosition, 'Finish');
ax = nexttile(layout, [1 2]);
plot(ax, (1:metrics.Steps) * cfg.dt, 1000 * trace.trackingErrors, 'LineWidth', 1.5);
xline(ax, (cfg.maxSteps - cfg.finalWindowSteps) * cfg.dt, ':', 'Final 5 s');
yline(ax, 1000 * cfg.posTol, '--', '20 mm tolerance');
xlabel(ax, 'Simulated time (s)');
ylabel(ax, 'Tracking error (mm)');
grid(ax, 'on');
end

function showPose(ax, model, q, target, label)
show(model.Robot, q, 'Parent', ax, 'Frames', 'off');
hold(ax, 'on');
plot3(ax, target(1), target(2), target(3), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
title(ax, label);
view(ax, 135, 25);
end
