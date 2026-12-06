function y = lowpassTime(x, cfg)
% zero-phase low-pass along the last (page) dimension, order reduced if the
% page count is too short for filtfilt padding
    sz = size(x);
    n  = sz(end);
    ord = cfg.lowpassOrder;
    while ord >= 2
        [z, p, k] = butter(ord, cfg.lowpassHz/(cfg.prf/2), 'low');
        [sos, g]  = zp2sos(z, p, k);
        if n > 3*(2*size(sos,1)+1)
            y = zeros(sz, 'single');
            for i = 1:sz(1)                       % slab by slab, bounded memory
                slab = reshape(x(i,:,:,:), [], n).';        % n x (L*F)
                slab = filtfilt(sos, g, double(slab));
                y(i,:,:,:) = reshape(single(slab.'), 1, sz(2), sz(3), n);
            end
            return
        end
        ord = ord - 2;
    end
    warning('only %d pages: skipping the temporal low-pass', n);
    y = single(x);
end
