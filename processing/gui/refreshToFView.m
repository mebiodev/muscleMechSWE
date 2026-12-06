function refreshToFView(fig)
% The ONLY function that touches ToF graphics. Redraws the max points, the
% up/down fit lines and the title from state (S.pos, S.tof, S.active), then
% re-arms the brush.
    S  = guidata(fig);
    ax = S.Handle.Axes;

    % --- Clear previous graphics
    delete(S.h.ptsActive(ishandle(S.h.ptsActive)));
    delete(S.h.ptsReject(ishandle(S.h.ptsReject)));
    delete(S.h.fitUp(ishandle(S.h.fitUp)));
    delete(S.h.fitDown(ishandle(S.h.fitDown)));

    % --- Split active points into up / down groups
    isUp = S.pos >= S.centerPos;
    a    = S.active;
    tUp   = S.tof(a &  isUp);   xUp   = S.pos(a &  isUp);
    tDown = S.tof(a & ~isUp);   xDown = S.pos(a & ~isUp);

    % --- Fit each direction
    [vUp,   sUp]   = fitSWV(tUp,   xUp,   S.Robust);
    [vDown, sDown] = fitSWV(tDown, xDown, S.Robust);
    S.vUp = vUp;  S.statsUp = sUp;
    S.vDown = vDown;  S.statsDown = sDown;

    % --- Plot rejected points (greyed, not brushable)
    S.h.ptsReject = plot(ax, S.tof(~a), S.pos(~a), 'o', ...
        'MarkerEdgeColor', [0.6 0.6 0.6], 'MarkerSize', 4, ...
        'HitTest', 'off', 'PickableParts', 'none');

    % --- Plot active points (the brushable series)
    S.h.ptsActive = plot(ax, S.tof(a), S.pos(a), '*k', 'MarkerSize', 6);

    % --- Draw the two fit lines
    S.h.fitUp   = drawFitLine(ax, tUp,   xUp,   vUp);
    S.h.fitDown = drawFitLine(ax, tDown, xDown, vDown);

    % --- Title: trial, probe angle, tilt angle, then velocities and fit quality
    d    = S.Data(S.tasks(S.iTask,1));
    tilt = d.angles(S.tasks(S.iTask,2));

    title(ax, sprintf(['[%d/%d] %s | probe %s deg | tilt %+.0f deg | stretch %s\n' ...
    'SWV(Up) = %.2f m/s (R^2=%.2f, n=%d)   |   SWV(Down) = %.2f m/s (R^2=%.2f, n=%d)'], ...
    S.iTask, size(S.tasks,1), d.name, d.probeAngle, tilt, d.stretch, ...
    vUp, sUp.R2, sUp.n, vDown, sDown.R2, sDown.n), 'FontSize', 12);

    % --- Re-arm the brush on the (new) active-points series
    hBrush = brush(S.h.ptsActive);
    hBrush.Enable = 'on';
    hBrush.Color  = 'w';
    hBrush.ActionPostCallback = @(src, evt) onToFBrush(fig);
    S.hBrush = hBrush;

    guidata(fig, S);
end
