function rainSTORM_report_caller(params)

for idx_ch = 1:length(params.ch_data)
    for idx_recon = 1:length(params.ch_data{idx_ch}.reviewer)
        rainSTORM_report(params.ch_data{idx_ch,1},idx_recon);
    end
end