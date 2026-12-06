function clickToAdd(fig)
    S  = guidata(fig);
    ax = S.Handle.Axes;
    cp = get(ax, 'CurrentPoint');
    t  = cp(1,1);                                % ms
    x  = cp(1,2);                                % mm
    xl = xlim(ax);  yl = ylim(ax);
    if t < xl(1) || t > xl(2) || x < yl(1) || x > yl(2)
        disarm(fig);
        return
    end
    S = pushUndo(S);
    S.pos    = [S.pos;    x];
    S.tof    = [S.tof;    t];
    S.active = [S.active; true];
    guidata(fig, S);
    disarm(fig);
    refreshToFView(fig);                         % re-arms the brush
end
