function d = buildMaps(d, cfg)
% Paper: Sec. III.B and Fig. 1(b,d) (ROI averaging -> velocity-time maps).
% ROI velocity maps for one trial: one normalised space-time map per tilt angle.
% Repetitions are averaged, discarding the first.
        [D, L, F, P] = size(d.vpixel);
        if F < 2
            error('%s: need at least 2 push repetitions, got %d', d.name, F);
        end
    
        [iz, ix] = roiNodes(d, cfg, D, L);
        nA  = numel(d.angles);
        lin = sub2ind([D L], iz, ix);          % nA x nRows x nCols
        V2  = reshape(d.vpixel, D*L, F, P);
    
        raw = zeros(nA, cfg.nCols, P, 'single');
        for a = 1:nA
            idx  = reshape(lin(a,:,:), cfg.nRows*cfg.nCols, 1);
            roi  = reshape(V2(idx, :, :), cfg.nRows, cfg.nCols, F, P);
            profile = reshape(mean(roi, 1), cfg.nCols, F, P);          % average over ROI depth
            raw(a,:,:) = reshape(mean(profile(:, 2:end, :), 2), 1, cfg.nCols, P);  % drop rep 1
        end
    
        maps = zeros(size(raw), 'single');
        for a = 1:nA
            maps(a,:,:) = normalizePages(reshape(raw(a,:,:), cfg.nCols, P));
        end
    
        d.maps    = maps;
        d.mapsRaw = raw;
        fprintf('%s: maps %s (%d tilts x %d cols x %d pages)\n', ...
            d.name, mat2str(size(maps)), nA, cfg.nCols, P);
end
