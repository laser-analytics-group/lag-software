% % % 
% % % data1 = sin(0:pi/100:pi);
% % % data1 = data1.' *data1;
% % % data1 = (data1-min(data1(:)));
% % % 
% % % data2 = cos(0:pi/100:pi);
% % % data2 = data2.' *data2;
% % % data2 = (data2-min(data2(:)));
% % % figure
% % % 
% % % axes('Position',[0.1 0 0.5 1])
% % % image(data1,'cdatamapping','scaled')
% % % axes('Position',[0.25 0 0.5 1])
% % % image(data2,'cdatamapping','scaled')



% % % A = rand(100); % Using rand not randn because image doesn't like numbers > 1
% % % A = repmat(A, [1, 1, 3]);
% % % B = rand(20); % Changed to rand to illustrate effect of colormap
% % % imagesc(A);
% % % hold on;
% % % Bimg = imagesc(B);
% % % colormap jet;

% % % step = 0.1;
% % % bar_factor = 0.4;
% % % x_vals = -1:0.1:1;
% % % data = x_vals.^2;
% % % data2 = 1-(x_vals).^2;
% % % figure
% % % hold on
% % % h = bar(x_vals-bar_factor*step/2,[data;1-data]','r','Stacked','BarWidth',bar_factor)
% % % h2 = bar(x_vals+bar_factor*step/2,[data2;1-data2]','b','Stacked','BarWidth',bar_factor)
% % % set(h(2),'FaceColor',[0.4 0.4 0.4]);
% % % set(h2(2),'FaceColor',[0.4 0.4 0.4]);
% % % xlim([-1.5 1.5])

% % % reviewed_SupResParams = struct(...
% % %     'x_coord',mat2cell(reviewedPosits(:,1)),...
% % %     'y_coord',mat2cell(reviewedPosits(:,2)));
% % % 
% % % %%
% % % reviewed_SupResParams = repmat(struct(...
% % %     'x_coord',0,...
% % %     'y_coord',0)...
% % %     ,length(reviewedPosits(:,1)),1);
% % % X = num2cell(reviewedPosits(:,1));
% % % Y = num2cell(reviewedPosits(:,2));
% % % 
% % % [reviewed_SupResParams.x_coord] = deal(X{:});
% % % [reviewed_SupResParams.y_coord] = deal(Y{:});

% % % parfor_progress_2(10,1)
% % % for qwe=1:10
% % %     parfor_progress_2(10)
% % %     pause(0.1)
% % % end
% % % parfor_progress_2(10,0)

% % % % parfor_progress_3(10,1)
% % % % temp=1;
% % % % for qwe=1:10
% % % %     temp = parfor_progress_3(10,-temp);
% % % %     pause(0.1)
% % % % end
% % % % parfor_progress_3(10,0);
% % % % 
% % % % %%
% % % % 
% % % % 
% % % % x = 0;
% % % % parfor i = 1:10
% % % %    x = x + i;
% % % % end
% % % % x
% % % % 
% % % % %%
% % % % 
% % % % n=75;                                  
% % % % fprintf(1,'%s\n\n',repmat('.',1,n));
% % % % parfor i = 1:n
% % % %   pause(0.05)         % or whatever                  
% % % %   fprintf(1,'\b.\n'); % \b is backspace
% % % % end
% % % % %%
% % % % 
% % % % x = zeros(1,10);
% % % % parfor i = 1:10
% % % %    x(i)=1;
% % % %    disp(x);
% % % % end
% % % % x


%%


parfor qwe = 1:10
    par_tester(qwe);
end




