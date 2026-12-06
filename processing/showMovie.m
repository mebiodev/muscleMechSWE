function showMovie(d, cfg, FrameNumber, mp4Name)
% Play the shear wave movie for one push frame (visualization only). Each page is
% contrast-enhanced and sharpened before display; pass mp4Name to also save it.

    VpixelFilt = d.vpixel;
    Depth = size(VpixelFilt,1);
    Width = size(VpixelFilt,2);
    NoPages = size(VpixelFilt,4);
    
    loopfps = 10;
    
    axisChannel = (1:Width) * cfg.pdeltaX;
    axisDepth   = (1:Depth) * cfg.pdeltaZ + cfg.startDepth;
    
    % SWIfigHandle = figure('Name','ShearWaveVisualization','NumberTitle','off','Visible','on');

%     SWIfigHandle = figure('Name','ShearWaveVisualization','NumberTitle','off','Visible','off');
% movegui(SWIfigHandle);
% set(SWIfigHandle,'Visible','on');

    SWIfigHandle = figure('Name','ShearWaveVisualization','NumberTitle','off', ...
    'Visible','on','HandleVisibility','on');

    SWIHandle = imagesc(axisChannel, axisDepth, zeros(Depth, Width));
    title(['Shear Wave Visualization - ', d.name],'FontSize',14,'Fontweight','bold');
    xlabel('Wavelength','FontSize',12,'Fontweight','bold');
    ylabel('Wavelength','FontSize',12,'Fontweight','bold');
    set(gca, 'FontSize',12, 'Fontweight','bold');
    axis tight equal
    colormap('gray')
    
    writeVid = nargin >= 4 && ~isempty(mp4Name);
    if writeVid
        outputVideo = VideoWriter(mp4Name, 'MPEG-4');
        outputVideo.FrameRate = loopfps;
        open(outputVideo);
    end
    
    while isvalid(SWIfigHandle)
    
        for i = 1:NoPages
    
            % Stop immediately if user closed the figure
            if ~isvalid(SWIfigHandle)
                return;
            end
    
            rawFrame       = VpixelFilt(:,:,FrameNumber,i);
            frame_norm     = mat2gray(rawFrame);
            frame_contrast = imadjust(frame_norm);
            frame_sharp    = imsharpen(frame_contrast, ...
                'Radius',1,'Amount',1);
    
            set(SWIHandle,'CData',frame_sharp);
            drawnow;
    
            pause(1/loopfps);
        end
    
    end
    
    if writeVid
        close(outputVideo);
        fprintf('Video saved: %s\n', mp4Name);
    end

    % delete(SWIfigHandle);
end
