function [pos, tof, pk] = feDetectToF(map, tRange, xRangemm, cfg, RelThresh)
% Arrival time of the shear wave at each lateral position: peak particle
% velocity per position, refined to sub-timestep precision by a 3-point
% parabola through the samples straddling the peak. Positions whose peak is
% below RelThresh * global peak are rejected; peaks on the first/last time
% sample are rejected too if cfg.rejectEdgePeaks is true.
%   map  NumPositions x NumTimePoints ;  pos/tof/pk are column vectors.
    % cfg may be [] (simulation code): edge peaks are then kept.
    if nargin < 4, cfg = []; end
    if nargin < 5 || isempty(RelThresh), RelThresh = 0.10; end
    map      = double(map);
    tRange   = tRange(:).';
    xRangemm = xRangemm(:);

    [pk, idx] = max(map, [], 2);
    pk = pk(:); idx = idx(:);
    nT = size(map, 2);
    dt = mean(diff(tRange));

    interior = idx > 1 & idx < nT;
    rows = (1:numel(idx)).';
    ym = zeros(size(idx)); y0 = zeros(size(idx)); yp = zeros(size(idx));
    ym(interior) = map(sub2ind(size(map), rows(interior), idx(interior)-1));
    y0(interior) = map(sub2ind(size(map), rows(interior), idx(interior)  ));
    yp(interior) = map(sub2ind(size(map), rows(interior), idx(interior)+1));

    denom = ym - 2*y0 + yp;
    delta = zeros(size(idx));
    ok = interior & abs(denom) > eps;
    delta(ok) = 0.5 * (ym(ok) - yp(ok)) ./ denom(ok);
    delta = max(min(delta, 0.5), -0.5);

    tof = tRange(idx).' + delta * dt;

    keep = pk >= RelThresh * max(pk);                 % amplitude rejection
    if isfield(cfg,'rejectEdgePeaks') && cfg.rejectEdgePeaks
        keep = keep & interior;                       % drop peaks on the first/last sample
    end
    pos = xRangemm(keep);
    tof = tof(keep);
    pk  = pk(keep);
end
