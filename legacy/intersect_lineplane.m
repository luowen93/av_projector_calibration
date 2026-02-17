% Calculate intersection of line and plane
function y = intersect_lineplane(p,v,n,x0)

s = (dot(x0,n)-dot(p,n))/dot(v,n);
y = p+s*v;

end


