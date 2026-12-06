function makeLoads3D(intensity, ROLNodes, Isppa, FIELD_PARAMS, SimulationDir)
% Paper: Sec. III.E.3 (intensity -> axial nodal point loads, F = 2*alpha*I/c, following Palmeri et al. 2017).
% Axial (z) push only. Vectorized; per-node-curve architecture (small restart) kept.

    intensity = intensity(:);
    onPlane = abs(ROLNodes(:,2)) < 1e-9;                 % x = column 2

    % --- intensity -> nodal force ----------------------------------------
    PeakIntensity = max(intensity);
    if PeakIntensity <= 0 || isnan(PeakIntensity)
        error('Field II returned non-positive/NaN peak intensity -- check ROI and FIELD_PARAMS.')
    end
    I = intensity ./ PeakIntensity;
    RadialDist = sqrt(sum(ROLNodes(:,2:4).^2, 2));
    I(RadialDist < 0.005) = 0;                           % near-field exclusion
    ScaledIntensity = I * Isppa;

    AlphaNp    = FIELD_PARAMS.alpha_dB_cm_MHz * FIELD_PARAMS.freq_MHz / 8.686;   % Np/cm
    SoundSpeed = FIELD_PARAMS.sound_speed_m_s;
    PointLoad  = (2*AlphaNp*ScaledIntensity) / SoundSpeed;   % N, per node
    PointLoad(onPlane) = PointLoad(onPlane) / 2;
    NodeID = ROLNodes(:,1);

    % --- bulk read -------------------------------------------------------
    FilePath = fullfile(SimulationDir, 'CurveDefinition.dyn');
    lines = readlines(FilePath);                          % R2020b+

    % --- LCID -> title-line map (single vectorized pass) -----------------
    isTitle     = startsWith(lines, "LoadingCurve ");
    titleLineNo = find(isTitle);
    titleLCID   = str2double(extractAfter(lines(isTitle), "LoadingCurve "));

    [okz, posz] = ismember(NodeID, titleLCID);           % z-curve = LCID NodeID

    % --- skip mask (NaN / excessive / missing curve) ---------------------
    skip = isnan(ScaledIntensity) | ScaledIntensity > 10*Isppa | ~okz;
    keep = ~skip;

    hz = titleLineNo(posz(keep));
    Fz = -PointLoad(keep);                               % axial push, -z

    % --- vectorized overwrite of points 1 and 2 (title+4, title+5) -------
    lines(hz+4) = compose("0.0, %0.9e ",      Fz);
    lines(hz+5) = compose("0.000189, %0.9e ", Fz);

    % --- bulk write ------------------------------------------------------
    writelines(lines, FilePath);                          % R2022a+

    if any(~okz)
        warning('%d node(s) had no matching LoadingCurve.', nnz(~okz));
    end
    fprintf('Wrote %d point loads, skipped %d (excessive/NaN/missing curve).\n', ...
            nnz(keep), nnz(skip));
end
