function qualityApprovedlocs = rainSTORM_loc_filter_box_tracking(SupResParams,filter_settings)

qualityApprovedlocs = true(size(SupResParams));

filter_settings_names = fieldnames(filter_settings);

for idx_param = 1:length(filter_settings_names);
    param_val_to_eval=[SupResParams.(filter_settings_names{idx_param})];
    if length(filter_settings.(filter_settings_names{idx_param}).val) == 1
        accepted_localizations = filter_settings.(filter_settings_names{idx_param}).val > param_val_to_eval;
    else
        accepted_localizations = ...
            (filter_settings.(filter_settings_names{idx_param}).val(1) <= param_val_to_eval) &...
            (filter_settings.(filter_settings_names{idx_param}).val(2) > param_val_to_eval);
    end
%     figure('Name',filter_settings_names{idx_param})
%     plot(qualityApprovedlocs)
    qualityApprovedlocs = qualityApprovedlocs &...
        ((1-filter_settings.(filter_settings_names{idx_param}).inverted) & accepted_localizations);
end

qualityApprovedlocs = ~qualityApprovedlocs;