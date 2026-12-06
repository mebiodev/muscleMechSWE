function [v, stats] = feFitSWV(tof, pos, Robust)
% Shear wave velocity from a set of (arrival time, position) points.
%   tof  arrival times (ms) ;  pos positions (mm)
%   Robust  true -> bisquare robust fit (needs Statistics TB), default true
%   v     shear wave velocity (m/s), NaN if < 2 points
%   stats .R2 .CI (95% CI on v) .n .RMSE .intercept
    warning('off','stats:LinearModel:fit:IterationLimit');
    if nargin < 3 || isempty(Robust), Robust = true; end
    tof = tof(:);
    pos = pos(:);
    if numel(tof) < 2
        v = NaN;
        stats = struct('R2', NaN, 'CI', [NaN NaN], 'n', numel(tof), 'RMSE', NaN, 'intercept', NaN);
        return
    end
    if Robust
        mdl = fitlm(tof, pos, 'RobustOpts', 'on');
    else
        mdl = fitlm(tof, pos);
    end
    v  = mdl.Coefficients{2,1};
    ci = coefCI(mdl);
    stats = struct( ...
        'R2',        mdl.Rsquared.Ordinary, ...
        'CI',        ci(2,:), ...
        'n',         numel(tof), ...
        'RMSE',      mdl.RMSE, ...
        'intercept', mdl.Coefficients{1,1});
end
