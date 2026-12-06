function makeLoadsGaussian3D(F, ROINodes, SteeringAngle, SimulationDir)
% Paper: Eq. 10 (Gaussian ARFI excitation).
% Analytic-Gaussian version of makeLoads3D

    if SteeringAngle ~= 0
        error(['Steered Gaussian pushes are not supported: the load files hold ' ...
               'z-direction curves only (steering angle 0 in the paper).']);
    end
    tol = 1e-9;
    onPlane = abs(ROINodes(:,2)) < tol;

    FilePath = fullfile(SimulationDir, 'CurveDefinition.dyn');
    fid = fopen(FilePath, 'r');
    Source = {};
    while ~feof(fid), Source{end+1,1} = fgets(fid); end
    fclose(fid);
    SourceString = strtrim(erase(string(Source), newline));   % ignore trailing spaces / CR

    numWritten = 0; numSkipped = 0;

    for x = 1:size(ROINodes, 1)
        NodeID = ROINodes(x,1);
        LCID = NodeID;

        PointLoad = F(x);

        if onPlane(x)
            PointLoad = PointLoad / 2;
        end

        hz = find(SourceString(:,1) == sprintf('LoadingCurve %d', LCID));
        % hy = find(SourceString(:,1) == sprintf('LoadingCurve %d', LCID + 2000000));
        % if isempty(hz) || isempty(hy)
        if isempty(hz)
            warning('No LoadingCurve for node %d -- skipping.', NodeID);
            numSkipped = numSkipped + 1;
            continue
        end

        if SteeringAngle == 0
            Source(hz+4,1) = {sprintf('0.0,%0.9e \n', -PointLoad)};
            Source(hz+5,1) = {sprintf('0.000189,%0.9e \n', -PointLoad)};
            % Source(hy+4,1) = {sprintf('0.0,%0.2e \n', 0.0)};
            % Source(hy+5,1) = {sprintf('0.000189,%0.2e \n', 0.0)};
        else
            Source(hz+4,1) = {sprintf('0.0, %0.9e \n', -PointLoad*cosd(SteeringAngle))};
            Source(hz+5,1) = {sprintf('0.000189, %0.9e \n', -PointLoad*cosd(SteeringAngle))};
            Source(hy+4,1) = {sprintf('0.0, %0.9e \n', PointLoad*sind(SteeringAngle))};
            Source(hy+5,1) = {sprintf('0.000189, %0.9e \n', PointLoad*sind(SteeringAngle))};
        end
        numWritten = numWritten + 1;
    end

    fprintf('Wrote %d Gaussian point loads, skipped %d (missing curve).\n', numWritten, numSkipped);

    fid = fopen(FilePath, 'w');
    fprintf(fid, '%s', Source{:,1});
    fclose(fid);
end
