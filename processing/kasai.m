function v = kasai(iq, cfg)
    kern = [0.0073 0.0208 0.0294 0.0208 0.0073
            0.0208 0.0589 0.0833 0.0589 0.0208
            0.0294 0.0833 0.1179 0.0833 0.0294
            0.0208 0.0589 0.0833 0.0589 0.0208
            0.0073 0.0208 0.0294 0.0208 0.0073];
    a = conj(iq(:,:,1:end-1)) .* iq(:,:,2:end);
    ph = atan2(imag(a), real(a));
    v = cfg.velocitySign * (cfg.c0/2) * cfg.prf/(2*pi*cfg.loupasFdem*cfg.rfFs) * ph;
    for k = 1:size(v,3)
        v(:,:,k) = conv2(v(:,:,k), kern, 'same');
    end
end
