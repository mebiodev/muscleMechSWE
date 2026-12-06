function commitTask(fig)
    S = guidata(fig);
    d = S.Data(S.tasks(S.iTask,1));
    a = S.tasks(S.iTask,2);
    state = struct('pos',S.pos,'tof',S.tof,'active',S.active);
    res = analyseMap(d, a, S.cfg, state);
    storePut(S.WV, d, a, res);
end
