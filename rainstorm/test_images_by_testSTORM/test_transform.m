
tr_form=params_rev.optoff.TFORM;

coord_lim=128;
step_size=coord_lim/20;
[X,Y]=meshgrid(1:step_size:coord_lim,1:step_size:coord_lim);

[U,V]=tforminv(tr_form,X,Y);


figure
scatter(X(:),Y(:),'+')
hold all
scatter(U(:),V(:),'+')
%%
figure
scatter3(X(:),Y(:),...
    sqrt((U(:)-X(:)).^2+(V(:)-Y(:)).^2),...
    '+')
%%
mean(sqrt((U(:)-X(:)).^2+(V(:)-Y(:)).^2))

%%

figure
quiver(X,Y,U-X,V-Y)
xlabel('X')
ylabel('Y')