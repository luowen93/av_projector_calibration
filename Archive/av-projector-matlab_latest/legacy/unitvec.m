% Based on two spherical coordinate angles, generates a 1x3 unit vector
function n = unitvec(theta,phi)
    n = [ sin(phi)*cos(theta), sin(phi)*sin(theta), cos(phi) ];
end