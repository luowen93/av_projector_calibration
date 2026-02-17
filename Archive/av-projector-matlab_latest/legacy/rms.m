function y = rms(X)

y = sqrt(sum(X.^2)/size(X,1));
end

