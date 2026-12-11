% Trajektoria metrikak meghatarozasa
% BEMENETEK: 
% params struktura
% mely x koordinataju pontokra akarunk dolgozni ahol x1<x<x2
% mely y koordinataju pontokra akarunk dolgozni ahol y1<y<y2
% elfogadasi radius unit/pixel_size
% pics_dir kimeneti könyvtár
% seq_name kimeneti fájl név
% KIMENETEK:
% data_raw_corr pedig a korrigalt trajektoriakat tartalmazza

function [data_raw_corr]=trajectories_distrubution_pictures(params,x1,x2,y1,y2,unit,pixel_size,pics_dir,seq_name)
filtered_area=params.localization.results.SupResParams;
filtered_area=filtered_area(find([filtered_area.x]>x1));
filtered_area=filtered_area(find([filtered_area.x]<x2));
filtered_area=filtered_area(find([filtered_area.y]>y1));
filtered_area=filtered_area(find([filtered_area.y]<y2));
%%---adat elokeszites
idx=1;
    SupResPosits=[ filtered_area.x; filtered_area.y];
    SupResPosits=SupResPosits.';
    I=double([filtered_area.I]);
    SupResParams=[double([filtered_area.I]);...
    filtered_area.res;...
    double([filtered_area.Sum_signal]);...
    filtered_area.sig_x;...
    filtered_area.sig_y;...
    filtered_area.avg_brigthness;...
    double([filtered_area.frame_idx])];
    SupResParams=SupResParams.';
    data_rainSTORM_locs(idx).SupResParams=SupResParams;
    data_rainSTORM_locs(idx).SupResPosits=SupResPosits;
%%---trajectoria meghatarozas
data_raw=[];
dist_th=unit/pixel_size;%unit: pixel size
for idx_file=1:length(data_rainSTORM_locs)
    tic
%     disp(data_rainSTORM_locs(idx_file).filename)
    SupResParams=data_rainSTORM_locs(idx_file).SupResParams;
    SupResPosits=data_rainSTORM_locs(idx_file).SupResPosits;
    data_trajs_temp=[];
    data_traj_seed_points=SupResPosits(SupResParams(:,7)==1,:);
    trajs_current=struct(...
        'seed_point',num2cell(data_traj_seed_points,2),...
        'loc_idx',num2cell(find(SupResParams(:,7)==1)),...
        'N_frame',1,...
        'N_loc',1);
    for idx_frame=2:SupResParams(end,7)
        if isempty(trajs_current)
            data_traj_seed_points=SupResPosits(SupResParams(:,7)==idx_frame,:);
            if isempty(data_traj_seed_points)
                continue
            end
            trajs_current=struct('seed_point',num2cell(data_traj_seed_points,2),'loc_idx',num2cell(find(SupResParams(:,7)==idx_frame)),'N_frame',1,'N_loc',1);
            continue
        end
        traj_num=length(trajs_current);
        data_traj_extended=zeros(traj_num,1);
        
        data_frame_current=SupResPosits(SupResParams(:,7)==idx_frame,:);
        data_loc_idx=find(SupResParams(:,7)==idx_frame);
        loc_num=length(data_frame_current(:,1));
        for idx_traj=1:traj_num
            dists=sqrt(sum((data_frame_current-repmat(trajs_current(idx_traj).seed_point,loc_num,1)).^2,2));
            traj_seed_hit=dists<dist_th;
            if any(traj_seed_hit)
                data_traj_extended(idx_traj)=1;
                trajs_current(idx_traj).loc_idx=[trajs_current(idx_traj).loc_idx,data_loc_idx(traj_seed_hit)'];
                trajs_current(idx_traj).N_frame=trajs_current(idx_traj).N_frame+1;
                trajs_current(idx_traj).N_loc=trajs_current(idx_traj).N_loc+sum(traj_seed_hit);
            end
        end
        if any(data_traj_extended==0)
            data_trajs_temp=[data_trajs_temp;trajs_current(data_traj_extended==0)];
            trajs_current(data_traj_extended==0)=[];
        end
    end
    data_raw(idx_file).trajs=data_trajs_temp;
    toc
end
%%
data_raw_corr=data_raw;
data_raw_corr_stat=struct(...
    'double_locs_in_traj',zeros(1,6),...
    'total_trajs',0,...
    'traj_length_distribution',[],...
    'traj_length_max',0);
data_raw_corr_stat=repmat(data_raw_corr_stat,length(data_raw),1);
for idx_file=1:length(data_raw)
    data_raw_corr(idx_file).trajs([data_raw_corr(idx_file).trajs.N_loc]-[data_raw_corr(idx_file).trajs.N_frame]>0)=[];
    for idx_traj=1:length(data_raw_corr(idx_file).trajs)
        data_raw_corr(idx_file).trajs(idx_traj).mean_point=mean(data_rainSTORM_locs(idx_file).SupResPosits(data_raw_corr(idx_file).trajs(idx_traj).loc_idx,:),1)';
    end
    temp=histc([data_raw(idx_file).trajs.N_loc]-[data_raw(idx_file).trajs.N_frame],0:5);
    data_raw_corr_stat(idx_file).double_locs_in_traj(idx_file,:)=temp;
    data_raw_corr_stat(idx_file).traj_length_distribution=histc([data_raw_corr(idx_file).trajs.N_frame],1:max([data_raw_corr(idx_file).trajs.N_frame]));
    data_raw_corr_stat(idx_file).traj_length_max=max([data_raw_corr(idx_file).trajs.N_frame]);
end
%% kimenet generalas
clims=[1 10];
bin_lims=0:0.2:unit-0.1;
edges = {bin_lims,bin_lims};
for idx_file=1:length(data_raw)
    to_plot_rainSTORM=histcnd(data_rainSTORM_locs(idx_file).SupResPosits,edges);
    for idx_traj_length=1:max([data_raw_corr.trajs.N_frame])
        to_plot_mean=histcnd([data_raw_corr(idx_file).trajs([data_raw_corr(idx_file).trajs.N_frame]>=idx_traj_length).mean_point]',edges);
        to_plot_seed=histcnd(reshape([data_raw_corr(idx_file).trajs([data_raw_corr(idx_file).trajs.N_frame]>=idx_traj_length).seed_point],2,[])',edges);
        imwrite(to_plot_mean/clims(2),[pics_dir,filesep,'High_Res_Image_',seq_name,'_traj_mean_multi_traj_',num2str(idx_traj_length,'%2.2i'),'.bmp']);
        imwrite(to_plot_seed/clims(2),[pics_dir,filesep,'High_Res_Image_',seq_name,'_traj_seed_multi_traj_',num2str(idx_traj_length,'%2.2i'),'.bmp']);
%         imwrite(to_plot_mean/3,[pics_dir,filesep,'High_Res_Image_',seq_name,'_traj_mean_03_multi_traj',num2str(idx_traj_length,'%2.2i'),'.bmp']);
%         imwrite(to_plot_seed/3,[pics_dir,filesep,'High_Res_Image_',seq_name,'_traj_seed_03_multi_traj',num2str(idx_traj_length,'%2.2i'),'.bmp']);
    end
    imwrite(to_plot_rainSTORM/clims(2),[pics_dir,filesep,'High_Res_Image_',seq_name,'_rainSTORM.bmp']);
%     imwrite(to_plot_rainSTORM/3,[pics_dir,filesep,'High_Res_Image_',seq_name,'_rainSTORM_03.bmp']);
end
end