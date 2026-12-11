function figReconHandle = rainSTORM_display(reviewer_struct,varargin)
% SupResIm
% linMag
SupResIm = reviewer_struct.results.SupResIm;
linMag = reviewer_struct.results.reconstructionScaleFactor;
flagSB = reviewer_struct.settings.flagSB;

if isempty(varargin)
    text_figure_name = ['SupResImage of Recon: ', reviewer_struct.recon_name];
else
    text_figure_name = varargin{1};
end

figReconHandle = figure(...
    'Name',text_figure_name,...
    'NumberTitle','off');
imshow(SupResIm, 'border', 'tight')

pixelWidth = 160;
scaleBarLn = 1000/pixelWidth; % Length for a 1 micron scalebar
     
hold on
caxis(reviewer_struct.settings.windowing);
colormap(hot); % Default colormap - can be changed in Reviewer
    
if(flagSB) 
  plot([max(xlim) (max(xlim)-scaleBarLn*linMag)]-10, ...
        [max(ylim)*0.9 max(ylim)*0.9],'w-','LineWidth',3);
  text((max(xlim)-1.0*scaleBarLn*linMag - 14), ...
      (max(ylim)*0.90 -18),'1 µm','FontSize',12,'Color','w');
end

hold off

end