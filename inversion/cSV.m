function c = cSV(th, GT, phi, zeta, rho)
% Paper: Eq. 6 (SV phase velocity).
    c = sqrt(GT/rho .* (1 + phi + (zeta - phi) .* sin(2*th).^2));
end
