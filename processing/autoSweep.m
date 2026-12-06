function autoSweep(Data, cfg, WV)
% Auto-detect ToF and fit every (trial, angle), store into WV. No GUI.
    for i = 1:numel(Data)
        d = Data(i);
        for a = 1:numel(d.angles)
            res = analyseMap(d, a, cfg, []);   % [] = fresh detectToF, no manual edits
            storePut(WV, d, a, res);
        end
        fprintf('%s auto-analyzed\n', d.name);
    end
end
