function [zeta, rmse, nrmse, n] = fitZeta(GT, phi, rayDeg, sv, rho, bounds)
% Paper: Sec. III.C, Eq. 11 (SV mode -> zeta, GT and Phi fixed).
% Fit zeta to the measured SV group speeds. sv{i} holds the speeds at ray angle
% rayDeg(i); pool them into (alpha, data) and minimise the RMSE between the model
% group speed and the data over zeta (coarse grid + fminbnd).
    zeta = NaN; rmse = NaN; nrmse = NaN;
    alpha = []; data = [];
    for i = 1:numel(rayDeg)
        vv = sv{i}(:);
        alpha = [alpha; deg2rad(rayDeg(i))*ones(numel(vv),1)]; %#ok<AGROW>
        data  = [data; vv];                                    %#ok<AGROW>
    end
    n = numel(data);
    if n < 2 || ~isfinite(GT), return; end
    
    [u, ~, iu] = unique(alpha);
    obj = @(k) zetaRMSE(k, u, iu, data, GT, phi, rho);
    
    kg   = linspace(bounds(1), bounds(2), 40);
    vals = arrayfun(obj, kg);
    [~, j] = min(vals);
    lo = kg(max(j-1, 1));
    hi = kg(min(j+1, numel(kg)));
    [zeta, rmse] = fminbnd(obj, lo, hi, optimset('TolX',1e-6,'Display','off'));
    nrmse = rmse / sqrt(mean(data.^2));
end

