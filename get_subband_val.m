function [val, ind] = get_subband_val(acf, out_if_not_exists)

acf = acf(end,:);   % repeated runs: one row per attempt, use only the latest
acf_cut = smooth(acf(90:end-90));
maxes = sortrows([acf_cut(islocalmax(acf_cut)),find(islocalmax(acf_cut))]);
if size(maxes,1) >= 3
    ind = abs((maxes(end,2))-maxes(end-1,2));
   val = maxes(end-1,1);
else 
   val = out_if_not_exists;
   ind = 0;
end