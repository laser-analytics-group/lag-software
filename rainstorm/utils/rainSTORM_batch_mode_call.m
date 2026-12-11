function rainSTORM_batch_mode_call(PathName,file_filter,readmethod)
% usage: rainSTORM_batch_mode_call('images\','.tif','tiff')
if nargin==1
    file_filter='*.tif';
    readmethod='tiff';
end
listOfFiles = dir([PathName,'*',file_filter]);

for idx_file=1:length(listOfFiles)
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Create Params Struct
    params = rainSTORM_default_struct_params;
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Set the file info
    params.ch_data{1, 1}.rawdata_mgr.fullfilename=[PathName,filesep,listOfFiles(idx_file).name];
    params.ch_data{1, 1}.rawdata_mgr.readmethod=readmethod;
    
    % run rainSTORM and save the results
    params=rainSTORM_batch_mode(params);
    
    [pathstr, name, ext] = fileparts(params.ch_data{1, 1}.rawdata_mgr.fullfilename);
    filename = fullfile(pathstr,name);
%    save([filename,'_rainSTORM.mat'],'params')
% Save to mat disabled
end