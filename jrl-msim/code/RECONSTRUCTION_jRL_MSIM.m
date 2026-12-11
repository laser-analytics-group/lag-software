% RECONSTRUCTION_jRL_MSIM.m
%
% Reconstructs a superresolved image out of raw MSIM data using a
% modified variant of joint Richardson-Lucy deconvolution.
%
% Parts of the reconstruction follow the methods described in 
%
% York (2012) "Resolution Doubling in Live, Multicellular Organisms via
% Multifocal Structured Illumination Microscopy"
%
% Ingaramo (2014) "Richardson–Lucy Deconvolution as a General Tool for
% Combining Images with Complementary Strengths"
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 24/06/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

clear all
clc

%% Input file details
use_input_dialog = true;
if use_input_dialog == true
    %% Input dialog
    % input SIM data
    [sim_file_temp,DATA.path,file_input_temp] = uigetfile('../*.tif','Please select MSIM raw data:');

    % exception handling
    if file_input_temp == 0
        return
    end
    sim_file_temp = strsplit(sim_file_temp,'.');
    DATA.name = sim_file_temp{1};
    if size(sim_file_temp,2) > 2
        for index_temp = 2:(size(sim_file_temp,2)-1)
            DATA.name = ([DATA.name '.' sim_file_temp{index_temp}]);
        end
    end
    DATA.suffix = ['.' sim_file_temp{end}];
    
    % file already exists
    if exist([DATA.path DATA.name '_MSIM.tif'], 'file') == 2
       button = questdlg('Existing file detected.',[DATA.name '_MSIM.tif'],'overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([DATA.path DATA.name '_MSIM.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end
    if exist([DATA.path DATA.name '_widefield.tif'], 'file') == 2
           button = questdlg('Existing file detected.',[DATA.name '_widefield.tif'],'overwrite','append','stop','append');
       switch button
           case 'overwrite'
               delete([DATA.path DATA.name '_widefield.tif']);
           case 'stop'
               return
           case 'append'

           otherwise
       end
    end
    
    % input calibration data
    [sim_file_temp,DATA.calibration_path,file_input_temp] = uigetfile('../*.tif','Please select MSIM calibration data:');

    % exception handling
    if file_input_temp == 0
        return
    end
    sim_file_temp = strsplit(sim_file_temp,'.');
    DATA.calibration_name = sim_file_temp{1};
    if size(sim_file_temp,2) > 2
        for index_temp = 2:(size(sim_file_temp,2)-1)
            DATA.calibration_name = ([DATA.calibration_name '.' sim_file_temp{index_temp}]);
        end
    end
    DATA.calibration_suffix = ['.' sim_file_temp{end}];
    
    % input Colours
    colour_temp = questdlg('Colours:','Colours','1','2','3','1');
    SETUP.colours = str2double(colour_temp);

    % exception handling
    if size(colour_temp) == 0
            return
    end

    % input OTF data
    for c = 1:SETUP.colours
        [otf_file_temp,DATA.OTF_path{c},file_input_temp] = uigetfile('../OTF.tif',['Please select OTF data for colour ' num2str(c)]);

        % exception handling
        if file_input_temp == 0
            return
        end
        otf_file_temp = strsplit(otf_file_temp,'.');
        DATA.OTF_name{c} = otf_file_temp{1};
        if size(sim_file_temp,2) > 2
            for index_temp = 2:(size(otf_file_temp,2)-1)
                DATA.OTF_name{c} = ([DATA.OTF_name{c} '.' otf_file_temp{index_temp}]);
            end
        end
        DATA.OTF_suffix{c} = ['.' otf_file_temp{end}];
    end
    
    % input Slices
    slices_temp = inputdlg('Slices:', 'Slices',1,{'1'});

    % exception handling
    try 
        SETUP.slices = str2double(slices_temp{1,1});
        if isnan(SETUP.slices)
            SETUP.slices = 1;
        end
    catch
        return
    end
    
    % input Timepoints
    timepoints_temp = inputdlg('Timepoints:', 'Timepoints',1,{'1'});

    % exception handling
    try 
        SETUP.timepoints = str2double(timepoints_temp{1,1});
        if isnan(SETUP.timepoints)
            SETUP.timepoints = 1;
        end
    catch
        return
    end
    
    % illumination input
    button = questdlg('Do you have an illumination parameters file?','illumination parameters','yes','no','no');
       switch button
           case 'yes'
               [illu_file_temp,illu_path_temp,file_input_temp] = uigetfile('../SETUP.mat','Please select illumination file');
               % exception handling
                if file_input_temp == 0
                    calculate_illumination = true;
                    % input fast shifts
                    shifts_temp = inputdlg('Number of shifts in fast direction:', 'Fast shifts',1,{'0'});

                    % exception handling
                    try 
                        SETUP.SHIFTS_FAST = str2double(shifts_temp{1,1});
                        if isnan(SETUP.SHIFTS_FAST)
                            SETUP.SHIFTS_FAST = 1;
                        end
                    catch
                        return
                    end
                    SETUP.shift_vectors = -1;
                else
                    load([illu_path_temp illu_file_temp],'-mat');
                    calculate_illumination = false;
                end
           case 'no'
               calculate_illumination = true;
               % input fast shifts
                shifts_temp = inputdlg('Number of shifts in fast direction:', 'Fast shifts',1,{'0'});

                % exception handling
                try 
                    SETUP.SHIFTS_FAST = str2double(shifts_temp{1,1});
                    if isnan(SETUP.SHIFTS_FAST)
                        SETUP.SHIFTS_FAST = 1;
                    end
                catch
                    return
                end
                SETUP.shift_vectors = -1;
           otherwise
               return
       end
    
    % clean up
    clear *temp;
else
    %% Manual input
    % MSIM raw data
    DATA.path = '../Data/tubuls/'; % path to data files
    DATA.name = 'tubuls'; % MSIM data (shift-slice-colour-time)
    DATA.suffix = '.tif';

    % MSIM calibration data
    DATA.calibration_path = '../Data/tubuls/'; % path to data files
    DATA.calibration_name = 'tubuls'; % calibration data [y,x,s]
    DATA.calibration_suffix = '.tif';

    % OTF data
    % multiple colour input: DATA.OTF_name = {'OTF_blue', 'OTF_red'}
    DATA.OTF_path = {'../Data/tubuls/'}; % path to OTF files 
    DATA.OTF_name = {'OTF'}; % OTF data (colours)
    DATA.OTF_suffix = {'.tif'};

    % Set-up specification
    SETUP.colours = 1; % number of colours 
    SETUP.timepoints = 1; % number of time points
    SETUP.slices = 1; % number of focal planes
    SETUP.SHIFTS_FAST = 16; % number of fast shifts
    SETUP.shift_vectors = -1; % shift-vectors [x1 y1; x2 y2] 
                                        % [optional: -1 to disable]

    % Illumination extraction
    calculate_illumination = true;
    if calculate_illumination == false
        load([DATA.path 'SETUP.mat'],'SETUP'); % specify location of SETUP.mat
    end
end

%% Initialisation
simInfo = imfinfo([DATA.path DATA.name DATA.suffix]);
HEIGHT = simInfo(1).Height; % height
WIDTH = simInfo(1).Width; % width
SHIFTS = numel(simInfo)/(SETUP.timepoints*SETUP.slices*SETUP.colours); % shifts

% initialise data arrays
widefield = zeros(2*HEIGHT, 2*WIDTH, ...
    SETUP.slices, SETUP.timepoints, SETUP.colours);
msim = zeros(2*HEIGHT, 2*WIDTH, ... 
    SETUP.slices, SETUP.timepoints, SETUP.colours);

%% load OTF
OTF = zeros(2*HEIGHT,2*WIDTH,SETUP.colours);
for c = 1:SETUP.colours
    
    % load OTF data
    otf = double(imread([DATA.OTF_path{c} DATA.OTF_name{c} DATA.OTF_suffix{c}]));
    
    % check input
    if size(otf,1) ~= HEIGHT || size(otf,2) ~= WIDTH
        error('Error: OTF has wrong size.');
    end

    % normalise
    otf = otf/max(otf(:));

    % double size for later processing
    OTF((HEIGHT/2 + 1):3*HEIGHT/2,(WIDTH/2 + 1):3*WIDTH/2,c) = otf;
    
end

%% Process time-points 
for t = 1:SETUP.timepoints
    
    %% Process colours
    for c = 1:SETUP.colours
        
        %% Process focal planes
        for z = 1:SETUP.slices
            
            %% Read raw data
            % preallocate memory
            calibration = zeros(HEIGHT,WIDTH,SHIFTS);
            raw_data = zeros(HEIGHT,WIDTH,SHIFTS);

            % read in currently processed data
            for s = 1:SHIFTS
                
                % use calibration data to compute the [stable] illumination
                % parameters only in the first image
                if z == 1 && t == 1 && c == 1
                    calibration(:,:,s) = double(imread(... 
                        [DATA.calibration_path ...
                         DATA.calibration_name ...
                         DATA.calibration_suffix],s));
                end
                
                % load the raw MSIM data
                index = (t-1)*SHIFTS*SETUP.slices*SETUP.colours + ...
                        (c-1)*SHIFTS*SETUP.slices + ... 
                        (z-1)*SHIFTS + ... 
                         s;
                
                temp = double(imread([DATA.path DATA.name DATA.suffix],index));
                
                % erase hot pixels from Shroff's sample data
%                 hot_pixels = {[17, 25, 36, 116, 67, 115, 98, 117, 75  , 39],...
%                               [16, 17, 18, 14,  13, 26,  95, 101, 109, 119]};
%                 for h = 1:size(hot_pixels{1},2)
%                     temp(hot_pixels{1}(h),hot_pixels{2}(h)) = ...
%                         mean([temp(hot_pixels{1}(h)-1,hot_pixels{2}(h)), ...
%                         temp(hot_pixels{1}(h)+1,hot_pixels{2}(h)), ...
%                         temp(hot_pixels{1}(h),hot_pixels{2}(h)-1), ...
%                         temp(hot_pixels{1}(h),hot_pixels{2}(h)+1)]);
%                 end
                
                raw_data(:,:,s) = temp;
                
            end % end 's' [pattern-shifts]
            
            % normalize
            calibration = calibration/max(calibration(:));

            %% Calculate illumination parameters
            if calculate_illumination == true
                if z == 1 && c == 1 && t == 1
                    tic
                    [base_vectors, fourier_vectors] = ... 
                        get_base_vectors(calibration);
                    [offset_vector] = ... 
                        get_offset_vector(raw_data(:,:,1),base_vectors);
                    [shift_vectors,SHIFTS_FAST] = ... 
                        get_shift_vectors(calibration,fourier_vectors,... 
                        base_vectors,SETUP.SHIFTS_FAST,SETUP.shift_vectors);
                    toc
                end
            else

                base_vectors = SETUP.base_vectors;
                fourier_vectors = SETUP.fourier_vectors;
                offset_vector = SETUP.offset_vector;
                shift_vectors = SETUP.shift_vectors;
                SHIFTS_FAST = SETUP.SHIFTS_FAST;
                pinholes = SETUP.pinholes;
                illumination = SETUP.illumination;
                
                tic
            end
            
            %% Widefield image
            widefield(:,:,z,t,c) = imresize(sum(raw_data,3),2);
            
            %% MSIM
            % illumination initialisation
            if z == 1 && t == 1 && c == 1 && calculate_illumination
                
                WINDOWSIZE = round(mean([sqrt(base_vectors(1,1)^2 + base_vectors(2,1)^2),...
                                 sqrt(base_vectors(1,2)^2 + base_vectors(2,2)^2)]))/2;
                
                MULTIPLES = ceil(sqrt(HEIGHT^2 + WIDTH^2)/WINDOWSIZE);
                slow = 0;
                fast = 0;
                SIGMA = 5; % [empirical value - may be changed]
                N_SPOTS = zeros(SHIFTS,1);
                pinholes = zeros(HEIGHT,WIDTH,SHIFTS);
                illumination = zeros(2*HEIGHT,2*WIDTH,SHIFTS);
                [Y,X] = ndgrid(1:HEIGHT,1:WIDTH);
                [Y2,X2] = ndgrid(1:2*HEIGHT,1:2*WIDTH);
                
                h = waitbar(0,'reconstructing illumination ...');
                for s = 1:SHIFTS
                    SPOTS = 0;
                    SPOT_VISITED = zeros(HEIGHT,WIDTH);
                    for m = -MULTIPLES:MULTIPLES
                        for n = -MULTIPLES:MULTIPLES

                            vec(1) = m*base_vectors(1,1) + ...
                                n*base_vectors(1,2) + ...
                                offset_vector(1) + ... 
                                fast*shift_vectors(1,1) + ... 
                                slow*shift_vectors(1,2);
                            
                            vec(2) = m*base_vectors(2,1) + ...
                                n*base_vectors(2,2) + ...
                                offset_vector(2) + ... 
                                fast*shift_vectors(2,1) + ... 
                                slow*shift_vectors(2,2);

                            if (round(vec(1)) > 0) && (round(vec(1)) <= WIDTH) && ... 
                               (round(vec(2)) > 0) && (round(vec(2)) <= HEIGHT)
                                if SPOT_VISITED(round(vec(2)),round(vec(1))) == false
                                    SPOT_VISITED(round(vec(2)),round(vec(1))) = true;
                                    SPOTS = SPOTS + 1;
                                    spots(s,SPOTS).x = vec(1);
                                    spots(s,SPOTS).y = vec(2);
                                    N_SPOTS(s) = SPOTS;
                                    
                                    pinholes(:,:,s) = pinholes(:,:,s) + ...
                                    exp(-((X - spots(s,SPOTS).x).^2 + ... 
                                    (Y - spots(s,SPOTS).y).^2)/SIGMA);
                                
                                    illumination(:,:,s) = illumination(:,:,s) + ...
                                        exp(-((X2 - 2*spots(s,SPOTS).x).^2 + ...
                                        (Y2 - 2*spots(s,SPOTS).y).^2)/SIGMA);
                                end             
                            end

                        end % end 'n' [lattice 2]
                    end % end 'm' [lattice 1]
                    
                    fast = fast + 1;
                    
                    if mod(s,SHIFTS_FAST) == 0
                        fast = 0;
                        slow = slow + 1;
                    end
                    
                    waitbar(s/SHIFTS,h)
                    
                end % end 's' [shifts]
                close(h)
                
                SETUP.pinholes = pinholes;
                SETUP.illumination = illumination;
                SETUP.base_vectors = base_vectors;
                SETUP.fourier_vectors = fourier_vectors;
                SETUP.offset_vector = offset_vector;
                SETUP.shift_vectors = shift_vectors;
                SETUP.SHIFTS_FAST = SHIFTS_FAST;
                SETUP.SHIFTS_SLOW = SHIFTS/SHIFTS_FAST;
                save([DATA.path 'SETUP.mat'],'SETUP');
                
            end % end if z-c-t
            
            %% Joint Richardson-Lucy deconvolution
            % pinhole raw data
            measurement_real = zeros(2*HEIGHT,2*WIDTH,SHIFTS);
            h = waitbar(0,'applying digital pinholes ...');
            for s = 1:SHIFTS
                measurement_real(:,:,s) = imresize(raw_data(:,:,s).*pinholes(:,:,s),2);
                waitbar(s/SHIFTS,h)
            end
            close(h)
            
            % iteration
            estimate = widefield(:,:,z,t,c)/max(max(widefield(:,:,z,t,c)));
            old_estimate = zeros(size(estimate));
            ratio = zeros(2*HEIGHT,2*WIDTH,SHIFTS);
            ONE = ones(2*HEIGHT,2*WIDTH,SHIFTS);
            ITERATIONS = 10;
            iter = 0;
            EPSILON = 3; % [usually this value is never reached]
            DELTA = 1000;
            h = waitbar(0,'iterating joint RL deconvolution ...');
            while iter < ITERATIONS && DELTA > EPSILON
                iter = iter + 1;
                
                old_estimate = estimate;
                
                measurement = H(estimate,illumination,OTF);
                
                ratio = measurement_real./measurement;
                
                estimate = estimate .* HT(ratio,illumination,OTF) ./ HT(ONE,illumination,OTF);
                
                % correct corners
                estimate(1,1) = mean([estimate(2,1), estimate(1,2), estimate(2,2)]);
                estimate(end,1) = mean([estimate(end-1,1), estimate(end,2), estimate(end-1,2)]);
                estimate(1,end) = mean([estimate(2,1), estimate(1,end-1), estimate(2,end-1)]);
                estimate(end,end) = mean([estimate(end-1,end), estimate(end,end-1), estimate(end-1,end-1)]);
                
                DELTA = sum(abs(estimate(:) - old_estimate(:)));
                
                waitbar(iter/ITERATIONS,h)
                
            end
            close(h)
            
            disp(['Reconstruction of slice ' num2str(z) ' of ' num2str(SETUP.slices) ' done.'])
            toc
            
            msim(:,:,z,t,c) = estimate;
            
        end % end 'z' [focal planes]
        
        %% Normalise
        msim(:,:,:,t,c) = abs(msim(:,:,:,t,c))/max(max(max(abs(msim(:,:,:,t,c)))));
        widefield(:,:,:,t,c) = widefield(:,:,:,t,c)...
            /max(max(max(widefield(:,:,:,t,c))));
        
    end % end 't' [timepoints]
    
end % end 'c' [colours]

%% Save results
n = 2^16 - 1;
for t = 1:SETUP.timepoints
    for z = 1:SETUP.slices
        % widefield
        try
            imwrite(uint16(n*squeeze(widefield(:,:,z,t,:))),[DATA.path DATA.name '_widefield' DATA.suffix],...
                'WriteMode','append','Compression','none');
        catch
            pause(1)
            imwrite(uint16(n*squeeze(widefield(:,:,z,t,:))),[DATA.path DATA.name '_widefield' DATA.suffix],...
                'WriteMode','append','Compression','none');
        end
        
        % MSIM with pinholing
        try
            imwrite(uint16(n*squeeze(msim(:,:,z,t,:))),[DATA.path DATA.name '_MSIM' DATA.suffix],...
                'WriteMode','append','Compression','none');
        catch
            pause(1)
            imwrite(uint16(n*squeeze(msim(:,:,z,t,:))),[DATA.path DATA.name '_MSIM' DATA.suffix],...
                'WriteMode','append','Compression','none');
        end
    end
end

%% Figure showing (for z = 1 and t = 1)
figure()
subplot(1,2,1)
imagesc(squeeze(widefield(:,:,1,1,:)))
colormap gray
title('widefield')
axis image
subplot(1,2,2)
imagesc(squeeze(msim(:,:,1,1,:)))
colormap gray
title('MSIM')
axis image