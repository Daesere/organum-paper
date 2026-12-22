import numpy as np
from scipy.optimize import minimize
rng=np.random.default_rng(1)
L=np.array([25,50,100,200,400,800,1600,3200,6400.])
def ll(p,k,n): p=np.clip(p,1e-9,1-1e-9); return (k*np.log(p)+(n-k)*np.log(1-p)).sum()
def geo(e,C): return (1-e)**C
def logi(a,b,C): return 1/(1+np.exp(-(a-b*np.log(C))))
def run(n,e=4e-4,true='geo',reps=400):
  wins=0; cover=0
  tr=np.arange(len(L))%2==0; te=~tr
  for _ in range(reps):
    p=geo(e,L) if true=='geo' else logi(6,1.0,L)
    k=rng.binomial(n,p)
    fg=minimize(lambda t:-ll(geo(np.exp(t[0]),L[tr]),k[tr],n),[np.log(1e-3)],method='Nelder-Mead')
    fl=minimize(lambda t:-ll(logi(t[0],t[1],L[tr]),k[tr],n),[5,1],method='Nelder-Mead')
    pg=geo(np.exp(fg.x[0]),L[te]); pl=logi(*fl.x,L[te])
    wins+= ll(pg,k[te],n)>ll(pl,k[te],n)
    lo=pg-1.96*np.sqrt(pg*(1-pg)/n)-0.0; hi=pg+1.96*np.sqrt(pg*(1-pg)/n)
    cover+= np.all((k[te]/n>=lo-1/n)&(k[te]/n<=hi+1/n))
  return wins/reps, cover/reps
for n in (20,60,140):
  print(n,'true geo: geo wins, all held-out in PI',run(n),' true logistic: geo wins',run(n,true='log')[0])
# net effect trend power: alone p, gated 1-(1-p)^3 attenuated by rho
def trend(n,e=4e-4,rho=0.5,reps=1000):
  from scipy.stats import norm
  hits=0; Ls=L[:6]
  for _ in range(reps):
    p=geo(e,Ls); pg=p+(1-p)*(1-(1-p*(1-rho))**2)  # 2 more tries with correlated success
    d=rng.binomial(n,pg)/n-rng.binomial(n,p)/n
    # simple: weighted regression slope of d on log C
    x=np.log(Ls); s=np.polyfit(x,d,1)[0]
    se=np.sqrt(np.sum((pg*(1-pg)+p*(1-p))/n)/len(Ls))/np.std(x)/np.sqrt(len(Ls))
    hits+= s/se>1.96
  return hits/reps
for n in (20,60,140): print('trend power n/level',n,trend(n))
