%% SROS_SIM.m
%
% Reconstructs super-resolution images out of SIM raw data.
% The reconstruction follows the methods described in 
%
%
% Gustafsson (2008) "Three-Dimensional Resolution Doubling in
% Wide-Field Fluorescence Microscopy by Structured Illumination"
%
% Wicker (2013) "Phase optimisation for structured illumination microscopy"
%
% Wicker (2013) "Non-iterative determination of 
% pattern phase in structured illumination microscopy using 
% auto-correlations in Fourier space"
%
% o'Holleran (2014) "Optimized approaches for optical sectioning and 
% resolution enhancement in 2D structured illumination microscopy"
%
% Author: Florian Stroehl, fs417@cam.ac.uk, 23/07/2014
% Copyright 2016. Refer to 00_license.txt for details.
%
% v1.1 (11/02/2016)

clear all
clc
addpath('./functions/')
addpath('./functions/bfmatlab')

%% Input Wiener paramter
WIENER_PARAMETER = 0.05; % [empirical value]

%% Time series or Z-stack?
data_is_stack = true; % this is used to apply the correct normalisation
    
%% Input file details
use_input_dialog = true;
if use_input_dialog == false

    %% Manual input
    % SIM data
    SIM_path = 'C:\Users\data\'; % path to data files
    SIM_name = 'raw_data'; % sim data (orientation1,phase1,2,3, o2,p1,2,3, o3,p1,2,3,  [next 9 raw frames])
    SIM_suffix = '.tif';
    
    % OTF
    OTF_path = 'C:\Users\data\'; % path to OTF files 
    OTF_name = 'OTF'; % OTF data
    OTF_suffix = '.tif';
    
    % illumination [if available]
    illumination_known = true; % false or true
    if (illumination_known == true)
        % provide location of the *.mat file to load illumination parameters
        illumination_file = 'C:\Users\data\illumination.mat';
        load(illumination_file,'-mat');
    end
    
    % Keep the file safety mode activated, if you want to check for
    % existing and possibly overwritten files.
    file_safety_mode = false;

    % Sweep Wiener parameter
    do_parameter_sweep = false;
    if do_parameter_sweep
        SWEEP_WIENER = 0.01:0.01:1;
    else
        SWEEP_WIENER = WIENER_PARAMETER;
    end
    
else
    %% Input dialog
    % input SIM data
   [SIM_file_name_temp,SIM_path,file_input_temp] = uigetfile('*.tif;*.cxd','Please select SIM raw data:');

    % exception handling
    if file_input_temp == 0
        return
    end
    SIM_file_name_temp = strsplit(SIM_file_name_temp,'.');
    SIM_name = SIM_file_name_temp{1};
    if size(SIM_file_name_temp,2) > 2
        for index_temp = 2:(size(SIM_file_name_temp,2)-1)
            SIM_name = ([SIM_name '.' SIM_file_name_temp{index_temp}]);
        end
    end
    SIM_suffix = ['.' SIM_file_name_temp{end}];

    % file already exists
    if exist([SIM_path SIM_name '_sim.tif'], 'file') == 2
       button = questdlg('Existing file detected.',[SIM_name '_sim.tif'],'overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([SIM_path SIM_name '_sim.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end
    if exist([SIM_path SIM_name '_widefield.tif'], 'file') == 2
           button = questdlg('Existing file detected.',[SIM_name '_widefield.tif'],'overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([SIM_path SIM_name '_widefield.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end

    % input OTF data
    [OTF_file_temp,OTF_path,file_input_temp] = uigetfile(['OTF.tif'],'Please select OTF');

    % e xception handling
    if file_input_temp == 0
        return
    end
    OTF_file_temp = strsplit(OTF_file_temp,'.');
    OTF_name = OTF_file_temp{1};
    if size(SIM_file_name_temp,2) > 2
        for index_temp = 2:(size(OTF_file_temp,2)-1)
            OTF_name = ([OTF_name '.' OTF_file_temp{index_temp}]);
        end
    end
    OTF_suffix = ['.' OTF_file_temp{end}];
    
    % illumination input
    button = questdlg('Do you have an illumination parameters file?','illumination parameters','yes','no','no');
       switch button
           case 'yes'
               [illu_file_temp,illu_path_temp,file_input_temp] = uigetfile([SIM_path 'illumination.mat'],'Please select illumination file');
               % exception handling
                if file_input_temp == 0
                    illumination_known = false;
                else
                    load([illu_path_temp illu_file_temp],'-mat');
                    illumination_known = true;
                end
           case 'no'
               illumination_known = false;
           otherwise
               return
       end
    
    % Sweep only available in manual input
    do_parameter_sweep = false;
    SWEEP_WIENER = WIENER_PARAMETER;
       
    % clean up
    clear *temp;
end

%% Initialisation
% image information

if strcmp(SIM_suffix,'.tif')
    % Open using tif
    simInfo = imfinfo([SIM_path SIM_name SIM_suffix]);
    WIDTH = simInfo(1).Width;
    HEIGHT = simInfo(1).Height;
    rawFRAMES = numel(simInfo);
else
    % Open using bioformats 
    reader = bfGetReader([SIM_path SIM_name SIM_suffix]);
    omeMeta = reader.getMetadataStore();
    WIDTH = omeMeta.getPixelsSizeX(0).getValue();
    HEIGHT = omeMeta.getPixelsSizeY(0).getValue();
    rawFRAMES = reader.getImageCount();
end
PHASES = 3; % number of phase steps
ORIENTATIONS = 3; % number of orientations
FRAMES = rawFRAMES/(PHASES*ORIENTATIONS); % number of SIM frames

% check input
if(mod(rawFRAMES,(PHASES*ORIENTATIONS)) ~= 0)
    error('Error: Please check input-details.');
end

if use_input_dialog == false && file_safety_mode == true
    if exist([SIM_path SIM_name '_sim.tif'], 'file') == 2
       button = questdlg('Existing file detected.','?','overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([SIM_path SIM_name '_sim.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end
    if exist([SIM_path SIM_name '_widefield.tif'], 'file') == 2
           button = questdlg('Existing file detected.','?','overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([SIM_path SIM_name '_widefield.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end
end

% coordinate system for real space shifting
[Y,X] = ndgrid(1:2*HEIGHT,1:2*WIDTH);

% start waitbar
if FRAMES > 1
    count = 0;
    waitbar_handle = waitbar(count,'processing ...');
end

% prepare result matrices
if data_is_stack
    SIM_FINAL = zeros(2*HEIGHT,2*WIDTH,FRAMES); 
    WIDEFIELD = zeros(2*HEIGHT,2*WIDTH,FRAMES); 
    z_position = 0;
else
    z_position = 1;
end

% start timer
tic

%% Prepare OTF
% check input
otfInfo = imfinfo([OTF_path OTF_name OTF_suffix]);

if otfInfo(1).Height ~= HEIGHT || otfInfo(1).Width ~= WIDTH
    error('Error: OTF has wrong size.');
end

% load OTF data
otf = double(imread([OTF_path OTF_name OTF_suffix]));

% normalise
otf = otf/max(otf(:));

% double size for later processing
OTF = zeros(2*HEIGHT,2*WIDTH);
OTF((HEIGHT/2 + 1):3*HEIGHT/2,(WIDTH/2 + 1):3*WIDTH/2) = otf;

% sectioning mask [this is the SROS-SIM sectioning step!]
AMP = 1;
SIGMA = 50; % [empirical value]
sectioning_mask = 1 - AMP.*exp(-((X-WIDTH).^2 + (Y-HEIGHT).^2)/SIGMA^2);

% section OTF for usability in Wiener deconvolution
OTF_sectioned = OTF.*sectioning_mask;
    
%% Calculate illumination parameters
if illumination_known == false
    %% Find in-focus frame
    % initialise
    spectrum = zeros(FRAMES,1);
    
    for f = 1:FRAMES
        % load raw data
        index = (f-1)*PHASES*ORIENTATIONS + 1;

        if strcmp(SIM_suffix,'.tif')
            frame_temp = double(imread( ... 
               [SIM_path SIM_name SIM_suffix],index));
        else
            frame_temp = double(bfGetPlane(reader, index));
        end
        % Fourier transform
        frame_temp = fftshift(fft2(edge_mixing(frame_temp)));

        % 'spectral energy' 
        spectrum(f) = squeeze(sum(sum(log(1 + abs(frame_temp.*otf)),2),1));
    end

    % in-focus slice
    [~, f_focus] = max(spectrum);

    % clean up
    clear frame_temp;
    
    %% Estimate k-vectors, phases, and contrast values
    raw_data = zeros(HEIGHT,WIDTH,PHASES,ORIENTATIONS);
    raw_fft = zeros(2*HEIGHT,2*WIDTH,PHASES,ORIENTATIONS);
    
    % Process orientations
    for o = 1:ORIENTATIONS

        % Load and preprocess raw images
        for m = 1:PHASES

            % load raw data
            index = (f_focus-1)*PHASES*ORIENTATIONS + (o-1)*PHASES + m;
            if strcmp(SIM_suffix,'.tif')
                raw_data(:,:,m,o) = imread(...
                   [SIM_path SIM_name SIM_suffix],index);
            else
                raw_data(:,:,m,o) = double(bfGetPlane(reader, index));
            end

            % mix edges to prevent Fourier artifacts
            raw_data(:,:,m,o) = edge_mixing(raw_data(:,:,m,o));
            
            % Fourier transform
            raw_fft(:,:,m,o) = fftshift(fft2(imresize(raw_data(:,:,m,o),2)));
            
        end % end 'm' [phases]
        
        % run parameter estimation for k-vectors and phases
        disp(['Calculating illumination parameters' ... 
                ' in orientation ' num2str(o) ':'])
        illumination_temp = get_illumination(raw_data(:,:,:,o),otf);
        
        % Split components
        if abs(illumination_temp.phase(1) - illumination_temp.phase(2) + 2*pi/3) > 0.5
            raw_fft(:,:,:,o) = split_components(illumination_temp,raw_fft(:,:,:,o),3,'fourier');
        else
            raw_fft(:,:,:,o) = split_components(illumination_temp,raw_fft(:,:,:,o),3,'matrix');
        end

        % Section data
        for m = 1:PHASES
            raw_fft(:,:,m,o) = raw_fft(:,:,m,o).*sectioning_mask;
        end
        
        % estimate pattern contrast
        illumination(o) = get_contrast(illumination_temp,raw_fft(:,:,:,o),OTF_sectioned,1);
        
    end
    % Save illumination parameters
    save([SIM_path 'illumination.mat'],'illumination')
end

%% Display used settings
falsetrue = {'No', 'Yes'};
    disp(['Is data a stack?        '  falsetrue{data_is_stack + 1}])
    disp(['Is input dialog used?   '  falsetrue{use_input_dialog + 1}])
if use_input_dialog == false
    disp(['Is file safety mode on? '  falsetrue{file_safety_mode + 1}])
    disp(['Is Wiener sweep on?     '  falsetrue{do_parameter_sweep + 1}])
end

%% Process FRAMES
for f = 1:FRAMES

    if data_is_stack
        z_position = z_position + 1;
    end
    
    %% Initialise raw data arrays
    raw_data = zeros(HEIGHT,WIDTH,PHASES,ORIENTATIONS);
    raw_fft = zeros(2*HEIGHT,2*WIDTH,PHASES,ORIENTATIONS);

    %% Process orientations
    for o = 1:ORIENTATIONS

        %% Load and preprocess raw images
        for m = 1:PHASES

            % load raw data
            index = (f-1)*PHASES*ORIENTATIONS + (o-1)*PHASES + m;
            if strcmp(SIM_suffix,'.tif')
                raw_data(:,:,m,o) = imread(...
                   [SIM_path SIM_name SIM_suffix],index);
            else
                raw_data(:,:,m,o) = double(bfGetPlane(reader, index));
            end

            % mix edges to prevent Fourier artifacts
            raw_data(:,:,m,o) = edge_mixing(raw_data(:,:,m,o));

            % Fourier transform
            raw_fft(:,:,m,o) = fftshift(fft2(imresize(raw_data(:,:,m,o),2)));

        end % end 'm' [phases]

        %% Split components
        if abs(illumination(o).phase(1) - illumination(o).phase(2) + 2*pi/3) > 0.5
            raw_fft(:,:,:,o) = split_components(illumination(o),raw_fft(:,:,:,o),3,'fourier');
        else
            raw_fft(:,:,:,o) = split_components(illumination(o),raw_fft(:,:,:,o),3,'matrix');
        end

        %% Section data
        for m = 1:PHASES
            raw_fft(:,:,m,o) = raw_fft(:,:,m,o).*sectioning_mask;
        end

    end % end 'o' [orientations]

    %% SROS-SIM Wiener reconstruction
    % weigh components with OTF
    raw_fft = raw_fft.*repmat(conj(OTF_sectioned),[1 1 PHASES ORIENTATIONS]);

    % shift in real space and combine components in Fourier space
    SIM = mean(raw_fft(:,:,1,:),4)*(round(PHASES/2));
    OTF_SIM = OTF.*conj(OTF_sectioned)*(round(PHASES/2));
    MASK = OTF;
    for o = 1:ORIENTATIONS
        for m = 2:PHASES

            % shift plus and minus orders in opposed directions
            signum = -sign((PHASES/2) + 1 - m); % [+1 or -1]

            % shift OTF 'components' in real space and go back to Fourier space
            temp = (fft2(ifftshift(ifft2(OTF)).* exp(signum ... 
                     *1i*pi*(X*illumination(o).vector(1)/WIDTH + ... 
                             Y*illumination(o).vector(2)/HEIGHT))));

            temp2 = (fft2(ifftshift(ifft2(OTF_sectioned)).* exp(signum ... 
                     *1i*pi*(X*illumination(o).vector(1)/WIDTH + ... 
                             Y*illumination(o).vector(2)/HEIGHT))));

            OTF_SIM = OTF_SIM + abs(temp.*temp2).^2;

            temp = circshift(OTF,...
                [signum*round(illumination(o).vector(2)) ...
                 signum*round(illumination(o).vector(1))]);

            MASK = MASK + temp;

            % shift SIM components in real space and go back to Fourier space
            temp = fftshift(fft2(ifft2(ifftshift(raw_fft(:,:,m,o))).* exp(signum ... 
                     *1i*pi*(X*illumination(o).vector(1)/WIDTH + ... 
                             Y*illumination(o).vector(2)/HEIGHT))));

            SIM = SIM + temp.*abs(illumination(o).s);

        end % end 'm' [phases]
    end % end 'o' [orientations]

    % normalise OTF
    OTF_SIM = OTF_SIM/max(abs(OTF_SIM(:)));
    
    for WIENER_PARAMETER = SWEEP_WIENER
        %% SROS-SIM
        % Wiener combination in Fourier space
        SIM_FINAL(:,:,z_position) = (SIM./(OTF_SIM + WIENER_PARAMETER));

        % Mask
        MASK(MASK > 0) = 1;
        SIM_FINAL(:,:,z_position) = SIM_FINAL(:,:,z_position).*MASK;

        % Apodisation
        apodisation = imresize(otf,2);
        SIM_FINAL(:,:,z_position) = SIM_FINAL(:,:,z_position).*apodisation;

        % create final SIM image by back transformation to real space
        SIM_FINAL(:,:,z_position) = abs(ifft2(SIM_FINAL(:,:,z_position)));

        %% Widefield generation
        % simple summation and scaling
        WIDEFIELD(:,:,z_position) = imresize(sum(sum(raw_data,4),3),2);

        % Wiener deconvolution in Fourier space
        WIDEFIELD(:,:,z_position) = fftshift(fft2(WIDEFIELD(:,:,z_position)));
        WIDEFIELD(:,:,z_position) = WIDEFIELD(:,:,z_position).*conj(OTF)./ ...
            (OTF.*conj(OTF) + WIENER_PARAMETER);

        % create final widefield image by back transformation to real space
        WIDEFIELD(:,:,z_position) = abs(ifft2(WIDEFIELD(:,:,z_position)));

        %% Save results if input is time series
        if data_is_stack == false || do_parameter_sweep == true
            % normalise
            n = 2^16 -1;
            WIDEFIELD = n * WIDEFIELD./max(WIDEFIELD(:));
            SIM_FINAL = n * SIM_FINAL./max(SIM_FINAL(:));

            % widefield
            try
                imwrite(uint16(WIDEFIELD),[SIM_path SIM_name ...
                    '_widefield.tif'],'WriteMode','append','Compression','none');
            catch
                pause(1)
                imwrite(uint16(WIDEFIELD),[SIM_path SIM_name ...
                    '_widefield.tif'],'WriteMode','append','Compression','none');
            end

            % SROS-SIM
            try
                imwrite(uint16(SIM_FINAL),[SIM_path SIM_name ...
                    '_sim.tif'],'WriteMode','append','Compression','none');
            catch
                pause(1)
                imwrite(uint16(SIM_FINAL),[SIM_path SIM_name ...
                    '_sim.tif'],'WriteMode','append','Compression','none');
            end
        end
    end % end SWEEP_WIENER
    
    % update waitbar
    if FRAMES > 1
        count = count + 1;
        waitbar(count/(FRAMES),... 
                  waitbar_handle);
        set(waitbar_handle,'Name',[num2str(count) 'of' num2str(FRAMES)]);      
    end
    
end

%% Save results if input is stack
if data_is_stack == true
    % normalise
    n = 2^16 -1;
    WIDEFIELD = n * WIDEFIELD./max(WIDEFIELD(:));
    SIM_FINAL = n * SIM_FINAL./max(SIM_FINAL(:));

    for f = 1:FRAMES
        % widefield
        try
            imwrite(uint16(WIDEFIELD(:,:,f)),[SIM_path SIM_name ...
                '_widefield.tif'],'WriteMode','append','Compression','none');
        catch
            pause(1)
            imwrite(uint16(WIDEFIELD(:,:,f)),[SIM_path SIM_name ...
                '_widefield.tif'],'WriteMode','append','Compression','none');
        end

        % SROS-SIM
        try
            imwrite(uint16(SIM_FINAL(:,:,f)),[SIM_path SIM_name ...
                '_sim.tif'],'WriteMode','append','Compression','none');
        catch
            pause(1)
            imwrite(uint16(SIM_FINAL(:,:,f)),[SIM_path SIM_name ...
                '_sim.tif'],'WriteMode','append','Compression','none');
        end
    end
end

%% Clean up 
% delete waitbar
if FRAMES > 1                            
    delete(waitbar_handle);
end

% stop timer
toc