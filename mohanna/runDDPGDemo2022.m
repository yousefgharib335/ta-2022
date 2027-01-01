function [metrics, fig, trace] = runDDPGDemo2022(caseNumber, showFigure)
% Simulate DDPG on the same ten tuning cases as runTD3Demo2022.
if nargin < 1, caseNumber = 1; end
if nargin < 2, showFigure = true; end
[metrics, fig, trace] = runPanda2022('DDPG', caseNumber, showFigure);
end
