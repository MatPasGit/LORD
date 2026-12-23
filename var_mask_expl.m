function [new_acf,pts_x,pts_y,t] = var_mask_expl(mask_core,ctrl)
   BASE_URL = server_url();
   MAX_PARITY_RETRIES = 20;
   L = ctrl.SLM_act_reg(1);
   R = ctrl.SLM_act_reg(2);
   pts_x = round(linspace(L,R,ctrl.Nk));
   pts_y = ctrl.sigma*(randn(ctrl.N_explr,ctrl.Nk));
   pts_y = pts_y + repmat(mask_core(round(pts_x)),ctrl.N_explr,1);
   Masks = zeros(ctrl.N_explr,1920);
   new_acf = zeros(ctrl.N_explr,256);
   for n=1:ctrl.N_explr
      % disp(n);
      Masks(n,L:R) = mask_range(interp1(pts_x,pts_y(n,:),L:R,'spline'));
      set_slm(Masks(n,:), BASE_URL);
      pause(0.8);
      [t, new_acf(n,:), ~] = get_acf(BASE_URL,'raw');
      parity_retries = 0;
      while acf_assymetry(new_acf(n,:))>3
         disp('Parity test failed!');
         if parity_retries == MAX_PARITY_RETRIES
            error('LORD:parityFailed', 'ACF still asymmetric after %d repeated measurements.', MAX_PARITY_RETRIES);
         end
         parity_retries = parity_retries + 1;
         set_slm(Masks(n,:), BASE_URL);
         pause(0.9);
         [t, new_acf(n,:), ~] = get_acf(BASE_URL,'raw');
      end    
   end
end