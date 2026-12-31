const $=id=>document.getElementById(id);
let logs=JSON.parse(localStorage.getItem('rizx_logs')||'[]');

function save(){
 localStorage.setItem('rizx_logs',JSON.stringify(logs));
 render();
}

function render(){
 $('total').textContent=logs.length;
 $('success').textContent=logs.filter(x=>x.status==='PASS').length;
 $('loglist').innerHTML=logs.length
  ? logs.map(x=>`<div>[${x.time}] ${x.id} — ${x.scenario} — ${x.status}</div>`).join('')
  : 'No activity yet.';
}

document.querySelectorAll('.nav').forEach(btn=>{
 btn.addEventListener('click',()=>{
  document.querySelectorAll('.nav,.page').forEach(x=>x.classList.remove('active'));
  btn.classList.add('active');
  $(btn.dataset.page).classList.add('active');
 });
});

$('run').addEventListener('click',()=>{
 const id=$('target').value.trim();
 const scenario=$('scenario').value;
 if(!/^[a-zA-Z0-9_-]{1,40}$/.test(id)){
  $('result').textContent='Invalid test ID.';
  return;
 }
 const pass=scenario==='normal'||scenario==='large'||scenario==='invalid'||scenario==='stress';
 const entry={
  id,
  scenario,
  status:pass?'PASS':'FAIL',
  time:new Date().toLocaleString('id-ID')
 };
 logs.unshift(entry);
 logs=logs.slice(0,100);
 save();
 $('result').textContent=`${scenario.toUpperCase()} — LOCAL TEST COMPLETED`;
});

$('clear').addEventListener('click',()=>{
 logs=[];
 save();
});

render();
