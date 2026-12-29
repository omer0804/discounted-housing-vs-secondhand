const fs=require('fs'),path=require('path'),{calculate,distance}=require('./model.js');
const data=JSON.parse(fs.readFileSync(path.join(__dirname,'data.json'),'utf8'));
const root=process.argv[2];
function rows(file){return fs.readFileSync(path.join(root,file),'utf8').replace(/^\uFEFF/,'').trim().split(/\r?\n/).slice(1).map(l=>l.split(','));}
let count=0,err=0;
function check(file,budget,rent,rentGrowth){
 for(const [city,y,w,a,b,gap] of rows(file)){
  const s={city,year:+y,wait:+w,equity:400000,budget,rent,rentGrowth,size:100,discount:.29};
  const res=calculate(data,s);
  for(const [got,expected] of [[res.nwA,a],[res.nwB,b],[res.gap,gap]]){
   const want=expected===''?null:+expected;
   if(want===null||got===null){if(want!==got)throw Error(JSON.stringify({s,got,want}));}
   else {err=Math.max(err,Math.abs(got-want));if(Math.abs(got-want)>1)throw Error(JSON.stringify({s,got,want}));}
  }
  if(res.parts&&Math.abs(res.parts.reduce((a,b)=>a+b,0)-res.gap)>1e-6)throw Error('waterfall mismatch');
  count++;
 }
}
check('tests/baseline_default_profile_2026-12-27.csv',6000,4500,.04);
check('tests/results/01_groups_readme_rent_4500_2026-12-27.csv',9000,4500,.02);
check('tests/results/01_groups_readme_rent_6500_2026-12-27.csv',9000,6500,.02);
let cross=0;
for(const [city,y,bCity,dist,adv] of rows('tests/results/03_nearby_cities_2026-12-27.csv')){
 const s={city,year:+y,wait:4,equity:400000,budget:9000,rent:4500,rentGrowth:.02,size:100,discount:.29};
 const res=calculate(data,s,bCity);
 if(res.gap===null||Math.abs(-res.gap-(+adv))>1||Math.abs(distance(data,city,bCity)-(+dist))>.11)throw Error(JSON.stringify({city,y,bCity,dist,adv,res}));
 cross++;
}
console.log('Passed:',count,'same-city records,',cross,'cross-city records; max absolute error NIS:',err);
