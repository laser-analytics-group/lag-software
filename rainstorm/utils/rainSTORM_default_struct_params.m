function st = rainSTORM_default_struct_params

global rainSTORM_env

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% channel data template
ch_data = rainSTORM_default_struct_ch_data;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% copy the template
    
% % % ch_data2 = ch_data;
% % % ch_data3 = ch_data;
% % % ch_data4 = ch_data;
ch_data.channel_name = 'Ch 1';
ch_data.rawdata_mgr.fullfilename = [rainSTORM_env.rainSTORM_dir,'\test_images_by_testSTORM\images_magnification\Offset_test_calibration01.tif'];
% % % ch_data2.channel_name = 'Calibration 2';
% % % ch_data2.rawdata_mgr.fullfilename = [rainSTORM_env.rainSTORM_dir,'\test_images_by_testSTORM\images_magnification\Offset_test_calibration02.tif'];
% % % ch_data3.channel_name = 'Test 1';
% % % ch_data3.rawdata_mgr.fullfilename = [rainSTORM_env.rainSTORM_dir,'\test_images_by_testSTORM\images_magnification\Offset_test01.tif'];
% % % ch_data4.channel_name = 'Test 2';
% % % ch_data4.rawdata_mgr.fullfilename = [rainSTORM_env.rainSTORM_dir,'\test_images_by_testSTORM\images_magnification\Offset_test02.tif'];


st = struct(...
    'ch_data',{{ch_data;}},...{{ch_data;ch_data2;ch_data3;ch_data4}},... % All the data of different channels will be stored in different cell array element.
    'error',[]);
end

