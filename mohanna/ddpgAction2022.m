function action = ddpgAction2022(policy, observation)
% Evaluate the trained DDPG actor using only base MATLAB numeric operations.
validateattributes(observation, {'numeric'}, {'real', 'finite', 'size', [24 NaN]});
x = policy.inputScale .* single(observation) + policy.inputBias;
x = max(0, policy.weights1 * x + policy.bias1);
x = max(0, policy.weights2 * x + policy.bias2);
action = policy.actionScale .* tanh(policy.weights3 * x + policy.bias3);
end
