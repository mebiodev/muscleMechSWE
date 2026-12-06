function a = svRayAngle(th, GT, phi, zeta, rho)
% Paper: Eq. 9 (ray angle psi from the phase angle alpha).
    a = th + atan(dcSV(th, GT, phi, zeta, rho) ./ cSV(th, GT, phi, zeta, rho));
end
