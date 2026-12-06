function onToFBrush(fig)
% Brush callback: deactivate the selected max points. Points are flagged
% inactive rather than deleted, so Reset restores them and Undo works.
    S = guidata(fig);
    brushed = get(S.h.ptsActive, 'BrushData');
    if isempty(brushed) || ~any(brushed)
        return                                   % nothing selected
    end
    activeIdx = find(S.active);                  % plotted order -> state index
    if numel(brushed) ~= numel(activeIdx)
        warning('BrushData length (%d) does not match active point count (%d).', ...
                numel(brushed), numel(activeIdx));
        return
    end
    S = pushUndo(S);                             % snapshot before mutating
    S.active(activeIdx(logical(brushed))) = false;
    guidata(fig, S);
    refreshToFView(fig);
end
