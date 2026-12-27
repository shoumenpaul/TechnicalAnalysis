"""Independent reference numbers: standard-library Python; does not execute the R code."""
from statistics import mean, pstdev
from math import isclose
import csv, pathlib
root = pathlib.Path(__file__).resolve().parent
x = [45,50,48,55,52,49,58,60,65,62,57,59,61,54,56]
y = [50]*len(x)
def weighted_ema(data,p):
    a=2/(p+1)
    return [(1-a)**i*data[0]+sum(a*(1-a)**(i-j)*data[j] for j in range(1,i+1)) for i in range(len(data))]
def rolling(data,p):
    out=[]
    for i in range(len(data)):
        if i<p-1 or None in data[i-p+1:i+1]: out.append(None)
        else: out.append(mean(data[i-p+1:i+1]))
    return out
e3=weighted_ema(x,3);e5=weighted_ema(x,5)
m=[a-b for a,b in zip(e3,e5)];sig=weighted_ema(m,2);hist=[a-b for a,b in zip(m,sig)]
p=5;changes=[x[i]-x[i-1] for i in range(1,len(x))]
gains=[max(d,0) for d in changes];losses=[max(-d,0) for d in changes]
rsi=[None]*p
# Closed-form Wilder recurrence with the instructor's repeated seed observation.
a=1/p
for i in range(p,len(x)):
    n=i-p+1
    g=(1-a)**n*mean(gains[:p])+sum(a*(1-a)**(i-1-j)*gains[j] for j in range(p-1,i))
    l=(1-a)**n*mean(losses[:p])+sum(a*(1-a)**(i-1-j)*losses[j] for j in range(p-1,i))
    rsi.append(50 if g==l==0 else 100 if l==0 else 100*g/(g+l))
lo=min(v for v in rsi if v is not None);hi=max(v for v in rsi if v is not None)
norm=[None if v is None else (v-lo)/(hi-lo) for v in rsi]
k=rolling(norm,3);d=rolling(k,3)
cross=['None'];under=['None']
for a,b in zip(x[:-1],x[1:]):
    cross.append('Up' if a<=50<b else 'Down' if a>=50>b else 'None')
    under.append('True' if a>=50>b else 'False')
sma=rolling(x,3)
rows=list(zip(range(1,len(x)+1),x,y,sma,e3,e5,m,sig,hist,rsi,norm,k,d,cross,under))
with (root/'Expected_Indicator_Values.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['Index','Price','Comparison','SMA3','EMA3','EMA5','MACD','Signal','Histogram','RSI5','Normalized_RSI','K3','D3','Crossover','Crossunder']);w.writerows(rows)
# Regression follows the exact inclusive subset [n-length+offset:n-offset].
start=max(1,len(x)-7+1);end=min(len(x),len(x)-1);z=x[start-1:end]
t=list(range(1,len(z)+1))
slope=(sum(a*b for a,b in zip(t,z))-sum(t)*sum(z)/len(z))/(sum(a*a for a in t)-sum(t)**2/len(z))
intercept=mean(z)-slope*mean(t)
with (root/'Expected_Scalar_Values.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['Metric','Expected']);w.writerows([['Population_SD',pstdev(x)],['Regression_Slope',slope],['Regression_Intercept',intercept]]+[(f'Prediction_{i}',slope*i+intercept) for i in t])
print('Independent reference tables generated; R execution is a separate verification step.')
print('SMA3 first:',sma[2], 'EMA3 second:',e3[1], 'RSI5 first:',rsi[5])
print('Population SD:',pstdev(x),'regression slope:',slope,'intercept:',intercept)
print('Last K/D:', k[-1],d[-1])
