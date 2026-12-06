function v = loupas(iq, cfg)
% Paper: Sec. III.B (Loupas et al., 1995, 2-D autocorrelation).
% 2-D autocorrelator.  iq: D x L x T complex  ->  v: (D-M+1) x L x (T-N), m/s
%   v = sign * (c/2) * (f_PRF/f_s) * phi_t / (2*pi*f_dem + phi_a)
    M = cfg.loupasM;
    N = cfg.loupasN;
    
    ct = conj(iq(:,:,1:end-1)) .* iq(:,:,2:end);      % temporal lag 1
    ca = conj(iq(1:end-1,:,:)) .* iq(2:end,:,:);      % axial   lag 1
    
    UU = boxsum(imag(ct), M, N-1);
    UD = boxsum(real(ct), M, N-1);
    DU = boxsum(imag(ca), M-1, N);
    DD = boxsum(real(ca), M-1, N);
    
    nt = min(size(UU,3), size(DU,3));
    UU = UU(:,:,1:nt); UD = UD(:,:,1:nt);
    DU = DU(:,:,1:nt); DD = DD(:,:,1:nt);
    
    phT = atan2(UU, UD);              % quadrant-correct, no aliasing above +/-pi/2
    phA = atan2(DU, DD);
    
    gain = cfg.prf/cfg.rfFs;          % Loupas scaling: f_PRF / f_s
    v = (cfg.velocitySign*cfg.c0/2) * gain * phT ./ (2*pi*cfg.loupasFdem + phA);
    v = v(:,:,1:size(iq,3)-N);
end
