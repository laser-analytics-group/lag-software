function reviewedParams = rainSTORM_undrift(reviewedSupResParams,settings)
% function flagUndrifted = rainSTORM_undrift(flagUndrifted)
% Copyright 2012. Refer to 00_license.txt for details.


% 0. Load required information
markerAnchor = settings.undrift.markerAnchor;
markerFrames = settings.undrift.markerFrames; % List of frame #s with mark
% markerParams = settings.undrift.markerParams;   % Presently not needed
markerPosits   = settings.undrift.markerPosits;
reviewedParams = reviewedSupResParams;

% 1. PROCESS: Evaluate required drift correction:
driftCorrection = repmat(markerAnchor,size(markerPosits,1),1) - markerPosits;

% 3. PROCESS: CORRECT DRIFT
% Use the identified fiducial marker data to correct drift
% This method uses a simple translation - affine TFORM needs real thought
% This method is elementwise; and ideally should be vectorised!
for lpLc = 1:length(reviewedParams) % For each quality-controlled position
    % Logical test: "Does a marker position come from this frame?"
    thisFrameMark = (markerFrames == reviewedParams(lpLc).frame_idx );
    
    if(sum(thisFrameMark) == 0 )     % If this frame has no marker position
        reviewedParams(lpLc).I = -1; %...And clear error-coded data at end
    else
        reviewedParams(lpLc).x_coord = reviewedParams(lpLc).x_coord + ...
            driftCorrection(thisFrameMark, 1);
        reviewedParams(lpLc).y_coord = reviewedParams(lpLc).y_coord + ...
            driftCorrection(thisFrameMark, 2);
    end
end
reviewedParams([reviewedParams.I] == -1) = [];

end