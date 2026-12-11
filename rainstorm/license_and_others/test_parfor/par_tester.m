function par_tester(idx)

persistent temp
if isempty(temp)
    temp = 1;
else
    temp = temp + 1;
end

disp(['idx: ',num2str(idx,'%3.3i'),' temp: ',num2str(temp),' labindex: ',num2str(labindex)])
pause(rand)

