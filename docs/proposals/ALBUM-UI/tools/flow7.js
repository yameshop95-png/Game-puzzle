// Click-through of every screen as a player who has not bought the pack.
// Open the page with ?still=1&pick=8: painting 8 (landmarks_1_02) is one of the two free prints of its theme,
// so it can be played without the pack. The script reads the painting on the home screen from the page.
(function(){
var L=[],st=document.getElementById('stage'),NOW=document.getElementById('pick').value,room;
function vis(){return [].filter.call(document.querySelectorAll('.screen'),function(s){return !s.hidden}).map(function(s){return s.id}).join('+')}
function log(n){L.push(n+':'+st.dataset.screen+'/'+vis())}
function cl(sel){var e=typeof sel==='string'?document.querySelector(sel):sel; if(!e){L.push('MISSING '+sel);return} e.click()}
function tx(id){return (document.getElementById(id)||{}).textContent}
function toast(n){return ((document.getElementById('toast')||{}).textContent||'').slice(0,n)}
function locked(){return document.getElementById('home').classList.contains('locked')}
window.onerror=function(m){L.push('ERR '+m)};
var t=0; function at(d,f){t+=d; setTimeout(f,t)}
at(100,function(){log('start'); L.push('home='+tx('h-eyebrow')+' / '+tx('h-title')+' / '+tx('h-by')+' locked='+locked()+' button='+tx('h-cta')); cl('.archive')});
at(900,function(){log('archive>wall'); room=document.querySelector('#rooms [aria-current]').dataset.room; L.push('room='+tx('w-name')+' nowleaf='+document.querySelectorAll('.nowleaf').length+' nowlit='+!!document.querySelector('.wt.lit[data-id="'+NOW+'"]')+' lit='+document.querySelectorAll('.wt.lit').length+' dim='+document.querySelectorAll('.wt.dim').length); cl('#rooms [data-room="'+(room==='0'?'1':'0')+'"]')});
at(500,function(){L.push('room='+tx('w-name')); cl('#rooms [data-room="'+room+'"]')});
at(500,function(){cl('.wt.dim')});
at(300,function(){L.push('locked tile toast='+toast(18)); cl([].filter.call(document.querySelectorAll('.wt.lit'),function(e){return e.dataset.id!==NOW})[0])});
at(900,function(){log('other>view'); L.push('view='+tx('v-title').slice(0,30)); cl('[data-act="jigsaw"]')});
at(300,function(){log('other-jigsaw'); L.push('toast='+toast(40)); cl('[data-act="back-wall"]')});
at(900,function(){log('back>wall'); cl('.wt[data-id="'+NOW+'"]')});
at(900,function(){log('now>view'); L.push('view='+tx('v-title').slice(0,30)+' img='+document.getElementById('v-img').naturalWidth); cl('[data-act="jigsaw"]')});
at(900,function(){log('jigsaw>play'); L.push('play='+tx('p-name')+' / '+tx('p-sub')+' menu='+!!document.getElementById('p-menu')+' back='+!!document.getElementById('p-back')+' restart='+!!document.getElementById('p-restart')); var n=0; var iv=setInterval(function(){var s=document.querySelector('#well .slot'); if(s){s.click(); n++} else {clearInterval(iv); L.push('placed='+n)}},140)});
at(3900,function(){log('after-place'); L.push('story='+tx('s-title').slice(0,30)+' / '+tx('s-by')+' / '+tx('s-text').slice(0,24)); cl('#skip')});
at(1500,function(){L.push('end='+getComputedStyle(document.getElementById('s-end')).display); cl('#s-end [data-act="next"]')});
at(500,function(){log('next painting, not bought'); L.push('toast='+toast(60)+' top buttons on the finished screen='+(getComputedStyle(document.getElementById('p-menu')).visibility!=='hidden')); cl('#s-end [data-act="themes"]')});
at(800,function(){log('back>wall'); L.push('room='+tx('w-name')); cl('[data-act="home"]')});
at(800,function(){log('wall>home'); L.push('pieces='+document.querySelectorAll('#puz .hp').length+' fly='+document.querySelectorAll('.lastfly').length); cl('#replay')});
at(1500,function(){log('next turn'); L.push('home='+tx('h-eyebrow')+' / '+tx('h-title')+' locked='+locked()+' button='+tx('h-cta')+' store='+(function(){try{return localStorage.getItem('pf-home-turn')}catch(e){return 'x'}})()); document.getElementById('pick').value='space_1_25'; document.getElementById('pick').dispatchEvent(new Event('change'))});
at(4800,function(){L.push('picked='+tx('h-title')+' locked='+locked()+' intro='+st.className); cl('.cta')});
at(500,function(){log('store button'); L.push('toast='+toast(60)); cl('[data-pack="1"]')});
at(300,function(){L.push('bought: locked='+locked()+' button='+tx('h-cta')); cl('.cta')});
at(2300,function(){log('continue>play'); L.push('play='+tx('p-name')+' / '+tx('p-sub')+' board='+document.getElementById('peek').src.split('/').pop()); console.log('FLOW '+L.join(' | '))});
})()
