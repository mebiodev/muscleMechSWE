function d = dcSV(th, GT, phi, zeta, rho)
% Derivative of the SV phase velocity with respect to the phase angle (used in Eqs. 8-9).
    c = cSV(th, GT, phi, zeta, rho);
    c(c == 0) = eps;
    d = (GT/rho) * (zeta - phi) .* sin(4*th) ./ c;
end
