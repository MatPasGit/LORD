function [asymetry_val]=acf_assymetry(acf)
   RANGE = 100;
   acf=acf./max(acf,[],2);
   [~, ind] = max(acf,[],2);
   N = size(acf,1);
   asymetry_val = zeros(N,1);
   for k = 1:N
      asymetry_val(k) = sum(abs(acf(k,(ind(k)-RANGE):ind(k))-fliplr(acf(k,(ind(k)+1):(ind(k)+RANGE+1)))));
   end
end