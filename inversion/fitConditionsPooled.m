function T = fitConditionsPooled(Reps, cfg, preGTmap)
% Paper: Sec. III.D (pooled fit, leave-one-repetition-out jackknife SE).
% One pooled fit per (activation,stretch); leave-one-rep-out (jackknife) error.

    if nargin < 3, preGTmap = []; end
    actC = {Reps.activation};
    strC = {Reps.stretch};
    key  = strcat(string(actC(:)), "|", string(strC(:)));
    [ukey, ~, g] = unique(key, 'stable');

    T = table();
    for c = 1:numel(ukey)
        sel   = find(g == c);  R = numel(sel);
        parts = split(ukey(c), "|");

        % resolve preGT for this condition's stretch
        preGT = [];
        if ~isempty(preGTmap) && isKey(preGTmap, char(parts(2)))
            preGT = preGTmap(char(parts(2)));
        end

        est = fitCore(poolReps(Reps(sel)), cfg, preGT);
        fn = fieldnames(est);

        loo = nan(R, numel(fn));
        for i = 1:R
            othr = sel([1:i-1, i+1:end]);
            if isempty(othr), continue; end
            ei = fitCore(poolReps(Reps(othr)), cfg, preGT);
            loo(i,:) = cellfun(@(f) ei.(f), fn);
        end
        m  = mean(loo, 1, 'omitnan');
        se = sqrt((R-1)/R * sum((loo - m).^2, 1, 'omitnan'));

        row = struct('activation', char(parts(1)), ...
                     'stretch',    char(parts(2)), 'nRep', R);
        for k = 1:numel(fn)
            row.(fn{k})         = est.(fn{k});
            row.([fn{k} '_se']) = se(k);
        end
        T = [T; struct2table(row, 'AsArray', true)]; %#ok<AGROW>
    end
end
