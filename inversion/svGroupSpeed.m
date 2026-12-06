function V = svGroupSpeed(th, GT, phi, zeta, rho)
% Paper: Eq. 8 (SV group speed from the phase velocity and its derivative).
    c = cSV(th, GT, phi, zeta, rho);
    d = dcSV(th, GT, phi, zeta, rho);
    V = hypot(c.*sin(th) + d.*cos(th), c.*cos(th) - d.*sin(th));
end
