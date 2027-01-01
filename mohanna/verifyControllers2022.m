function results = verifyControllers2022()
% Exercise both added controllers on the same ten seeded tasks, without plots.
rows = cell(10,2);
for k = 1:10
    [d,~,td] = runDDPGDemo2022(k,false);
    [p,~,tp] = runIKDemo2022(k,false);
    assert(isequal(td.taskCase,tp.taskCase),'Mismatched tuning cases.');
    assert(all(abs(td.appliedActions(:)) <= 0.01+1e-12));
    assert(all(abs(tp.appliedActions(:)) <= 0.01+1e-12));
    if p.Success
        assert(max(abs(tp.plan.actions(:)-tp.appliedActions(:))) < 1e-12);
    end
    rows{k,1} = [d.Success d.Steps d.JointLimitViolation d.CollisionViolation d.FinalWindowMaxError_M*1000];
    rows{k,2} = [p.Success p.Steps p.JointLimitViolation p.CollisionViolation p.FinalWindowMaxError_M*1000];
end
results = array2table(vertcat(rows{:}), 'VariableNames', ...
    {'Success','Steps','JointLimit','SelfCollision','FinalWindowMaxMM'});
results.Controller = [repmat({'DDPG'},10,1); repmat({'Planned IK'},10,1)];
results.Case = repmat((1:10)',2,1);
disp(results)
end
