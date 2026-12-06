function c = cSH(th, GT, phi, rho)
% Paper: Eq. 6 (SH phase velocity).
    c = sqrt(GT/rho .* (1 + phi .* cos(th).^2));
end
