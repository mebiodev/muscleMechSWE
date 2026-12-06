function Reps = buildRepetitions(Data, WV, cfg, splitDirections, requireOK)
% Probe-0 reps (SH0 + SV per repetition) with SH90 POOLED per elbow angle.
% All probe-90 tilt-0 speeds of a condition are pooled and attached to every
% rep of that condition, so GT (from SH90) is effectively shared per angle,
% while phi (from SH0) and SV/zeta stay per rep.
% Tilt angle == ray angle: each tilt map IS one ray direction, read directly.
% splitDirections kept for signature compatibility (ignored).
    if nargin < 6 || isempty(requireOK),       requireOK       = false; end
    if nargin < 5 || isempty(splitDirections), splitDirections = false; end %#ok<NASGU>

    tilts = cfg.tiltAngles(:);
    [~, i0] = min(abs(tilts));
    rayDeg = tilts(tilts ~= 0)';   % ray angles = nonzero tilts

    keep = false(numel(Data),1);
    for i = 1:numel(Data)
        keep(i) = isKey(WV, Data(i).name);
    end
    P = Data(keep);
    if isempty(P), error('no trials with results in the store'); end

    condKey = arrayfun(@(d)[d.activation '|' d.stretch], P, 'uni', 0);
    conds   = unique(condKey);

    Reps = struct('activation',{}, 'stretch',{}, 'rep',{}, 'direction',{}, ...
        'trial0',{}, 'sh90',{}, 'sh0L',{}, 'sh0R',{}, ...
        'svL',{}, 'svR',{}, 'rayAngles',{});

    for ci = 1:numel(conds)
        sel   = strcmp(condKey, conds{ci});
        G     = P(sel);
        parts = strsplit(conds{ci}, '|'); act = parts{1};
        if numel(parts) > 1, str = parts{2}; else, str = ''; end

        is0  = strcmp({G.probeAngle}, '0');
        is90 = strcmp({G.probeAngle}, '90');
        A0   = G(is0);   [~, o] = sort([A0.number]);  A0 = A0(o);
        A90  = G(is90);

        if isfield(cfg,'skipRepTrials') && ~isempty(cfg.skipRepTrials)
            A0  = A0(~ismember({A0.name},  cfg.skipRepTrials));
            A90 = A90(~ismember({A90.name}, cfg.skipRepTrials));
        end

        % --- pooled SH90 for this elbow angle: all probe-90 tilt-0 speeds ---
        sh90pool = [];
        for r = 1:numel(A90)
            rec90    = WV(A90(r).name);
            sh90pool = [sh90pool, pullWV(rec90, i0, [1 2], requireOK)]; %#ok<AGROW>
        end

        if isempty(A0)
            fprintf('[skip] act=%s stretch=%s: no probe-0 trials\n', act, str);
            continue
        end
        if isempty(sh90pool)
            fprintf('[warn] act=%s stretch=%s: no probe-90 SH90 pooled (GT will be NaN)\n', act, str);
        end

        % --- one rep per probe-0 trial ---
        for r = 1:numel(A0)
            rec0   = WV(A0(r).name);
            t0name = A0(r).name;

            sh0L = pullWV(rec0, i0, 2, requireOK);   % down = left  = col 2
            sh0R = pullWV(rec0, i0, 1, requireOK);   % up   = right = col 1

            % SV: one tilt row per ray angle (tilt == ray angle)
            svL = cell(1, numel(rayDeg));
            svR = cell(1, numel(rayDeg));
            for k = 1:numel(rayDeg)
                kk = round(rayDeg(k)/5);
                svL{k} = pullWV(rec0, i0+kk, 2, requireOK);
                svR{k} = pullWV(rec0, i0+kk, 1, requireOK);
            end

            Reps(end+1) = struct( ...
                'activation',act, 'stretch',str, 'rep',r, 'direction','LR', ...
                'trial0',t0name, 'sh90',sh90pool, 'sh0L',sh0L, 'sh0R',sh0R, ...
                'svL',{svL}, 'svR',{svR}, 'rayAngles',rayDeg);   %#ok<AGROW>
        end
    end
    fprintf('\n%d repetition record(s) over %d condition(s)\n', numel(Reps), numel(conds));
end
