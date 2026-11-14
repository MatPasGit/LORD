function [model_reg,info] = LSM_SR_est(acf,m_y,reg_type,ctrl)
   
   disp('Model evaluation');
   in_ch_reg = ctrl.in_ch_reg;             % within chanel regularization factor
   th_ch_reg = ctrl.th_ch_reg;             % through channels reg. fact.
   Nk = ctrl.Nk;
   L = diff(eye(Nk),1); 
   model_LSM = (m_y'*m_y + 1e-5*(L'*L)) \ (m_y'*acf);
   switch reg_type
      case "1Dsmth"
         model_reg = (m_y'*m_y + in_ch_reg*(L'*L)) \ (m_y'*acf);
      case "2Dsmth"
         I = eye(256);
         R = kron(I, L'*L);
         K = kron(I, m_y'*m_y);
         rhs = reshape(m_y'*acf, [], 1);
         m_vec = (K + in_ch_reg*R) \ rhs;
         model_reg = reshape(m_vec, Nk, 256);
      case "2Dsmth_ch"
         Ls = L' * L;  
         Dc = diff(eye(256),1);     % (p-1) x p
         Cc = Dc' * Dc;           % p x p
         Kdata = kron(eye(256), m_y'*m_y);
         rhs = reshape(m_y'*acf, [], 1);
         Rs = kron(eye(256), Ls);
         Rc = kron(Cc, eye(Nk));
         m_vec = (Kdata + in_ch_reg*Rs + th_ch_reg*Rc) \ rhs;
         model_reg = reshape(m_vec, Nk, 256);
   end
   
   res_LSM = m_y*model_LSM - acf;
   res_reg    = m_y*model_reg - acf;
   misfit_LSM = norm(res_LSM,'fro')^2;
   misfit_reg = norm(res_reg,'fro')^2;

   info.misfit_reg = misfit_reg;
   info.misfit_LSM = misfit_LSM;
   info.loss_diff  = misfit_reg - misfit_LSM;
   info.loss_ratio = misfit_reg / misfit_LSM;

end