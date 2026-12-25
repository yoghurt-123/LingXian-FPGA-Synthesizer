K=[9790889 9842633;39163557 39370534;156654228 157482134;626616912 629928537];
f=fopen('vectors.txt','w');total=0;
for batch=1:2
 if batch==1,rng(8173,'twister');S=[Inf 40 20];A=readmatrix('adaptive.csv');
 else,rng(5639,'twister');S=[25 30 35];A=readmatrix('extra.csv');end
 idx=0;
 for i=1:4
 m=mean(K(i,:))/2^32;
 for j=1:2
 x=readmatrix(sprintf('run-9524-%d.csv',K(i,j)));
 for o=round(linspace(0,2048,16))
 y=x(o+(1:1024),2);
 for sn=S
 for rep=1:30
 if isinf(sn)&&rep>1,continue,end
 v=y+sqrt(mean(y.^2))*10^(-sn/20)*randn(1024,1);
 u=find(v(1:end-1)<0 & v(2:end)>=0);
 z=u-v(u)./(v(u+1)-v(u));C=numel(z);
 pred=C<3 || abs(C-1024*m)>1 || std(diff(z))*m>.05;
 idx=idx+1;assert(isequal(A(idx,1:5),[i j o sn rep]) && pred==A(idx,8))
 if isinf(sn),continue,end
 fprintf(f,'%d %d %d %.0f %d %d',sn,ceil(1024*m-1),floor(1024*m+1),floor((.05/m)^2*2^32),C,pred);
 fprintf(f,' %d',round(z*65536));fprintf(f,'\n');total=total+1;
 end
 end
 end
 end
 end
 assert(idx==size(A,1))
end
fclose(f);assert(total==19200);disp(total)

