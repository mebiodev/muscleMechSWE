function stepTask(fig, n)
    commitTask(fig);
    S = guidata(fig);
    S.iTask = min(max(S.iTask + n, 1), size(S.tasks,1));
    guidata(fig, S);
    loadTask(fig);
end
