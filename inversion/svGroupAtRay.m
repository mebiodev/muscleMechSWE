function V = svGroupAtRay(alpha, GT, phi, zeta, rho)
% Paper: Eqs. 6-9 (SV group speed at given ray angles).
% group speed at ray angles alpha [rad]; inverts alpha(theta) numerically.
% The SV profile is symmetric about the fibers, V(-alpha) = V(alpha), and
% theta is searched on 0-90 deg only, so the absolute ray angle is used.
    th = linspace(0, pi/2, 1441);
    aa = svRayAngle(th, GT, phi, zeta, rho);
    V  = zeros(size(alpha));
    for i = 1:numel(alpha)
        a  = abs(alpha(i));
        dd = aa - a;
        j  = find(sign(dd(1:end-1)).*sign(dd(2:end)) < 0, 1);
        if isempty(j)                       % cusp / no crossing: nearest theta
            [~, jj] = min(abs(dd));
            root = th(jj);
        else
            root = fzero(@(x) svRayAngle(x, GT, phi, zeta, rho) - a, ...
                         [th(j) th(j+1)]);
        end
        V(i) = svGroupSpeed(root, GT, phi, zeta, rho);
    end
end
