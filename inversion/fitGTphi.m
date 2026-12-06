function [GT, phi, rmse, nrmse] = fitGTphi(sh0, sh90, rho, preGT)
% Paper: Sec. III.C (SH mode -> GT and Phi).
% Two-stage, decoupled TI fit:
%   Stage 1  GT  <- pooled SH90 only:  c(90)^2 = GT/rho     => GT = rho*mean(sh90^2)
%   Stage 2  phi <- SH0 with GT fixed: c(0)^2  = GT/rho*(1+phi)
%                   => phi = rho*mean(sh0^2)/GT - 1   (clamped >= 0)
    GT = NaN; phi = NaN; rmse = NaN; nrmse = NaN;
    sh0  = sh0(:);  sh0  = sh0(isfinite(sh0));
    sh90 = sh90(:); sh90 = sh90(isfinite(sh90));
    if isempty(sh90) && ~(nargin >= 4 && ~isempty(preGT) && isfinite(preGT)), return; end

    % Stage 1: GT either fixed (previous experiment) or from pooled SH90
    if nargin >= 4 && ~isempty(preGT) && isfinite(preGT)
        GT = preGT;                              % preGT: use previous value
    else
        GT = max(rho * mean(sh90.^2), 1);        % manualGT: measure from SH90
    end

    % Stage 2: phi from SH0, GT held fixed
    if ~isempty(sh0)
        phi = max(rho * mean(sh0.^2) / GT - 1, 0);
    else
        phi = 0;
    end

    % Fit quality against the analytic model with these params
    v   = [sh0; sh90];
    eta = [zeros(numel(sh0),1); (pi/2)*ones(numel(sh90),1)];
    if ~isempty(v)
        pred  = cSH(eta, GT, phi, rho);
        rmse  = sqrt(mean((pred - v).^2));
        nrmse = rmse / sqrt(mean(v.^2));
    end
end
