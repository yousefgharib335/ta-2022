function [metrics, fig, trace] = runIKDemo2022(caseNumber, showFigure)
% Simulate Planned IK on the same ten tuning cases as runTD3Demo2022.
if nargin < 1, caseNumber = 1; end
if nargin < 2, showFigure = true; end
[metrics, fig, trace] = runPanda2022('Planned IK', caseNumber, showFigure);
end
