function SupResParams = rainSTORM_unOffset(SupResParams,settings)
% Copyright 2012. Refer to 00_license.txt for details.

% 0.
% Load required inputs
reviewedPosits = [[SupResParams.x_coord]' [SupResParams.y_coord]'];
TFORM = settings.TFORM;
% 1.
% Perform offset correction
reviewedPosits = tforminv(TFORM, reviewedPosits);

% 2.
% Write back the corrected coordinates.
X = num2cell(reviewedPosits(:,1));
Y = num2cell(reviewedPosits(:,2));
[SupResParams.x_coord] = deal(X{:});
[SupResParams.y_coord] = deal(Y{:});

end