// Port of Projects.tmdl; values in nominal NIS, annual historical interest.
function calculate(data, s, bCity=s.city, wait=s.wait) {
  const {city,year,equity:E,budget:M,rent:R,rentGrowth:g,size:S,discount:d}=s;
  const group=data.groups.find(x=>x[0]===city && x[1]===year);
  if(!group || wait<1 || year+wait>2024) return null;
  const market=(c,y)=>data.market[c]?.[y];
  const bOK=Array.from({length:wait+1},(_,i)=>market(bCity,year+i)?.[1]>=30).every(Boolean);
  const P0=group[2]*S, grant=group[3], VA=P0/(1-d), VB=market(bCity,year)?.[0]*S;
  const tax=p=>(data.tax[year]||[]).reduce((sum,[lo,hi,rate])=>sum+Math.max(0,Math.min(p,hi??p)-lo)*rate/100,0);
  const final=(c,v)=>v*market(c,year+wait)[0]/market(c,year)[0];
  const taxA=tax(P0), taxB=bOK?tax(VB):null, VWA=final(city,VA), VWB=bOK?final(bCity,VB):null;
  const payment=(i,n)=>i===0?1/n:i/(1-(1+i)**(-n));
  let balanceA=0,balanceB=bOK?Math.max(0,VB+taxB-E):0,loanB=balanceB;
  let payA=0,payB=0,maxA=0,maxB=0,rentTotal=0,cum=0.27*P0-grant+taxA,drawn=0,contract=0.27*P0;
  for(let t=1;t<=wait;t++){
    const i=data.rates[year+t]/1200,n=360-12*(t-1),pm=payment(i,n),q=(1+i)**12;
    const k=i===0?1-12*pm:q-pm*(q-1)/i;
    const flow=.63*P0/wait*data.index[year+t]/data.index[year]; cum+=flow;contract+=flow;
    const draw=Math.max(0,cum-E)-drawn;drawn+=draw;balanceA+=draw;
    const ma=pm*balanceA,mb=pm*balanceB; maxA=Math.max(maxA,ma);maxB=Math.max(maxB,mb);
    payA+=12*ma;payB+=12*mb;balanceA*=k;balanceB*=k;rentTotal+=12*R*(1+g)**(t-1);
  }
  const last=.10*P0*data.index[year+wait]/data.index[year];contract+=last;
  const total=cum+last, buildBalance=balanceA;
  balanceA+=Math.max(0,total-E)-drawn;
  const after=balanceA*payment(data.rates[year+wait]/1200,360-12*wait);
  const cashA=Math.max(0,E-total),cashB=bOK?Math.max(0,E-VB-taxB):null;
  const feasibleA=maxA<=M&&after<=M&&balanceA<=.75*VA;
  const feasibleB=bOK&&loanB<=.75*VB&&maxB<=M;
  const nwA=feasibleA?VWA-balanceA+cashA+12*M*wait-rentTotal-payA:null;
  const nwB=feasibleB?VWB-balanceB+cashB+12*M*wait-payB:null;
  const gap=nwA!==null&&nwB!==null?nwA-nwB:null;
  const interestA=payA-(drawn-buildBalance),interestB=bOK?payB-(loanB-balanceB):null;
  return {nwA,nwB,gap,feasibleA,feasibleB,bOK,P0,VB,VA,VWA,VWB,grant,contract,taxA,taxB,rentTotal,interestA,interestB,balanceA,balanceB,maxA,after,maxB,parts:gap===null?null:[VB-contract,grant,taxB-taxA,-rentTotal,interestB-interestA,VWA-VWB],count:group[4]};
}
function distance(data,a,b){
  const p=data.coords[a],q=data.coords[b];if(!p||!q)return null;
  const r=Math.PI/180,h=Math.sin((q[0]-p[0])*r/2)**2+Math.cos(p[0]*r)*Math.cos(q[0]*r)*Math.sin((q[1]-p[1])*r/2)**2;
  return 2*6371*Math.asin(Math.min(1,Math.sqrt(h)));
}
if(typeof module!=="undefined")module.exports={calculate,distance};
