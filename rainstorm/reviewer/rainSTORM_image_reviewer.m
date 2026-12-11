function results = rainSTORM_image_reviewer(SupResParams,settings)

% get the available filter and reconstruction algo names and handles
algo_names_and_handles_loc_filter = rainSTORM_default_settings_loc_filters;
algo_names_and_handles_recon = rainSTORM_default_settings_recon_algo;

% filter the localization data
qualityApprovedLocs = true(size(SupResParams));
for idx_filter = 1:length(settings.filters)
    loc_filter_handle = algo_names_and_handles_loc_filter.fhandle{...
        (strcmp(algo_names_and_handles_loc_filter.names,settings.filters{idx_filter}.filter_name)==1)};
    accepted_localizations = loc_filter_handle(SupResParams,settings.filters{idx_filter}.settings);
    qualityApprovedLocs = qualityApprovedLocs & accepted_localizations;
end
reviewedSupResParams = SupResParams(qualityApprovedLocs);

% Substract Drift if it is specified.
if isfield(settings, 'undrift') && ~isempty(settings.undrift)
    reviewedSupResParams = rainSTORM_undrift_denoised(reviewedSupResParams,settings);
end

% Generate the super resolved image
recon_algo_handle = algo_names_and_handles_recon.fhandle{...
        strcmp(algo_names_and_handles_recon.names,settings.recon_algo_name)==1};
[SupResIm, recon_algo_outputs] = recon_algo_handle(reviewedSupResParams,settings.recon_algo_settings);

% Calculate some metrics for later useage
reviewedDeltaX = [[reviewedSupResParams.x_std]' [reviewedSupResParams.y_std]'];

meanRevDeltaX = mean(reviewedDeltaX); % Mean precision in reconstruction
stdRevDeltaX  = std(reviewedDeltaX);  % Std Dev of precisions- poor metric?
SparrowThompsonLimit = 2*sqrt(mean(reviewedDeltaX.^2)); % Approx. 'resolution'


numberOfFrames  = max([SupResParams.frame_idx]);
numberAcceptedPerFrame = zeros(1,numberOfFrames, 'uint16');
numberCandidatesPerFrame = zeros(1,numberOfFrames, 'uint16');
for lpLoc = 1:length(reviewedSupResParams)
  numberAcceptedPerFrame(reviewedSupResParams(lpLoc).frame_idx) = ...
      numberAcceptedPerFrame(reviewedSupResParams(lpLoc).frame_idx)+1;
end
for lpLoc = 1:length(SupResParams)
  numberCandidatesPerFrame(SupResParams(lpLoc).frame_idx) = ...
      numberCandidatesPerFrame(SupResParams(lpLoc).frame_idx)+1;
end
numberRejectedPerFrame = numberCandidatesPerFrame - numberAcceptedPerFrame;



% store the output data
results.SupResIm = SupResIm;
results.reviewedSupResParams = reviewedSupResParams;
results.SparrowThompsonLimit = SparrowThompsonLimit;
results.densestPoint = max(SupResIm(:));
results.meanRevDeltaX = meanRevDeltaX;
results.numberOfFits = size(SupResParams,1);
results.qualityApprovedLocs = qualityApprovedLocs;
results.numberAcceptedPerFrame = numberAcceptedPerFrame;
results.numberRejectedPerFrame = numberRejectedPerFrame;
results.stdRevDeltaX = stdRevDeltaX;
results.reconstructionScaleFactor = recon_algo_outputs.reconstructionScaleFactor;
results.recon_algo_outputs = recon_algo_outputs;

end