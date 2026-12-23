%% FID - Femto Impulse Designer v3.0
% Authors: P. Wachel, G. Soboń, M. Pasierbek
% Requires: Curve Fitting Toolbox, Signal Processing Toolbox
%% Initialization
mask_init = mask_designer('Mask_from_txt_file');
%mask_init = mask_designer('flat');
FILE = 't_FID_distorted_';
CHECKPOINT = [FILE,'checkpoint_',char(datetime('now','Format','yyyyMMdd_HHmmss')),'.mat']; % saved every epoch
ctrl.N_epochs = 100;                     % Number of learning epochs
ctrl.N_explr = 10;                       % Number of exploration variations 
ctrl.init_lrn_rate = 5;                 % Initial mask learning rate
ctrl.init_in_ch_reg = 10; %changed             % Init. in-chanel regularization factor 
ctrl.init_th_ch_reg = 0;                % init through-chanels regularization factor
ctrl.lrn_rate = ctrl.init_lrn_rate;     % Adaptive learning rate
ctrl.SLM_act_reg = [1, 1920];           % [300, 1740]; % [left, right] margins of SLM act. reg.
ctrl.Nk = 50;                           % Number of mask knots
ctrl.sigma = 30;                        % Variation intensity factor
ctrl.fail_idx = 0;                      % Repeat exploration in a given epoch
ctrl.Q_val_mixing = 0.5;                % Minimization-maximization coeff.
ctrl.denoise_indicator = 0.300;         % denoising signal above 0.xyz ps   

epoch_acfs = cell(ctrl.N_epochs,1);     % Acf checked after each iteration
var_y = cell(ctrl.N_epochs,1);          % y coordinates of masks knots
var_acfs = cell(ctrl.N_epochs,1);       % Acf corresponding to variable masks in consec. iter.
ctrl.in_ch_reg = ctrl.init_in_ch_reg;   % In-chanel regularization factor
ctrl.th_ch_reg = ctrl.init_th_ch_reg;   % Through-chanels regularization factor
models = cell(ctrl.N_epochs,1);
masks = cell(ctrl.N_epochs+1,1);
masks{1} = mask_range(mask_init);k = 1;est_info = [];
fig_hdl1 = figure('Name','Femto Impulse Designer v3.0','WindowState', 'maximized');
fig_hdl2 = figure('Name','Femto Impulse Designer v3.0 (In-epoch analysis)','WindowState', 'maximized');
fig_hdl3 = figure('Name','Femto Impulse Designer v3.0 (Mask designer)','WindowState', 'maximized');


%% Hardware-in-the-loop learning
while (k <= ctrl.N_epochs && ctrl.lrn_rate>0.1)
   disp('LEARNING RATE')
   disp(ctrl.lrn_rate);
   disp(string(ctrl.lrn_rate > 0.1))

   [epoch_acfs,ctrl,k,metrics] = learning_control(masks,models,k,ctrl,est_info,fig_hdl1,fig_hdl2);
   [new_acf,x,new_y,t] = var_mask_expl(masks{k},ctrl);
   [var_acfs,var_y,t] = preproc(new_acf,new_y,var_acfs,var_y,t,k,ctrl);
   [models{k},est_info] = LSM_SR_est(var_acfs{k},var_y{k},"2Dsmth_ch",ctrl);
   % mask_crctn = ext_eval_mask_corr(models{k},x);
   mask_crctn = ext_eval_mask_corr(models{k},x,epoch_acfs{k},ctrl,fig_hdl3,masks{k});
   masks{k+1} = masks{k} + ctrl.lrn_rate * mask_crctn;
   
   k = k + 1;
   save(CHECKPOINT,"mask_init","ctrl","epoch_acfs","var_acfs","var_y","models","masks","k");
end

save(FILE,"mask_init","ctrl","epoch_acfs","var_acfs","var_y","models","masks");
delete(CHECKPOINT);                      % same data is now in FILE
savefig(fig_hdl1, FILE);
savefig(fig_hdl2, [FILE,'_params']);
disp(['Final learning rate: ', num2str(ctrl.lrn_rate)]);
set_slm(mask_range(masks{k-1}), server_url()); % leave the last accepted (best) mask on the SLM
