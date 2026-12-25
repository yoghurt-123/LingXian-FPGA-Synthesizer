rng(8173,'twister')
K=[9790889 9842633;39163557 39370534;156654228 157482134;626616912 629928537];
V=zeros(1024,7808);idx=0;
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
     idx=idx+1;V(:,idx)=v;
    end
   end
  end
 end
end
A=readmatrix('adaptive.csv');assert(idx==size(A,1))
T=[];
for sn=[40 20]
 ii=find(A(:,4)==sn);Y=V(:,ii);M=mean(K(A(ii,1),:),2)/2^32;
 for pass=0:5
  for mode=circshift(1:3,pass)
   tic
   [out,used]=estimate(Y,M,w,mode);
   us=toc*1e6/numel(ii);
   ok=out==A(ii,2);
   assert(isequal(double(ok),A(ii,10+mode)) && isequal(double(used),A(ii,5+mode)))
   if pass>0,T(end+1,:)=[sn pass mode us sum(ok) sum(used)];end
  end
 end
end
writematrix(T,'timing.csv');disp(T)
function [out,used]=estimate(Y,M,w,mode)
out=zeros(size(M));used=false(size(M));
for k=1:numel(M)
 v=Y(:,k); mid=M(k); spec=mode==2;
 if ~spec
  u=find(v(1:end-1)<0 & v(2:end)>=0);
  z=u-v(u)./(v(u+1)-v(u));
  spec=mode==3 && (numel(z)<3 || abs(numel(z)-1024*mid)>1 || std(diff(z))*mid>0.05);
 end
 if spec
  used(k)=true;s=abs(fft(v.*w,8192));[~,p]=max(s(2:4096));p=p+1;
  l=log(s(p-1:p+1));r=(p-1+.5*(l(1)-l(3))/(l(1)-2*l(2)+l(3)))/8192;
 elseif numel(z)>=2
  b=polyfit(1:numel(z),z,1);r=1/b(1);
 else
  continue
 end
 out(k)=1+(r>mid);
end
end
