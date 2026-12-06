function [tms, xmm] = mapAxes(d, cfg)
% Physical axes of a map: time (ms) and lateral position (mm).
    P   = size(d.maps, 3);
    tms = (0:P-1) / cfg.prf * 1e3;
    xmm = ((1:cfg.nCols) - (cfg.nCols+1)/2) * cfg.colMM;
end
