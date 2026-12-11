function params = rainSTORM_image_reviewer_caller(params)

for idx_ch = 1:length(params.ch_data)
    for idx_recon = 1:length(params.ch_data{idx_ch}.reviewer)
        SupResParams = params.ch_data{idx_ch}.localization.results.SupResParams;
        settings = params.ch_data{idx_ch}.reviewer{idx_recon}.settings;
        params.ch_data{idx_ch}.reviewer{idx_recon}.results = ...
            rainSTORM_image_reviewer(SupResParams,settings);
    end
end