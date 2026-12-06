function S = pushUndo(S)
% Snapshot the editable state onto the undo stack.
    snap = struct('pos', S.pos, 'tof', S.tof, 'active', S.active);
    if ~isfield(S, 'undo') || isempty(S.undo)
        S.undo = snap;
    else
        S.undo(end+1) = snap;
    end
    MaxDepth = 50;
    if numel(S.undo) > MaxDepth
        S.undo(1) = [];
    end
end
