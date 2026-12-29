function summary = validation_cases(group,names,starts,plants,loads)
% Each row is one experiment. Compute the nominal gain before selecting plants.
run('linearize.m');
run('LQR.m');
p_nominal = parameters();
out = fullfile('generated','matlab');
if ~isfolder(out), mkdir(out); end
n = numel(names);
if nargin<4, plants = repmat(p_nominal,n,1); end
if nargin<5, loads = zeros(n,2); end
rows = cell(n,1);
for j = 1:n
    config = struct('loadNm',loads(j,1),'duration',loads(j,2),'loadStart',5);
    result = simulate_hybrid(starts(j,:).',p_nominal,plants(j),K,config);
    save(fullfile(out,names(j)+".mat"),'result')
    rows{j} = [table(names(j),'VariableNames',{'Case'}) struct2table(result.metrics)];
end
summary = vertcat(rows{:});
writetable(summary,fullfile(out,group+".csv"))
disp(summary(:,{'Case','Integrated','Recovered','Entry_s','Settling_s','Reason'}))
end
