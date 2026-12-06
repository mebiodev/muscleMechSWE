function Data = loadTrials(cfg)
% Load the trials listed in cfg.trialList (CSV) from cfg.dataDir.
%
% Trial list columns (one row per acquisition):
%   file        trial .mat file (relative to cfg.dataDir, or absolute)   required
%   probe_deg   0 = probe parallel to the fibers, 90 = perpendicular      required
%   condition   condition label, e.g. joint angle ('90', '105', ...)      required
%   activation  activation level label (default '0')                      optional
%   focus_z_mm  push focal depth for this trial, mm (default cfg.focus)   optional
%
% Each trial file holds either complex IQ data (variable IQ, or IQData as
% saved by the Verasonics script) or axial particle velocity (vel, m/s),
% sized depth x lateral x pushes x time. Optional: x_mm, z_mm (pixel
% centres, mm). See validateTrial.m and the README.
%
% For data from other systems, convert each acquisition with
% processing/converters/convert_template.m.

    if isempty(cfg.trialList) || ~isfile(cfg.trialList)
        error('cfg.trialList must point to the trial list CSV (got "%s")', cfg.trialList);
    end
    T = readtable(cfg.trialList, 'TextType', 'string', 'Delimiter', ',');
    T.Properties.VariableNames = lower(strtrim(T.Properties.VariableNames));
    need = {'file','probe_deg','condition'};
    miss = need(~ismember(need, T.Properties.VariableNames));
    if ~isempty(miss)
        error('trial list is missing column(s): %s', strjoin(miss, ', '));
    end
    if ~ismember('activation', T.Properties.VariableNames)
        T.activation = repmat("0", height(T), 1);
    end
    if ~ismember('focus_z_mm', T.Properties.VariableNames)
        T.focus_z_mm = nan(height(T), 1);
    end

    lab = @(x) strtrim(string(x));              % numbers or text -> label
    num = @(x) str2double(lab(x));

    tpl = struct('name','','number',0,'path','','iq',[],'vel',[],'vpixel',[], ...
        'maps',[],'mapsRaw',[],'probeAngle','','activation','','stretch','', ...
        'excitation','point','angles',[],'x_mm',[],'z_mm',[],'focusMM',NaN);
    Data = repmat(tpl, height(T), 1);
    keep = true(height(T), 1);

    for i = 1:height(T)
        p = char(lab(T.file(i)));
        if ~isfile(p), p = fullfile(cfg.dataDir, p); end
        [~, nm] = fileparts(p);

        probe = char(lab(num(T.probe_deg(i))));          % '0.0' -> '0'
        cond  = lab(T.condition(i));
        if ~isnan(str2double(cond)), cond = string(num2str(str2double(cond))); end
        act   = lab(T.activation(i));
        if ~isnan(str2double(act)), act = string(num2str(str2double(act))); end
        cond = char(cond); act = char(act);

        % row filters (same as the original pipeline)
        trialNo = str2double(regexp(nm, '\d+', 'match', 'once'));
        if isnan(trialNo), trialNo = i; end
        if ~isempty(cfg.activationOnly) && ~strcmp(act, cfg.activationOnly)
            keep(i) = false; continue
        end
        if ~isempty(cfg.probeAnglesKeep) && ~ismember(probe, cfg.probeAnglesKeep)
            keep(i) = false; continue
        end
        if ~isempty(cfg.skipTrials) && ismember(trialNo, cfg.skipTrials)
            keep(i) = false; continue
        end
        if ~isempty(cfg.stretchRange)
            st = str2double(cond);
            if isnan(st) || st < cfg.stretchRange(1) || st > cfg.stretchRange(2)
                keep(i) = false; continue
            end
        end
        if ~isfile(p)
            warning('trial %s listed but %s missing -- skipping', nm, p);
            keep(i) = false; continue
        end

        S = load(p);
        S = validateTrial(S, nm, cfg);

        Data(i).name = nm; Data(i).number = trialNo; Data(i).path = p;
        Data(i).angles = cfg.tiltAngles(:)';
        Data(i).iq  = S.IQ;
        Data(i).vel = S.vel;
        Data(i).x_mm = S.x_mm;  Data(i).z_mm = S.z_mm;
        Data(i).probeAngle = probe;
        Data(i).activation = act;
        Data(i).stretch    = cond;
        f = num(T.focus_z_mm(i));
        if isfinite(f), Data(i).focusMM = f; end
    end
    Data = Data(keep);
    if isempty(Data)
        error('no listed trial was loaded from %s', cfg.dataDir);
    end
end
