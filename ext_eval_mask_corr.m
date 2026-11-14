function [mask_update] = ext_eval_mask_corr(model,m_x,acf,ctrl,old_mask,fig_h)
   
   [~, SIDE_BAND_SHIFT] = get_subband_val(acf,0);
   L_BOUND = 1;

   ridge_0 = model(:,128)';
   ridge_1 = model(:,128+SIDE_BAND_SHIFT)';

   if check_side_peaks(acf(end, :))
       Q_val_mixing_final = ctrl.Q_val_mixing;
   else
       Q_val_mixing_final = 1;
   end
        
   disp(Q_val_mixing_final);
   ref_correction = L_BOUND*sign(Q_val_mixing_final*ridge_0 - (1-Q_val_mixing_final)*ridge_1);
   mask_update = zeros(1,1920);
   ind = min(m_x):max(m_x);
   mask_update(ind) = interp1(m_x,ref_correction,ind,'spline');
   
end