function model_params = parse_model(filepath)

params = readmatrix(filepath);
model_params = params(:,2)'; % Pass in parameters as a 1xN floating point vector

% % Set paramet
end