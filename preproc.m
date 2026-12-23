function [var_acfs,var_y,time] = preproc(new_acf,new_y,var_acfs,var_y,t,k,ctrl)
   
   if ctrl.fail_idx>0 
       disp('');
   end
   new_acf = new_acf - min(new_acf(:));    % remove background from each batch before combining
   var_y{k} = [var_y{k};new_y];
   var_acfs{k} = [var_acfs{k};new_acf];
   [var_acfs{k}, time, time_center] = force_uniform_center(var_acfs{k},t,0);
   var_acfs{k} = symetrize(var_acfs{k}, time_center);
end