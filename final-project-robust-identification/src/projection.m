function thetadot = projection(theta,y,bounds)

    n = length(theta);
    thetadot = zeros(n,1);

    for i = 1:n
        theta_min = bounds(i,1);
        theta_max = bounds(i,2);

         if theta(i) >= theta_max && y(i) > 0
            thetadot(i) = 0;
        elseif theta(i) <= theta_min && y(i) < 0
            thetadot(i) = 0;
        else
            thetadot(i) = y(i);
        end
    end

end