function onToFReset(fig)
% Re-run detection from the map, discarding all manual edits.
    S = guidata(fig);
    S = pushUndo(S);                             % reset is itself undoable
    [S.pos, S.tof] = detectToF(S.map, S.tRange, S.xRangemm, S.cfg, S.RelThresh);
    S.active = true(size(S.pos));
    guidata(fig, S);
    refreshToFView(fig);
end
