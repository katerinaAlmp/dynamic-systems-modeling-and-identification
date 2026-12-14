function dx = ode_sol(t, x, m, k, c) %dx=αποκριση συστηματος
   A = [0 1; -k/m -c/m];
   B = [0 ; 1/m];

   u = 5*sin(2.5*t);

   dx = A*x + B*u; 
end

