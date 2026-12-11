function output=rainSTORM_batch_mode(params)


%%%%%%%%%%%%%%%%%%%%%%%%
% Do the localizations
for selected_channel = 1:length(params.ch_data)
    params.ch_data{selected_channel,1} = rainSTORM_main(params.ch_data{selected_channel,1});
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Generate super resolved images
params = rainSTORM_image_reviewer_caller(params);


%%%%%%%%%%%%%%%%%%%%
% Generate reports
rainSTORM_report_caller(params);

%%%%%%%%%%%%%%%%%%%%
% Save Locs in csv
rainSTORM_save_csv(params.ch_data{1, 1}.reviewer{1, 1}.results.reviewedSupResParams,...
    params.ch_data{1, 1}.rawdata_mgr.fullfilename, 1);

% Close all the generated figures if any.
close all
output = params;