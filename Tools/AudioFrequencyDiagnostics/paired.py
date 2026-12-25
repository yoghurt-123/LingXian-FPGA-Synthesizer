from pathlib import Path
import csv,numpy as np
base=Path(__file__).resolve().parent
L=1024
ka,kb=[round(2**32*440/r) for r in [52500000/1088,48000]]
m=(ka+kb)/2**33
with (base/'paired.csv').open('w',newline='') as g:
 w=csv.writer(g);w.writerow('half_ps K rate cross_Hz spectral_Hz calls correct windows'.split())
 for half in [9524,10000]:
  for k in [ka,kb]:
   a=np.loadtxt(base/f'run-{half}-{k}.csv',skiprows=1,delimiter=',')
   t,x=a.T;R=1e12*(len(t)-1)/(t[-1]-t[0])
   def zc(x):
    u=np.where((x[:-1]<0)&(x[1:]>=0))[0]
    return u-x[u]/(x[u+1]-x[u])
   def reg(z):return 1/np.polyfit(np.arange(len(z)),z,1)[0]
   def fft(x):
    v=abs(np.fft.rfft(x*np.hanning(len(x)),8*len(x)))
    p=1+np.argmax(v[1:-1]);a,b,c=np.log(v[p-1:p+2])
    return (p+0.5*(a-c)/(a-2*b+c))/(8*len(x))
   calls=correct=0
   for y in np.lib.stride_tricks.sliding_window_view(x,L):
    z=zc(y);C=len(z);use=C<3 or abs(C-L*m)>1 or np.std(np.diff(z),ddof=1)*m>.05
    calls+=int(use);r=fft(y) if use else reg(z)
    correct+=int((r>m)==(k==kb))
   row=[half,k,R,R*reg(zc(x)),R*fft(x),calls,correct,len(x)-L+1];w.writerow(row);print(row)
a=np.vstack([np.loadtxt(base/n,delimiter=',') for n in ['adaptive.csv','extra.csv']])
with (base/'tone440.csv').open('w',newline='') as g:
 w=csv.writer(g);w.writerow('SNR windows calls correct_zc correct_fft correct_adaptive'.split())
 for s in range(20,41,5):
  b=a[(a[:,3]==s)&(a[:,0]==2)]
  assert len(b)==960 and np.all(b[:,11:13]==1)
  w.writerow([s,len(b),*b[:,[7,10,11,12]].sum(0).astype(int)])

