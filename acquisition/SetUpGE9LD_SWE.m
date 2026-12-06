% SetUpGE9LD_SWE.m
%   Verasonics Vantage sequence for shear wave elastography with a GE 9L-D
%   linear array. This is the sequence used to acquire the in vivo data in
%   the paper:
%     - point ARFI push: full aperture (192 elements), 1000 cycles
%       (~192 us at 5.2 MHz), 35 V, focus 55 wavelengths (~16.3 mm);
%     - tracking: flat plane waves, 25 V, 10 kHz, 50 frames (5 ms);
%     - 4 push-track repetitions per trial.
%   processIQ saves Results/TrialN.mat with IQData (depth x lateral x
%   pushes x frames) on a 0.5-wavelength grid from 20 to 90 wavelengths
%   depth (140 x 299 pixels). Results/ is created if missing, and N is
%   one more than the highest existing trial number.
%
%   If you change P.startDepth, PData(2).PDelta or FocalPointDepth, set
%   cfg.startDepth, cfg.pdeltaX/pdeltaZ and cfg.focus in
%   config/default_config.m to match (or give the focus per trial in the
%   trial list).
%
%   The line-push mode (steered line excitations) is kept as an option;
%   it was not used in the paper.
%
%   Requires the Verasonics Vantage software (used with 4.9.2; not
%   included).
%
%   Adapted from the Verasonics example
%   Specialty_Applications/RadiationForce_ShearWaveVisualization/SetUpL7_4ShearWaveImaging.m,
%   distributed under the Verasonics Permissive License (full text at the
%   end of this header).
%
% Notice:
%   This script is intended for imaging the wave propagation after point and line US
%   excitations. Developers make no claims as to the functionality or intended application of this 
%   program and the user assumes all responsibility for its use.
%
% -------------------------------------------------------------------------
% Verasonics Permissive License
%
% Copyright (c) 2013 - 2023 Verasonics, Inc.
%
% Permission is hereby granted, free of charge, to any person obtaining a copy
% of this software (the "Software"), to deal
% in the Software without restriction, including without limitation the rights
% to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
% copies of the Software, and to permit persons to whom the Software is
% furnished to do so, subject to the following conditions:
%
% The above copyright notice and this permission notice shall be included in all
% copies or substantial portions of the Software.
%
% For the avoidance of doubt, Verasonics documentation that is associated with the
% Software is not covered by this license.
%
% THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
% IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
% FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
% AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
% LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
% OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
% SOFTWARE.
% -------------------------------------------------------------------------

clear all; clc;
% Run from your Vantage software folder (after activate).
%% Global System Objects (Non-Sequence Objects)

filename = ('SWE_GE9LD');

% Define Preset Script Parameters
naPoint  = 50;  % na = number of SW detect acquisitions after point excitation.
naLine = 50;  % na = number of SW detect acquisitions after Line excitation.
PushRep   = 4;   % number of push repetition (1 or Even number)
nSteer=6;  % number of steering angles for line excitations (-25:10:25)
SteeringAngle=(-25:10:25)*pi/180;
BmodeFrames = 20;

pushCycle  = 1000;
maxVoltage = 35;

FocalPointDepth = 55;   % push focus, wavelengths (55 = ~16.3 mm)

P.startDepth = 20;  % Acquisition depth in wavelengths (20-90 used for the paper's in vivo data)
P.endDepth = 90;    % This should preferably be a multiple of 128 samples.

% Define Global Resource Parameters
Resource.Parameters.numTransmit = 256;  % number of transmit channels.
Resource.Parameters.numRcvChannels = 256;   % number of receive channels.
Resource.Parameters.speedOfSound = 1540;    % set speed of sound in m/sec 
Resource.Parameters.speedCorrectionFactor=1;
%Resource.Parameters.attenuation=0; % media attenuation in -dB (deflt=0dB)
Resource.Parameters.verbose = 0;    
% 0: Error messages
% 1: Error and warning messages.
% 2: Error, warning, and status messages
% 3. Error, warning, status, and debug status messages
Resource.Parameters.initializeOnly = 0; 
% when =1, causes the software to exit after initialization
Resource.Parameters.simulateMode = 0; 
% 1: forces simulate mode, even if hardware is present.
% 2: stops sequence and processes RcvData continuously.
% Resource.Parameters.waitForProcessing = 1;

SysConfig = hwConfigCheck(1); 

% Specify Trans structure array.
Trans.name = 'GE9LD';
Trans.units = 'mm';
Trans = computeTrans(Trans);  
Trans.maxHighVoltage = maxVoltage;  % set maximum high voltage limit for pulser supply.

% Specify PData(1) structure array for Bmode Imaging
PData(1).Coord = 'rectangular';
PData(1).PDelta = [Trans.spacing,0,0.5];
PData(1).Size(1) = ceil((P.endDepth-P.startDepth)/PData(1).PDelta(3)); 
PData(1).Size(2) = ceil((Trans.numelements*Trans.spacing)/PData(1).PDelta(1));
PData(1).Size(3) = 1; % single image page
PData(1).Origin = [-Trans.spacing*(Trans.numelements-1)/2,0,P.startDepth]; % x,y,z of upper lft crnr.

% Specify PData(2) structure array for Shearwave
PData(2) = PData(1);
PData(2).PDelta = [0.5,0,0.5];   % shear wave IQ grid, wavelengths (0.5 used for the paper)
PData(2).Size(1) = ceil((P.endDepth-P.startDepth)/PData(2).PDelta(3)); 
PData(2).Size(2) = ceil((Trans.numelements*Trans.spacing)/PData(2).PDelta(1));

% RcvBuffer for all raw data (Bmode)
Resource.RcvBuffer(1).datatype = 'int16';
Resource.RcvBuffer(1).rowsPerFrame = 4096;
Resource.RcvBuffer(1).colsPerFrame = 256;
Resource.RcvBuffer(1).numFrames = BmodeFrames;

% RcvBuffer for all raw data (SWI) Point excitation
Resource.RcvBuffer(2).datatype = 'int16';
Resource.RcvBuffer(2).rowsPerFrame = naPoint*4096;
Resource.RcvBuffer(2).colsPerFrame = 256;
Resource.RcvBuffer(2).numFrames = PushRep;

% RcvBuffer for all raw data (SWI) Line excitation
Resource.RcvBuffer(3).datatype = 'int16';
Resource.RcvBuffer(3).rowsPerFrame = naLine*4096;
Resource.RcvBuffer(3).colsPerFrame = 256;
Resource.RcvBuffer(3).numFrames = PushRep*nSteer;

% InterBuffer for Bmode (not required)
Resource.InterBuffer(1).numFrames = 1;

PointPushInterBufferTrack=1;

% InterBuffer for IQ data reconstruction after point excitation
for i=PointPushInterBufferTrack+1:PointPushInterBufferTrack+PushRep
    Resource.InterBuffer(i).numFrames = 1;
    Resource.InterBuffer(i).pagesPerFrame = naPoint;
end

LinePushInterBufferTrack=i;

% InterBuffer for IQ data reconstruction after point excitation
for i=LinePushInterBufferTrack+1:LinePushInterBufferTrack+PushRep*nSteer
    Resource.InterBuffer(i).numFrames = 1;
    Resource.InterBuffer(i).pagesPerFrame = naLine;
end

% ImageBuffer for reference Bmode image
Resource.ImageBuffer(1).datatype = 'double';
Resource.ImageBuffer(1).numFrames = BmodeFrames;

% DisplayWindow (Bmode)
Resource.DisplayWindow(1).Type = 'Matlab';
Resource.DisplayWindow(1).Title = filename;
Resource.DisplayWindow(1).pdelta = 0.35;
ScrnSize = get(0,'ScreenSize');
DwWidth = ceil(PData(1).Size(2)*PData(1).PDelta(1)/Resource.DisplayWindow(1).pdelta);
DwHeight = ceil(PData(1).Size(1)*PData(1).PDelta(3)/Resource.DisplayWindow(1).pdelta);
Resource.DisplayWindow(1).Position = [250,(ScrnSize(4)-(DwHeight+150))/2, ...
    DwWidth, DwHeight];  % lower left corner position
Resource.DisplayWindow(1).ReferencePt = [PData(1).Origin(1),0,PData(1).Origin(3)]; % 2D imaging is in the X,Z plane
Resource.DisplayWindow(1).Colormap = gray(256);
Resource.DisplayWindow(1).numFrames = BmodeFrames;

%% Sequence Objects

% Transmit waveform structure (Flash mode)
TW(1).type = 'parametric';
TW(1).Parameters = [Trans.frequency,0.67,2,1];

% Transmit waveform structure (Push mode)
TW(2).type = 'parametric';
TW(2).Parameters = [Trans.frequency,1,pushCycle*2,1];

% Set initial voltage for profile 1 and profile 5
TPC(1).hv=25;
TPC(5).hv=35;

% Set TPC profile 5 high voltage limit.
TPC(5).maxHighVoltage = Trans.maxHighVoltage;

% Specify TX structure array.
TX = repmat(struct('waveform', 1, ...
    'focus', 0.0, ...
    'Steer', [0,0], ...
    'Origin', [0.0,0.0,0.0], ...
    'Apod', ones(1,Trans.numelements), ...
    'Delay', zeros(1,Trans.numelements)), 1, 3+1+3*nSteer);

% - TX(2) and TX(3): +/-3 deg steered plane waves (defined, not used by any event)
TX(2).Steer = [-3*pi/180,0];
TX(3).Steer = [+3*pi/180,0];

% - Set event specific TX attributes for push.
TX(4).waveform = 2;
TX(4).focus = FocalPointDepth; 
TX(4).Steer = [0,0];
TX(4).pushElements = 192;
TX(4).Apod = zeros(1,Trans.numelements);
TX(4).Apod(96-TX(4).pushElements/2 +1 : 96+TX(4).pushElements/2) = 1; 
TX(4).Delay = computeTXDelays(TX(4));
TX(4).TXPD = computeTXPD(TX(4), PData(2));

n=5;

for i=1:nSteer

    TX(n).waveform = 2;
    TX(n).focus = FocalPointDepth-5;
    TX(n).Steer = [SteeringAngle(i),0];
    TX(n).pushElements = 30;
    TX(n).Apod = zeros(1,Trans.numelements);
    TX(n).Apod(96-TX(n).pushElements/2 +1 : 96+TX(n).pushElements/2) = 1;
    TX(n).Delay = computeTXDelays(TX(n));
    TX(n).TXPD = computeTXPD(TX(n), PData(2));
    n=n+1;

    TX(n).waveform = 2;
    TX(n).focus = FocalPointDepth;
    TX(n).Steer = [SteeringAngle(i),0];
    TX(n).pushElements = 30;
    TX(n).Apod = zeros(1,Trans.numelements);
    TX(n).Apod(96-TX(n).pushElements/2 +1 : 96+TX(n).pushElements/2) = 1;
    TX(n).Delay = computeTXDelays(TX(n));
    TX(n).TXPD = computeTXPD(TX(n), PData(2));
    n=n+1;

    TX(n).waveform = 2;
    TX(n).focus = FocalPointDepth+5;
    TX(n).Steer = [SteeringAngle(i),0];
    TX(n).pushElements = 30;
    TX(n).Apod = zeros(1,Trans.numelements);
    TX(n).Apod(96-TX(n).pushElements/2 +1 : 96+TX(n).pushElements/2) = 1; 
    TX(n).Delay = computeTXDelays(TX(n));
    TX(n).TXPD = computeTXPD(TX(n), PData(2));
    n=n+1;
end

%  Receive structure arrays.

% -- Compute the maximum receive path length, using the law of cosines.
maxAcqLength = ceil(sqrt(P.endDepth^2 + ((Trans.numelements)*Trans.spacing)^2));
wlsPer128 = 128/(4*2); % wavelengths in 128 samples for 4 samplesPerWave

Receive = repmat(struct('Apod', ones(1,Trans.numelements), ...
    'startDepth', P.startDepth, ...
    'endDepth', P.startDepth + wlsPer128*ceil(maxAcqLength/wlsPer128), ...
    'TGC', 1, ...
    'bufnum', 1, ...
    'framenum', 1, ...
    'acqNum', 1, ...
    'sampleMode', 'NS200BW', ...
    'mode', 0), 1, BmodeFrames+naPoint*PushRep+naLine*PushRep*nSteer);

% -- Receive for regular flash imaging
for i = 1:BmodeFrames
    Receive(i).framenum = i;
end

% -- Receive for SWI Point excitation
PointPushReceiveTrack = i; 

for j = 1:PushRep
    for k = 1:naPoint
        i=i+1;
        Receive(i).bufnum = 2;
        Receive(i).framenum = j;
        Receive(i).acqNum = k;
    end
end

% -- Receive for SWI Line excitation
LinePushReceiveTrack = i; 

for j = 1:PushRep*nSteer
    for k = 1:naLine
        i=i+1;
        Receive(i).bufnum = 3;
        Receive(i).framenum = j;
        Receive(i).acqNum = k;
    end
end

% Specify TGC Waveform structure.
TGC.CntrlPts = [500,590,650,710,770,800,850,950];
TGC.rangeMax = P.endDepth;
TGC.Waveform = computeTGCWaveform(TGC);

% -- Recon and Recon Info structure for Bmode imaging
Recon = repmat(struct('senscutoff', 0.6, ...
    'pdatanum', 1, ...
    'rcvBufFrame',-1, ...
    'IntBufDest', [2,1], ...
    'ImgBufDest', [0,0], ...
    'RINums',1),1,1);

Recon(1).IntBufDest = [1,1];
Recon(1).ImgBufDest = [1,-1];
Recon(1).RINums = 1;

PointPushReconTrack= 1; 

ReconInfo(1) = struct('mode','replaceIntensity', ...  % intensity output.
    'txnum',1, ...
    'rcvnum',1, ...
    'regionnum',1, ...
    'pagenum',1);

PointPushReconInfoTrack=1;

% -- Recon and Recon Info structure for SWI Point excitation
Recon(PointPushReconTrack+1:PointPushReconTrack+PushRep) = repmat(struct('senscutoff', 0.6, ...
    'pdatanum', 1, ...
    'rcvBufFrame',-1, ...
    'IntBufDest', [2,1], ...
    'ImgBufDest', [0,0], ...
    'RINums',1),1,PushRep);

for j=1:PushRep
    i=j+PointPushReconTrack;
    Recon(i).pdatanum = 2;
    Recon(i).IntBufDest = [i,1];
    Recon(i).ImgBufDest = [0,0];
    Recon(i).RINums = PointPushReconInfoTrack+1+naPoint*(j-1):PointPushReconInfoTrack+naPoint+naPoint*(j-1);
end

LinePushReconTrack = i; 

ReconInfo(PointPushReconInfoTrack+1:PointPushReconInfoTrack+PushRep*naPoint) = repmat(struct('mode', 'replaceIQ', ... % IQ output
    'txnum', 1, ...
    'rcvnum', 1, ...
    'regionnum',1, ...
    'pagenum', 1), 1, PushRep*naPoint);

for j=1:PushRep
    for k = 1:naPoint 
        i=naPoint*(j-1)+k+PointPushReconInfoTrack;
        ReconInfo(i).txnum = 1;
        ReconInfo(i).rcvnum = naPoint*(j-1)+k+PointPushReceiveTrack;
        ReconInfo(i).pagenum = k;
    end
end

LinePushReconInfoTrack=i;

% -- Recon and Recon Info structure for SWI Line excitation
Recon(LinePushReconTrack+1:LinePushReconTrack+PushRep*nSteer) = repmat(struct('senscutoff', 0.6, ...
    'pdatanum', 1, ...
    'rcvBufFrame',-1, ...
    'IntBufDest', [2,1], ...
    'ImgBufDest', [0,0], ...
    'RINums',1),1,PushRep*nSteer);

for j=1:nSteer
    for k=1:PushRep
        i=k+PushRep*(j-1)+LinePushReconTrack;
        Recon(i).pdatanum = 2;
        Recon(i).IntBufDest = [i,1];
        Recon(i).ImgBufDest = [0,0];
        Recon(i).RINums = LinePushReconInfoTrack+1+naLine*(k-1)+naLine*PushRep*(j-1):LinePushReconInfoTrack+naLine+naLine*(k-1)+naLine*PushRep*(j-1);
    end
end

ReconInfo(LinePushReconInfoTrack+1:LinePushReconInfoTrack+nSteer*PushRep*naLine) = repmat(struct('mode', 'replaceIQ', ... 
    'txnum', 1, ...
    'rcvnum', 1, ...
    'regionnum',1, ...
    'pagenum', 1), 1, nSteer*PushRep*naLine);

for j=1:nSteer
    for k=1:PushRep
        for m = 1:naLine  % For each row in the column
            i=naLine*PushRep*(j-1)+naLine*(k-1)+m+LinePushReconInfoTrack;
            ReconInfo(i).txnum = 1;
            ReconInfo(i).rcvnum = naLine*PushRep*(j-1)+naLine*(k-1)+m+LinePushReceiveTrack;
            ReconInfo(i).pagenum = m;
        end
    end
end

% Specify Process structure array. (1) is used for B-mode imaging
persistLevel = 20;
Process(1).classname = 'Image';
Process(1).method = 'imageDisplay';
Process(1).Parameters = {'imgbufnum',1,...   % number of buffer to process.
    'framenum',-1,...   % (-1 => lastFrame)
    'pdatanum',1,...    % number of PData structure to use
    'pgain',1.0,...            % pgain is image processing gain
    'reject',2,...      % reject level
    'persistMethod','simple',...
    'persistLevel',persistLevel,...
    'interpMethod','4pt',...
    'grainRemoval','none',...
    'processMethod','none',...
    'averageMethod','none',...
    'compressMethod','power',...
    'compressFactor',40,...
    'display',1,...      % display image after processing
    'displayWindow',1};

% external function for UI control
Process(2).classname = 'External';
Process(2).method = 'UIControl';
Process(2).Parameters = {'srcbuffer','none'};

% external function for ROI Correction
Process(3).classname = 'External';
Process(3).method = 'ShowFocus';
Process(3).Parameters = {'srcbuffer','none'};

i=3;
PointPushProcessTrack=i;

for j=PointPushInterBufferTrack+1:PointPushInterBufferTrack+PushRep
    i=i+1;
    Process(i).classname = 'External';
    Process(i).method = 'processIQ';
    Process(i).Parameters = {'srcbuffer','inter',... % name of buffer to process.
        'srcbufnum',j,...
        'srcframenum',1,...
        'dstbuffer','none'};
end

LinePushProcessTrack=i;

for j=LinePushInterBufferTrack+1:LinePushInterBufferTrack+PushRep*nSteer
        i=i+1;
        Process(i).classname = 'External';
        Process(i).method = 'processIQ';
        Process(i).Parameters = {'srcbuffer','inter',... % name of buffer to process.
            'srcbufnum',j,...
            'srcframenum',1,...
            'dstbuffer','none'};
end

% Define SeqControl 
% - Change to Profile 1 (low power)
SeqControl(1).command = 'setTPCProfile';
SeqControl(1).condition = 'immediate';
SeqControl(1).argument = 1;
% - Change to Profile 5 (high power)
SeqControl(2).command = 'setTPCProfile';
SeqControl(2).condition = 'immediate';
SeqControl(2).argument = 5;
% - Noop to allow time for charging external cap.
SeqControl(3).command = 'noop';
SeqControl(3).argument = 500000; % wait 100 msec.
% - time between regular flash imaging
SeqControl(4).command = 'timeToNextAcq';
SeqControl(4).argument = 10000;  % 10 ms
%SeqControl(4).argument = 36000;  % 1 ms
% - time between push and detect acquisitions
SeqControl(5).command = 'timeToNextAcq';
SeqControl(5).argument = 500; % 500usec
afterpush = 5;
% - time between detect acquisitions
SeqControl(6).command = 'timeToNextAcq';
SeqControl(6).argument = 100; % 100usec
PRF=6;
% - time between frames
SeqControl(7).command = 'timeToNextEB';    % set time between extended bursts
SeqControl(7).argument = 200000; % 200000usec = 200msec (~ 5 fps)
TTNEB=7;
% - Return to Matlab
SeqControl(8).command = 'returnToMatlab';
% - Trigger out
SeqControl(9).command = 'triggerOut';
% - time between pushes
SeqControl(10).command = 'timeToNextAcq';
SeqControl(10).argument = 200; % 400usec
pushpush = 10;
% - sync
SeqControl(11).command = 'sync';

nsc = length(SeqControl)+1;

% Specify Event structure arrays.
n = 1;

Event(n).info = 'ext func for UI control';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 2;
Event(n).seqControl = 0;
n = n+1;

% Regular flash imaging starts from event(nStartFlash)
nStartFlash = n;

% Switch to TPC profile 1 (low power) for flash imaging
Event(n).info = 'Switch to profile 1.';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 1;
n = n+1;

nStartAcqFlash = n;

for i = 1:BmodeFrames

    Event(n).info = 'Full aperture.';
    Event(n).tx = 1;
    Event(n).rcv = i;
    Event(n).recon = 0;
    Event(n).process = 0;
    Event(n).seqControl = [4,nsc];
    SeqControl(nsc).command = 'transferToHost';
    nsc = nsc + 1;
    n = n+1;

    Event(n).info = 'recon and process';
    Event(n).tx = 0;
    Event(n).rcv = 0;
    Event(n).recon = 1;
    Event(n).process = 1;
    Event(n).seqControl = 8;
    n = n+1;
    
    Event(n).info = 'External function for visualizing focal points';
    Event(n).tx = 0;
    Event(n).rcv = 0;
    Event(n).recon = 0;
    Event(n).process = 3;
    Event(n).seqControl = 8;
    n = n+1;
end

Event(n).info = 'Jump back';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = nsc;
SeqControl(nsc).command = 'jump';
SeqControl(nsc).argument = nStartAcqFlash;

n = n+1;
nsc = nsc+1;

%% Start of the process for generation and imaging of the Point push

nStartPush = n; % Shear Wave Imaging starts from event(nStartPush)

Event(n).info = 'Switch to profile 5.';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 2;
n = n+1;

Event(n).info = 'noop for charging ext. cap.';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 3;
n = n+1;

nStartAcqPush = n;

Event(n).info = 'trigger out';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 9;
n = n+1;
    
for j = 1:PushRep

    Event(n).info = 'Push transmit';
    Event(n).tx = 4;
    Event(n).rcv = 0;
    Event(n).recon = 0;
    Event(n).process = 0;
    Event(n).seqControl = [afterpush];
    n = n+1;

    for k = 1:naPoint
        Event(n).info = 'Acquire data';
        Event(n).tx = 1;
        Event(n).rcv = naPoint*(j-1)+k+PointPushReceiveTrack;
        Event(n).recon = 0;
        Event(n).process = 0;
        Event(n).seqControl = PRF;
        n = n+1;
    end

    Event(n-1).seqControl = 0; % do not want a TTNA here, since the next transmit is a EB

    Event(n).info = 'transfer data to Host';
    Event(n).tx = 0;
    Event(n).rcv = 0;
    Event(n).recon = 0;
    Event(n).process = 0;
    Event(n).seqControl = nsc;
    SeqControl(nsc).command = 'transferToHost'; % transfer frame to host buffer
    nsc = nsc+1;
    n = n+1;

    Event(n).info = 'recon for SW mode';
    Event(n).tx = 0;
    Event(n).rcv = 0;
    Event(n).recon =j+PointPushReconTrack;
    Event(n).process = 0;
    Event(n).seqControl = 0;
    n = n+1;

    Event(n).info = 'sync';
    Event(n).tx = 0;
    Event(n).rcv = 0;
    Event(n).recon = 0;
    Event(n).process = 0;
    Event(n).seqControl = 11;
    n = n+1;
end

for i = PointPushProcessTrack+1:PointPushProcessTrack+PushRep
        Event(n).info = 'ext func to set up IQ ';
        Event(n).tx = 0;
        Event(n).rcv = 0;
        Event(n).recon = 0;
        Event(n).process = i;
        Event(n).seqControl = 8;
        n = n+1;
end

Event(n).info = 'Jump back';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = nsc;
SeqControl(nsc).command = 'jump';
SeqControl(nsc).argument = nStartAcqFlash;

n = n+1;
nsc = nsc+1;

%% Start the process of shear wave generation and imaging for the Line pushes

nStartPushLine = n; % Shear Wave Imaging starts from event(nStartPush)

Event(n).info = 'Switch to profile 5.';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 2;
n = n+1;

Event(n).info = 'noop for charging ext. cap.';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 3;
n = n+1;

nStartAcqPushLine = n;

Event(n).info = 'trigger out';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = 9;
n = n+1;
 
for j = 1:nSteer
    for p=1:PushRep
    
            Event(n).info = 'Push transmit';
            Event(n).tx = 3*(j-1)+5;
            Event(n).rcv = 0;
            Event(n).recon = 0;
            Event(n).process = 0;
            Event(n).seqControl = [pushpush];
            n = n+1;
            
            Event(n).info = 'Push transmit';
            Event(n).tx = 3*(j-1)+6;
            Event(n).rcv = 0;
            Event(n).recon = 0;
            Event(n).process = 0;
            Event(n).seqControl = [pushpush];
            n = n+1;
        
            Event(n).info = 'Push transmit';
            Event(n).tx = 3*(j-1)+7;
            Event(n).rcv = 0;
            Event(n).recon = 0;
            Event(n).process = 0;
            Event(n).seqControl = [afterpush];
            n = n+1;
    
        for k = 1:naLine
            Event(n).info = 'Acquire data';
            Event(n).tx = 1;
            Event(n).rcv = naLine*PushRep*(j-1)+naLine*(p-1)+k+LinePushReceiveTrack;
            Event(n).recon = 0;
            Event(n).process = 0;
            Event(n).seqControl = PRF;
            n = n+1;
        end
    
        Event(n-1).seqControl = 0; % do not want a TTNA here, since the next transmit is a EB
    
        Event(n).info = 'transfer data to Host';
        Event(n).tx = 0;
        Event(n).rcv = 0;
        Event(n).recon = 0;
        Event(n).process = 0;
        Event(n).seqControl = nsc;
        SeqControl(nsc).command = 'transferToHost'; % transfer frame to host buffer
        nsc = nsc+1;
        n = n+1;
    
        Event(n).info = 'recon for SW mode';
        Event(n).tx = 0;
        Event(n).rcv = 0;
        Event(n).recon =PushRep*(j-1)+p+LinePushReconTrack;
        Event(n).process = 0;
        Event(n).seqControl = 0;
        n = n+1;
    
        Event(n).info = 'sync';
        Event(n).tx = 0;
        Event(n).rcv = 0;
        Event(n).recon = 0;
        Event(n).process = 0;
        Event(n).seqControl = 11;
        n = n+1;
    end
end

for i = LinePushProcessTrack+1:LinePushProcessTrack+PushRep*nSteer
        Event(n).info = 'ext func to set up IQ ';
        Event(n).tx = 0;
        Event(n).rcv = 0;
        Event(n).recon = 0;
        Event(n).process = i;
        Event(n).seqControl = 8;
        n = n+1;
end

Event(n).info = 'Jump back';
Event(n).tx = 0;
Event(n).rcv = 0;
Event(n).recon = 0;
Event(n).process = 0;
Event(n).seqControl = nsc;
SeqControl(nsc).command = 'jump';
SeqControl(nsc).argument = nStartAcqFlash;

%% User specified UI Control Elements
import vsv.seq.uicontrol.VsSliderControl;
import vsv.seq.uicontrol.VsButtonControl;

%    Define UIPos, which contains the default GUI positions - three columns of 10 controls. The x,y
%    locations increment up columns, with each column being a separate page. The origin
%    specified by UIPos is the lower left corner of a virtual box that encloses the control.
UIPos = zeros(10,2,3);
UIPos(:,1,1) = 0.0625;
UIPos(:,1,2) = 0.375;
UIPos(:,1,3) = 0.6875;
UIPos(:,2,1) = 0.0:0.1:0.9;
UIPos(:,2,2) = 0.0:0.1:0.9;
UIPos(:,2,3) = 0.0:0.1:0.9;

% Define slider group offsets and sizes. All units are normalized.
SG = struct('TO',[0.0,0.0975],...   % title offset
    'TS',[0.25,0.025],...   % title size
    'TF',0.8,...            % title font size
    'SO',[0.0,0.06],...     % slider offset
    'SS',[0.25,0.031],...   % slider size
    'EO',[0.075,0.031],...   % edit box offset
    'ES',[0.11,0.031]);     % edit box size

% - Sensitivity Cutoff
UI(1).Control = VsSliderControl('LocationCode','UserB7','Label','Sens. Cutoff',...
    'SliderMinMaxVal',[0,1.0,Recon(1).senscutoff],...
    'SliderStep',[0.025,0.1],'ValueFormat','%1.3f', ...
    'Callback', @SensCutoffCallback );

% - Range Change
MinMaxVal = [64,300,P.endDepth]; % default unit is wavelength
AxesUnit = 'wls';
if isfield(Resource.DisplayWindow(1),'AxesUnits')&&~isempty(Resource.DisplayWindow(1).AxesUnits)
    if strcmp(Resource.DisplayWindow(1).AxesUnits,'mm')
        AxesUnit = 'mm';
        MinMaxVal = MinMaxVal * (Resource.Parameters.speedOfSound/1000/Trans.frequency);
    end
end

UI(2).Control = VsSliderControl('LocationCode','UserA1','Label',['Range (',AxesUnit,')'],...
    'SliderMinMaxVal',MinMaxVal,'SliderStep',[0.1,0.2],'ValueFormat','%3.0f', ...
    'Callback', @RangeChangeCallback);

% SWI switch button
UI(3).Control  = VsButtonControl( 'LocationCode',   'UserB6', 'Label','Point Push on');

% SWI switch button
UI(4).Control  = VsButtonControl( 'LocationCode',   'UserB5', 'Label','Line Push on');

% Title text
UI(5).Control = {'Style','text',...
    'String','Shear Wave Elastography',...
    'Units','normalized',...
    'Position',[-0.24, 0.95,1.5,0.04],...
    'FontUnits','normalized',...
    'FontSize',0.8,...
    'FontWeight','bold'};

EF(1).Function = vsv.seq.function.ExFunctionDef('UIControl', @UIControl);
EF(2).Function = vsv.seq.function.ExFunctionDef('ShowFocus', @ShowFocus);
EF(3).Function = vsv.seq.function.ExFunctionDef('processIQ', @processIQ);

% Save all the structures to a .mat file.
save(fullfile(getenv('VERASONICS_VPF_ROOT'),'MatFiles',filename));

% Uncomment the following line to automatically run VSX every time you run
% this SetUp script (note that if VSX finds the variable 'filename' in the
% Matlab workspace, it will load and run that file instead of prompting the
% user for the file to be used):

VSX

return

%% Callback routines used by UIControls (UI) ****

function SensCutoffCallback(~,~,UIValue)
    ReconL = evalin('base', 'Recon');
    for i = 1:size(ReconL,2)
        ReconL(i).senscutoff = UIValue;
    end
    assignin('base','Recon',ReconL);
    Control = evalin('base','Control');
    Control.Command = 'update&Run';
    Control.Parameters = {'Recon'};
    assignin('base','Control', Control);
end

function RangeChangeCallback(~,~,UIValue)

    P = evalin('base','P');
    P.endDepth = UIValue;
    assignin('base','P',P);
    evalin('base','PData(1).Size(1) = ceil((P.endDepth-P.startDepth)/PData(1).PDelta(3));');
    evalin('base','PData(1).Region = computeRegions(PData(1));');
    evalin('base','Resource.DisplayWindow(1).Position(4) = ceil(PData(1).Size(1)*PData(1).PDelta(3)/Resource.DisplayWindow(1).pdelta);');
    Receive = evalin('base', 'Receive');
    Trans = evalin('base', 'Trans');
    maxAcqLength = ceil(sqrt(P.endDepth^2 + ((Trans.numelements-1)*Trans.spacing)^2));
    for i = 1:size(Receive,2)
        Receive(i).endDepth = maxAcqLength;
    end
    assignin('base','Receive',Receive);
    evalin('base','TGC.rangeMax = P.endDepth;');
    evalin('base','TGC.Waveform = computeTGCWaveform(TGC);');
    Control = evalin('base','Control');
    Control.Command = 'update&Run';
    Control.Parameters = {'PData','InterBuffer','ImageBuffer','DisplayWindow','Receive','TGC','Recon'};
    assignin('base','Control', Control);
    assignin('base', 'action', 'displayChange');
end

%% Callback routines used by External function definition (EF) ****

function UIControl(varargin)

    UI = evalin('base','UI');

    hv2Handle(1) = findobj('String','High Voltage P5');
    hv2Handle(2) = findobj('tag','hv2Sldr');
    hv2Handle(3) = findobj('tag','hv2Value');
    hv2Handle(4) = findobj('tag','hv2Actual');
    set(hv2Handle,'Visible','off');

    UIHandle(1) = findobj('String','CineLoop');
    UIHandle(2) = findobj('tag','CLSlider');
    UIHandle(3) = findobj('tag','CLValue');
    UIHandle(4) = findobj('tag','cineSave');
    UIHandle(5) = findobj('tag','Simulation');
    UIHandle(6) = findobj('tag','RcvLoop');
    UIHandle(7) = findobj('tag','preSetTxt');
    UIHandle(8) = findobj('tag','preSetLoad');
    UIHandle(9) = findobj('tag','preSetSave');
    UIHandle(10) = findobj('tag','toolsTxt');
    UIHandle(11) = findobj('tag','toolsMenu');
    UIHandle(12) = findobj('String','Front End');
    UIHandle(13) = findobj('String','Processing');
    UIHandle(14) = findobj('String','Display');
    set(UIHandle,'Visible','off');

    set(UI(3).handle,'Callback',@PointPushOn);
    set(UI(3).handle,'Visible','on');

    set(UI(4).handle,'Callback',@LinePushOn);
    set(UI(4).handle,'Visible','on');

end

function ShowFocus(varargin)

    bmodeFigHandle = evalin('base','Resource.DisplayWindow(1).figureHandle');
    FocalPointDepth=evalin('base','FocalPointDepth');
    nSteer=evalin('base','nSteer');
    SteeringAngle=evalin('base','SteeringAngle');
   
    if ishandle(bmodeFigHandle)
%         figure(bmodeFigHandle); hold on;
        ax = findobj(bmodeFigHandle,'Type','Axes');
        delete(findobj(ax, 'Tag', 'focusMarker'));   % remove the previous frame's markers
        hold(ax, 'on');
        plot(ax,0,FocalPointDepth,'xg','MarkerFaceColor','g','MarkerSize',8,'Linewidth',2,'Tag','focusMarker');
        for i=1:nSteer
            x=FocalPointDepth*sin(SteeringAngle(i));
            z=FocalPointDepth*cos(SteeringAngle(i));
            plot(ax,x,z,'xr','MarkerFaceColor','r','MarkerSize',8,'Linewidth',2,'Tag','focusMarker');
        end
        hold(ax, 'off');
    end
end

function processIQ(IBuffer, QBuffer)

    PushRep=evalin('base','PushRep');
    SteeringNo=evalin('base','nSteer');
    IQFlag=evalin('base','IQFlag');

    if evalin('base','exist("IQData")')==0 
        Time=toc;
        msg=sprintf('Acquisition completed (Elapsed Time = %4.2f s)', Time);
        disp(msg);
    end

    IQBuffer = complex(IBuffer, QBuffer); % The size of IQBuffer here is [nRows, nCols, nFrames, nPages]

    PData = evalin('base','PData');

%     ROILA = (PData(2).Region.PixelsLA+1);

    Depth = PData(2).Size(1);
    Width = PData(2).Size(2);

    if evalin('base','exist("IQData")')==0
        if strcmp(IQFlag, 'Point')
            IQData=zeros(Depth, Width, PushRep, size(IQBuffer,4)); 
            FrameNo=0;
        elseif strcmp(IQFlag, "Line")
            IQData=zeros(Depth, Width, PushRep*SteeringNo, size(IQBuffer,4)); 
            FrameNo=0;
        end      
    else
        IQData=evalin('base','IQData');
        FrameNo=evalin('base','FrameNo');
    end

%     ROILAmatrix=reshape(ROILA,Depth,Width);
%     FrameNo=length(find(IQData(1,1,:,1)))+1
    
    FrameNo=FrameNo+1;
    assignin('base','FrameNo',FrameNo);

%     for i=1:Depth
%         for j=1:Width
%             [row,col] =ind2sub([size(IQBuffer,1) size(IQBuffer,2)],ROILAmatrix(i,j));
%             IQData(i,j,FrameNo,:)=IQBuffer(row,col,1,:);
%         end
%     end

    IQData(:,:,FrameNo,:) = IQBuffer(:,:,1,:);
    
    assignin('base','IQData',IQData)
%     assignin('base','IQData2',IQData2)
    
    % find the handle of bmode figure
    figHandle = [];
    figs = get(0, 'Children');
    for i = 1:length(figs)
        if strcmp(get(figs(i), 'Name'), 'SWE_GE9LD')
            figHandle = figs(i);
            break;
        end
    end

    if evalin('base','exist("IQData")')==1
        IQData=evalin('base','IQData');
        if (FrameNo==PushRep && strcmp(IQFlag, 'Point')) || ...
                (FrameNo==PushRep*SteeringNo && strcmp(IQFlag, 'Line'))
            saveTrial(IQData, figHandle);
            SWoff()
        end
    end
end

%% Other external functions used in callback functions

function saveTrial(IQData, figHandle) %#ok<INUSL>
% Saves Results/TrialN.mat (IQData) and a PNG of the B-mode window. N is
% one more than the highest existing trial number, so deleting a trial
% never leads to an overwrite.
    if ~isfolder('Results'), mkdir('Results'); end
    files = dir(fullfile('Results', 'Trial*.mat'));
    nums = str2double(regexp({files.name}, '(?<=^Trial)\d+(?=\.mat$)', 'match', 'once'));
    N = max([0, nums(isfinite(nums))]) + 1;
    save(fullfile('Results', sprintf('Trial%d.mat', N)), 'IQData', '-nocompression')
    if ~isempty(figHandle) && ishandle(figHandle)
        saveas(figHandle, fullfile('Results', sprintf('Trial%d.png', N)));
    end
    disp(['Trial No.' num2str(N) ' Saving Finished!'])
end

function SWoff(varargin)

    % make related UI controls visible
    UI = evalin('base','UI');
    for i = 1:2
        set(UI(i).handle,'Visible','on','Interruptible','off');
    end

    set(UI(3).handle,'Visible','on'); %Point Push on
    set(UI(4).handle,'Visible','on'); %Line Push on

    % make P1 slider visible and P5 slider invisible
    hv1Handle(1) = findobj('String','High Voltage P1');
    hv1Handle(2) = findobj('tag','hv1Sldr');
    hv1Handle(3) = findobj('tag','hv1Value');
    set(hv1Handle,'Visible','on');

    hv2Handle(1) = findobj('String','High Voltage P5');
    hv2Handle(2) = findobj('tag','hv2Sldr');
    hv2Handle(3) = findobj('tag','hv2Value');
    hv2Handle(4) = findobj('tag','hv2Actual');
    set(hv2Handle,'Visible','off');

    % set hv2 back to 35 V
    hv2 = 35;
    set(hv2Handle(2),'Value',hv2);
    feval(hv2Handle(2).Callback{1},hv2Handle(2),[],hv2Handle(3),hv1Handle(2),hv1Handle(3));

    % change the start event
    nStart = evalin('base','nStartFlash');
    Control = evalin('base','Control');
    if isempty(Control(1).Command), n=1; else n=length(Control)+1; end
    Control(n).Command = 'set&Run';
    Control(n).Parameters = {'Parameters',1,'startEvent',nStart};
    evalin('base',['Resource.Parameters.startEvent =',num2str(nStart),';']);
    assignin('base','Control',Control);

end

function PointPushOn(varargin)

    % make related UI controls invisible
    UI = evalin('base','UI');
    for i = 1:2
        set(UI(i).handle,'Visible','off','Interruptible','off');
    end

    set(UI(3).handle,'Visible','off'); %Point push on
    set(UI(4).handle,'Visible','off'); %Line push on

    % make P1 slider invisible and P5 slider visible
    hv1Handle(1) = findobj('String','High Voltage P1');
    hv1Handle(2) = findobj('tag','hv1Sldr');
    hv1Handle(3) = findobj('tag','hv1Value');
    set(hv1Handle,'Visible','off');

    hv2Handle(1) = findobj('String','High Voltage P5');
    hv2Handle(2) = findobj('tag','hv2Sldr');
    hv2Handle(3) = findobj('tag','hv2Value');
    hv2Handle(4) = findobj('tag','hv2Actual');
    set(hv2Handle,'Visible','on');

    % no WindowButtonDownFcn
    Resource = evalin('base','Resource');
    set(Resource.DisplayWindow(1).figureHandle,'WindowButtonDownFcn',[]);

    % clear previous IQData and IQBuffer (if any)
    if evalin('base','exist("IQData")')==1
        evalin('base','clear IQData')
    end

    % set flag for IQData processing and saving
    assignin('base','IQFlag','Point');

    % change the start event
    tic
    nStart = evalin('base','nStartPush');
    Control = evalin('base','Control');
    if isempty(Control(1).Command), n=1; else n=length(Control)+1; end
    Control(n).Command = 'set&Run';
    Control(n).Parameters = {'Parameters',1,'startEvent',nStart};
    evalin('base',['Resource.Parameters.startEvent =',num2str(nStart),';']);
    assignin('base','Control',Control);

end

function LinePushOn(varargin)

    % make related UI controls invisible
    UI = evalin('base','UI');
    for i = 1:2
        set(UI(i).handle,'Visible','off','Interruptible','off');
    end

    set(UI(3).handle,'Visible','off'); %Point push on
    set(UI(4).handle,'Visible','off'); %Line push on

    % make P1 slider invisible and P5 slider visible
    hv1Handle(1) = findobj('String','High Voltage P1');
    hv1Handle(2) = findobj('tag','hv1Sldr');
    hv1Handle(3) = findobj('tag','hv1Value');
    set(hv1Handle,'Visible','off');

    hv2Handle(1) = findobj('String','High Voltage P5');
    hv2Handle(2) = findobj('tag','hv2Sldr');
    hv2Handle(3) = findobj('tag','hv2Value');
    hv2Handle(4) = findobj('tag','hv2Actual');
    set(hv2Handle,'Visible','on');

    % no WindowButtonDownFcn
    Resource = evalin('base','Resource');
    set(Resource.DisplayWindow(1).figureHandle,'WindowButtonDownFcn',[]);

    % clear previous IQData and IQBuffer (if any)
    if evalin('base','exist("IQData")')==1
        evalin('base','clear IQData')
    end

    % set flag for IQData processing and saving
    assignin('base','IQFlag','Line');

    % change the start event
    tic
    nStart = evalin('base','nStartPushLine');
    Control = evalin('base','Control');
    if isempty(Control(1).Command), n=1; else n=length(Control)+1; end
    Control(n).Command = 'set&Run';
    Control(n).Parameters = {'Parameters',1,'startEvent',nStart};
    evalin('base',['Resource.Parameters.startEvent =',num2str(nStart),';']);
    assignin('base','Control',Control);

end
