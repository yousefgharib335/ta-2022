function maxDifference = exportDDPGPolicy2022()
% Run on a MATLAB release that loads the original trained agent.
folder = fileparts(mfilename('fullpath'));
root = fileparts(folder);
addpath(root);
setupProject();
cfg = teamConfig();
source = fullfile(cfg.resultsDir, 'ddpg_agent.mat');
assert(isfile(source), 'Run the exporter in the full project with the final DDPG MAT-file.');
saved = load(source);
assert(isa(saved.agent, 'rl.agent.rlDDPGAgent') && saved.actualEnvironmentSteps == 300000 && ...
    saved.reachedFullTask, 'Expected the final 300,000-step DDPG agent.');
trainingHistoryForRun(saved,cfg,'ddpg');
actor = getActor(saved.agent);
network = getModel(actor);
layers = network.Layers;
names = string({layers.Name});
normalization = layers(names == "actor_normalize");
policy.inputScale = single(normalization.Scale(:));
policy.inputBias = single(normalization.Bias(:));
output = layers(names == "actor_scale");
policy.actionScale = single(output.Scale);
first = layers(names == "actor_fc1");
second = layers(names == "actor_fc2");
last = layers(names == "actor_output");
policy.weights1 = first.Weights;
policy.bias1 = first.Bias;
policy.weights2 = second.Weights;
policy.bias2 = second.Bias;
policy.weights3 = last.Weights;
policy.bias3 = last.Bias;
policy.trainingSteps = saved.actualEnvironmentSteps;
policy.algorithm = 'DDPG';
assert(isequal(size(policy.weights1), [128 24]) && ...
    isequal(size(policy.weights2), [128 128]) && isequal(size(policy.weights3), [7 128]));
assert(abs(double(policy.actionScale)-cfg.maxIncrement)<1e-8);

oldRng = rng;
restoreRng = onCleanup(@() rng(oldRng));
rng(2022, 'twister');
sampleObservations = rand(24, 128, 'single');
sampleObservations(1:7, :) = 4 * sampleObservations(1:7, :) - 2;
sampleObservations(11:23, :) = 0.02 * sampleObservations(11:23, :) - 0.01;
expectedActions = zeros(7, size(sampleObservations, 2), 'single');
for k = 1:size(sampleObservations, 2)
    result = getAction(actor, {double(sampleObservations(:, k))});
    expectedActions(:, k) = result{1}(:);
end
maxDifference = max(abs(ddpgAction2022(policy, sampleObservations) - expectedActions), [], 'all');
assert(maxDifference < 1e-7, 'The exported actor disagrees with the original.');
save(fullfile(folder, 'ddpg_policy_r2022.mat'), ...
    'policy', 'sampleObservations', 'expectedActions', '-v7');
fprintf('Maximum difference from the original DDPG actor: %.3g rad.\n', maxDifference);
end
