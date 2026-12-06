function ROLNodes = FindROLNodes3D(AllNodes, FP, ROL)
% Selects FE nodes within an axis-aligned 3D box centered on the focus.
% AllNodes: [nodeID, x, y, z]. FP: [0, Fy, Fz].

    x = AllNodes(:,2); y = AllNodes(:,3); z = AllNodes(:,4);

    inBox = abs(x - FP(1)) <= ROL.dx & ...
            abs(y - FP(2)) <= ROL.dy & ...
            abs(z - FP(3)) <= ROL.dz;

    ROLNodes = AllNodes(inBox, :);

    if isempty(ROLNodes)
        error('No nodes found in the 3D ROL -- check ROL size/focus location.')
    end
end
