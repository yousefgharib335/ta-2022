function action = ikController2022(~, model)
% One position-only differential IK update per simulation step.
target = model.targetStart + model.targetVelocity * ((model.stepCount + 1) * model.dt);
[hand, J] = pandaHandKinematics2022(model.q);
increment = pandaIKIncrement2022(J, target - hand);
% Preserve the direction of the update when one joint reaches its step cap.
limit = model.maxJointStep;
increment = increment / max(1, max(abs(increment)) / limit);
action = min(max(increment, -limit), limit);
end
