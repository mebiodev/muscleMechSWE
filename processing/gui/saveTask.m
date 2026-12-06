function saveTask(fig)
    S = guidata(fig);
    commitTask(fig);
    saveStore(S.WV, S.cfg.outputDir);
    msgbox('Results saved.', 'Saved');
end
