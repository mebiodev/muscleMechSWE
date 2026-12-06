function cfg = deriveConfig(cfg)
% Quantities derived from the base settings (call again after editing cfg).

cfg.wlMM    = cfg.c0 / (cfg.f0MHz*1e3);                 % wavelength, mm
cfg.dxMM    = cfg.pdeltaX * cfg.wlMM;
cfg.dzMM    = cfg.pdeltaZ * cfg.wlMM;
cfg.x0MM    = -(cfg.transSpacing*cfg.wlMM) * (cfg.transElements-1)/2;
cfg.z0MM    = cfg.startDepth * cfg.wlMM;
cfg.focusMM = cfg.focus * cfg.wlMM;
cfg.rowMM   = cfg.offsetRow * cfg.wlMM;
cfg.colMM   = cfg.offsetCol * cfg.wlMM;

fprintf('wavelength = %.4f mm | pixel = %.4f x %.4f mm | focus = %.2f mm\n', ...
    cfg.wlMM, cfg.dxMM, cfg.dzMM, cfg.focusMM);
end
