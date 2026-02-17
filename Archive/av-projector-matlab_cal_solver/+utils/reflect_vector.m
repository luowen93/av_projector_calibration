% Reflect vector across normal n
function v = reflect_vector(u,n)
    v = u-2*dot(u,n)*n;
end