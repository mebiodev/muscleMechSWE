function onToFUndo(fig)
% Pop the last state off the undo stack.
    S = guidata(fig);
    if ~isfield(S, 'undo') || isempty(S.undo)
        disp('Nothing to undo.');
        return
    end
    snap        = S.undo(end);
    S.undo(end) = [];
    S.pos    = snap.pos;
    S.tof    = snap.tof;
    S.active = snap.active;
    guidata(fig, S);
    refreshToFView(fig);
end
