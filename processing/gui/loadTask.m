function loadTask(fig, cfg)
    S = guidata(fig);
    d = S.Data(S.tasks(S.iTask,1));
    a = S.tasks(S.iTask,2);
    [tms, xmm] = mapAxes(d, S.cfg);
    mapU = reshape(d.maps(a,:,:), S.cfg.nCols, []);
    ca = prctile(abs(mapU(:)), 99);

    % disarm any brush from the previous map before wiping the axes, so its
    % mode manager does not fire on deleted graphics
    brush(fig, 'off');
    if isfield(S,'hBrush') && ~isempty(S.hBrush) && isvalid(S.hBrush)
        S.hBrush.Enable = 'off';
    end
    S.hBrush = [];

    cla(S.Handle.Axes);
    imagesc(S.Handle.Axes, tms, xmm, mapU);
    set(S.Handle.Axes,'YDir','normal','FontSize',12,'FontWeight','bold');
    xlabel(S.Handle.Axes,'Time (ms)','FontSize',12,'FontWeight','bold');
    ylabel(S.Handle.Axes,'Position (mm)','FontSize',12,'FontWeight','bold');
    if ca > 0, clim(S.Handle.Axes,[-ca ca]); end
    colormap(S.Handle.Axes, jet); colorbar(S.Handle.Axes);
    hold(S.Handle.Axes,'on');

    S.map = mapU; S.tRange = tms; S.xRangemm = xmm(:);
    S.centerPos = xmm(ceil(numel(xmm)/2));
    [S.pos, S.tof] = detectToF(mapU, tms, xmm, S.cfg,  S.RelThresh);
    S.active = true(size(S.pos));
    S.h = struct('ptsActive',gobjects(1),'ptsReject',gobjects(1), ...
                 'fitUp',gobjects(1),'fitDown',gobjects(1));
    S.undo = [];
    guidata(fig, S);
    refreshToFView(fig);
end
