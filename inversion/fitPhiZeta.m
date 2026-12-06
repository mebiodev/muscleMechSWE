function [phi, zeta, rmse, nrmse, n] = fitPhiZeta(GT, sh0, rayDeg, sv, rho, phiBounds, zetaBounds, phi0, zeta0)
% Joint fit of Phi and zeta with GT fixed (alternative to the sequential
% fit of Sec. III.C; select it with cfg.fitProcedure = 'joint').
% Minimises the RMSE between the measured speeds and the model group speed,
% using the SH speeds along the fibers (ray angle 0, where SH and SV
% coincide) and the SV speeds at the ray angles rayDeg (|ray angle| used).
%   GT            shear modulus across the fibers (Pa), fixed
%   sh0           SH speeds along the fibers (m/s)
%   rayDeg, sv    sv{i}: SV speeds (m/s) at ray angle rayDeg(i) (deg)
%   phiBounds, zetaBounds   search ranges, e.g. [0 20] and [1 20]
%   phi0, zeta0   starting values (e.g. the sequential estimates)
    phi = NaN; zeta = NaN; rmse = NaN; nrmse = NaN;
    sh0 = sh0(:); sh0 = sh0(isfinite(sh0));
    alpha = zeros(numel(sh0), 1);
    data  = sh0;
    for i = 1:numel(rayDeg)
        vv = sv{i}(:); vv = vv(isfinite(vv));
        alpha = [alpha; deg2rad(abs(rayDeg(i)))*ones(numel(vv),1)]; %#ok<AGROW>
        data  = [data; vv];                                         %#ok<AGROW>
    end
    n = numel(data);
    if n < 3 || ~isfinite(GT), return; end

    [u, ~, iu] = unique(alpha);
    obj = @(p) jointRMSE(p, u, iu, data, GT, rho, phiBounds, zetaBounds);
    p0  = [min(max(phi0,  phiBounds(1)),  phiBounds(2)), ...
           min(max(zeta0, zetaBounds(1)), zetaBounds(2))];
    p   = fminsearch(obj, p0, optimset('TolX', 1e-6, 'TolFun', 1e-10, ...
                                       'MaxFunEvals', 4000, 'Display', 'off'));
    phi  = p(1);
    zeta = p(2);
    rmse  = obj(p);
    nrmse = rmse / sqrt(mean(data.^2));
end

function e = jointRMSE(p, u, iu, data, GT, rho, phiBounds, zetaBounds)
% RMSE cost for (Phi, zeta); outside the search ranges the cost is Inf.
    if p(1) < phiBounds(1) || p(1) > phiBounds(2) || ...
       p(2) < zetaBounds(1) || p(2) > zetaBounds(2)
        e = Inf; return
    end
    pred = svGroupAtRay(u, GT, p(1), p(2), rho);
    pred = pred(:);
    e = sqrt(mean((pred(iu) - data).^2));
end
