function res = analyseMap(d, a, cfg, state)
% Wraps extractSWV into the res struct the rest of the pipeline consumes.
% state (optional) = struct(pos,tof,active) from the manual GUI; when given,
% the fit uses those edited points instead of a fresh detectToF.
    [tms, xmm] = mapAxes(d, cfg);
    map = reshape(d.maps(a,:,:), cfg.nCols, []);      % nPositions x nTime
    centerPos = xmm(ceil(numel(xmm)/2));
    
    if nargin >= 4 && ~isempty(state)
        pos = state.pos(state.active);
        tof = state.tof(state.active);
    else
        [pos, tof] = detectToF(map, tms, xmm, cfg, cfg.RelThresh);
    end
    isUp = pos >= centerPos;           % up = ROI half right of the focus, down = left half
    [vU, sU] = fitSWV(tof( isUp), pos( isUp), cfg.Robust);
    [vD, sD] = fitSWV(tof(~isUp), pos(~isUp), cfg.Robust);
    
    res.up   = struct('v',vU,'intercept',sU.intercept,'r2',sU.R2,'n',sU.n, ...
                      't',tof(isUp),'x',pos(isUp));
    res.down = struct('v',vD,'intercept',sD.intercept,'r2',sD.R2,'n',sD.n, ...
                      't',tof(~isUp),'x',pos(~isUp));
    res.ok = isfinite(vU) && isfinite(vD) && sU.n >= cfg.minPtsPerSide && ...
             sD.n >= cfg.minPtsPerSide && sU.R2 >= cfg.r2Warn && sD.R2 >= cfg.r2Warn;
    res.pos = pos; res.tof = tof; res.centerPos = centerPos;
    res.angleDeg = d.angles(a); res.tms = tms(:)'; res.xmm = xmm(:);
end
