function [iz, ix] = roiNodes(d, cfg, D, L)
% Pixel row/col indices of every ROI node. Focal point is on the array axis
% ; each ROI is tilted about it by d.angles.
    ang = deg2rad(d.angles(:));
    nA  = numel(ang);

    r = reshape(((1:cfg.nRows) - (cfg.nRows+1)/2) * cfg.rowMM, 1, cfg.nRows, 1);
    c = reshape(((1:cfg.nCols) - (cfg.nCols+1)/2) * cfg.colMM, 1, 1, cfg.nCols);
    s = reshape(sin(ang), nA, 1, 1);
    k = reshape(cos(ang), nA, 1, 1);

    focusMM = cfg.focusMM;
    if isfield(d, 'focusMM') && ~isempty(d.focusMM) && isfinite(d.focusMM)
        focusMM = d.focusMM;               % per-trial focus from the trial list
    end
    fz = focusMM * ones(nA, 1);            % focal depth, on axis

    X = r.*s + c.*k;                       % nA x nRows x nCols
    Z = fz + r.*k - c.*s;

    if isfield(d, 'x_mm') && ~isempty(d.x_mm) && isfield(d, 'z_mm') && ~isempty(d.z_mm)
        % pixel grid supplied with the trial (pixel centres, mm)
        dx = mean(diff(d.x_mm(:)));  dz = mean(diff(d.z_mm(:)));
        xFirst = d.x_mm(1);          zFirst = d.z_mm(1);
    else
        % Verasonics grid derived from the config
        dx = cfg.dxMM;               dz = cfg.dzMM;
        xFirst = cfg.x0MM + cfg.dxMM/2;    % centre of the first pixel
        zFirst = cfg.z0MM + cfg.dzMM/2;
    end
    ix = min(max(round((X - xFirst)/dx) + 1, 1), L);
    iz = min(max(round((Z - zFirst)/dz) + 1, 1), D);
end
