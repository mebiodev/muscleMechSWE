function e = zetaRMSE(k, u, iu, data, GT, phi, rho)
% Paper: Eq. 11 (RMSE cost for zeta).
% RMSE between measured SV group speeds and the model at trial zeta = k.
% (Kept as a named helper: an anonymous fn cannot index svGroupAtRay's output.)
    pred = svGroupAtRay(u, GT, phi, k, rho);
    pred = pred(:);
    e = sqrt(mean((pred(iu) - data).^2));
end
