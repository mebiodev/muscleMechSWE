% Writes PointLoads.dyn: one *LOAD_NODE_POINT (z direction) per node, each
% driven by its own load curve (LCID = node ID, see CurveDefinitionFileGenerator.m).
% Run this one first: it reads the mesh and creates AllNodes, which
% CurveDefinitionFileGenerator.m and CurveChangeFileGenerator.m use.
% Set kFile to the LS-DYNA mesh deck before running.

kFile    = '3D-DR.k';                 % <-- path to the mesh deck
AllNodes = getElemNodes(kFile);

fout_filename = sprintf('PointLoads.dyn');
foutload = fopen(fout_filename, 'w');
fprintf(foutload, '*LOAD_NODE_POINT \n');
for i = 1:size(AllNodes, 1)

    NodeID = AllNodes(i, 1);
    LCID = AllNodes(i, 1);
    PointLoad = 1;
    fprintf(foutload, '%d, 3, %d, %0.2e, 0 \n', NodeID, LCID, PointLoad);
    % fprintf(foutload, '%d, 2, %d, %0.2e, 0 \n', NodeID, LCID + 2000000, PointLoad);
    
end
fprintf(foutload, '*END');
fclose(foutload);
