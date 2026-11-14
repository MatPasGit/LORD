function [acf, time_center] = uniform_center(acf,time)
 time_center = find(time==0);
 [~,acf_centers] = max(acf,[],2);
 mv = acf_centers - time_center;
 for k=1:size(acf,1)
    if mv(k)>0
        acf(k,:) = [acf(k,1+mv(k):end),zeros(1,mv(k))];
    elseif mv(k)<0
        acf(k,:) = [zeros(1,-mv(k)),acf(k,1:end+mv(k))];
    end
 end

end