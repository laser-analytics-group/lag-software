function [SupResIm,others] = rainSTORM_recon_Trajectory(SupResParams,settings)

% 1. INPUTS
linMag         = settings.linMag.val;
pixelWidth     = settings.pixelWidth.val;
sizeOfCCDFrame = settings.sizeOfCCDFrame.val;

% 2. Calculate trajectories
[traj_dist_stat, data_raw_corr] = trajectories_distrubution_test(...
    SupResParams,...
    settings.x_coord.val(1),...
    settings.x_coord.val(2),...
    settings.y_coord.val(1),...
    settings.y_coord.val(2),...
    settings.r_acc.val(1),...
    pixelWidth);


% % assignin('base','traj_dist_stat',traj_dist_stat);
% % assignin('base','data_raw_corr',data_raw_corr);

% 3. Calculate the super resolved image
traj_Posits = [data_raw_corr.trajs.mean_point]';
X = num2cell(traj_Posits(:,1));
Y = num2cell(traj_Posits(:,2));

reviewed_SupResParams = repmat(struct(...
    'x_coord',0,...
    'y_coord',0)...
    ,length(X),1);

[reviewed_SupResParams.x_coord] = deal(X{:});
[reviewed_SupResParams.y_coord] = deal(Y{:});

settings_recon = [];
settings_recon.linMag.val = linMag;
settings_recon.sizeOfCCDFrame.val = sizeOfCCDFrame;

SupResIm = double(rainSTORM_recon(reviewed_SupResParams, settings_recon));


% 4. Collect output informations for easy inspection.
others = [];
others.reconstructionScaleFactor = linMag;
others.sizeOfCCDFrame = sizeOfCCDFrame;
others.traj_dist_stat = traj_dist_stat;

end