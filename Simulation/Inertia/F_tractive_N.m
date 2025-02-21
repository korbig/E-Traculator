function F_N=F_tractive_N(A,B,S,C,fi,W,DT)
F_N = (A + B  * S + C * S.^2) * fi * W * 100 * DT;
F_N=F_N*1000;
end