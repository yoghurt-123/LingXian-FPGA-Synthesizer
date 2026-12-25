rng(8173,'twister')
K=[9790889 9842633;39163557 39370534;156654228 157482134;626616912 629928537];
A=zeros(11520,15);idx=0;
w=.5-.5*cos(2*pi*(0:1023)'/1023);
for i=1:4
 for j=1:2
  x=readmatrix(sprintf('run-9524-%d.csv',K(i,j)));
  mid=mean(K(i,:))/2^32;
  for o=round(linspace(0,2048,16))
   y=x(o+(1:1024),2);
   for sn=[Inf 40 20]
    for rep=1:30
     if isinf(sn)&&rep>1,continue,end
     v=y+sqrt(mean(y.^2))*10^(-sn/20)*randn(1024,1);
     u=find(v(1:end-1)<0 & v(2:end)>=0);
     z=u-v(u)./(v(u+1)-v(u));r=NaN;
     if numel(z)>=2,b=polyfit(1:numel(z),z,1);r=1/b(1);end
     few=numel(z)<3;
     unstable=std(diff(z))*mid>0.05;
     abnormal=abs(numel(z)-1024*mid)>1;
     s=abs(fft(v.*w,8192));[~,p]=max(s(2:4096));p=p+1;
     l=log(s(p-1:p+1));f=(p-1+.5*(l(1)-l(3))/(l(1)-2*l(2)+l(3)))/8192;
     use=[false true few||unstable||abnormal few||abnormal few||unstable];
     values=repmat(r,1,5);values(use)=f;
     idx=idx+1;A(idx,:)=[i j o sn rep use (1+(values>mid)==j & isfinite(values))];
    end
   end
  end
 end
end
A=A(1:idx,:);writematrix(A,'adaptive.csv')
for sn=[Inf 40 20]
 t=A(A(:,4)==sn,:);disp([sn size(t,1) sum(t(:,11:15)) sum(t(:,8:10))])
end
