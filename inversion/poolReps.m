function P = poolReps(Rs)
% POOLREPS  Concatenate all points across a set of repetitions into one struct.
%   Reads the fields fitCore needs: sh0L, sh0R, sh90 (vectors) and
%   svL, svR (per-ray-angle cells). rayAngles taken from the first rep.

    P.sh0L = []; P.sh0R = []; P.sh90 = [];
    P.rayAngles = Rs(1).rayAngles;
    nA = numel(P.rayAngles);
    [P.svL{1:nA}] = deal([]);  [P.svR{1:nA}] = deal([]);

    for j = 1:numel(Rs)
        R = Rs(j);
        if isfield(R,'sh0L'), P.sh0L = [P.sh0L; R.sh0L(:)]; end
        if isfield(R,'sh0R'), P.sh0R = [P.sh0R; R.sh0R(:)]; end
        if isfield(R,'sh90'), P.sh90 = [P.sh90; R.sh90(:)]; end
        for a = 1:nA
            if ~isempty(R.svL), P.svL{a} = [P.svL{a}; R.svL{a}(:)]; end
            if ~isempty(R.svR), P.svR{a} = [P.svR{a}; R.svR{a}(:)]; end
        end
    end
end
