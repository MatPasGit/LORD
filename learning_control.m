function [epoch_acfs,ctrl,k,metrics] = learning_control(masks,models,k,ctrl,est_info,f_hdl1,f_hdl2)
    
    persistent epoch_acfs_prst;
    persistent half_times_prst;
    persistent imp_max_prst;
    persistent sub_band_prst;
    persistent ctrl_prst;
    
    LEARN_INTENS_UPDATE = 0.2;
    BASE_URL = "http://1.1.1.1:8000";
    
    if k==1
        epoch_acfs_prst = cell(ctrl.N_epochs,1);
        half_times_prst = cell(ctrl.N_epochs,1);
        imp_max_prst = cell(ctrl.N_epochs,1);
        sub_band_prst = cell(ctrl.N_epochs,1);
        ctrl_prst = cell(ctrl.N_epochs,1);
    end

    set_slm(mask_range(masks{k}), BASE_URL);pause(1);
    [time, meas_acf, ~] = get_acf(BASE_URL,'raw');
    
    impulse_duration = ev_impulse_duration(meas_acf,time);
    
    if impulse_duration >= ctrl.denoise_indicator
        meas_acf = smooth(meas_acf)';
    end

    epoch_acfs_prst{k} = [epoch_acfs_prst{k};meas_acf];
    half_times_prst{k} = [half_times_prst{k}, impulse_duration];
    imp_max_prst{k} = [imp_max_prst{k},max(meas_acf)];
    [subband_val, ~] = get_subband_val(meas_acf, 0);
    sub_band_prst{k} = [sub_band_prst{k}, subband_val];
    
    if (isempty(ctrl_prst{k})), ctrl_prst{k}=ctrl;end
    ctrl_fields = fieldnames(ctrl);
    for j = 1:length(ctrl_fields)
       ctrl_field_val = ctrl.(ctrl_fields{j});
       ctrl_prst{k}.(ctrl_fields{j})=[ctrl_prst{k}.(ctrl_fields{j}),ctrl_field_val];
    end

    epoch_acfs = epoch_acfs_prst;
    progress_plot(f_hdl1,f_hdl2,k,masks,models,epoch_acfs, ...
        imp_max_prst,sub_band_prst,half_times_prst,ctrl_prst,est_info);
    
    %% Convergence control
    metrics.fail_idx = 0;
    if k>1
      if imp_max_prst{k}(end)<max(imp_max_prst{k-1})
         k = k - 1;
         ctrl.fail_idx = ctrl.fail_idx + 1;
         metrics.fail_idx = ctrl.fail_idx;
         if mod(ctrl.fail_idx, 10) == 0
            ctrl.in_ch_reg = ctrl.in_ch_reg * 0.9;
            ctrl.th_ch_reg = ctrl.th_ch_reg * 0.9;
         end  
      else
         ctrl.fail_idx = 0;
         ctrl.in_ch_reg = ctrl.init_in_ch_reg;
         ctrl.th_ch_reg = ctrl.init_th_ch_reg;
      end
      ctrl.lrn_rate = ctrl.init_lrn_rate * exp(-LEARN_INTENS_UPDATE * ctrl.fail_idx);
    end
    metrics.lrn_rate = ctrl.lrn_rate;
    metrics.acf_max = imp_max_prst{k}(end);
    metrics.acf_max = imp_max_prst{k}(end);
    metrics.subband = sub_band_prst{k}(end);
    metrics.fwhm = half_times_prst{k}(end);
end


