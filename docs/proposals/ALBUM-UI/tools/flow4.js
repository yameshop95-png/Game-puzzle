// Click-through of every screen. Open the page with ?still=1&pick=1: the script follows painting 1
// (landscapes_1_13) as the one in progress, so with another painting on the home screen the Jigsaw steps are skipped.
(function(){
var L=[],st=document.getElementById('stage');
function vis(){return [].filter.call(document.querySelectorAll('.screen'),function(s){return !s.hidden}).map(function(s){return s.id}).join('+')}
function log(n){L.push(n+':'+st.dataset.screen+'/'+vis())}
function cl(sel){var e=document.querySelector(sel); if(!e){L.push('MISSING '+sel);return} e.click()}
function tx(id){return (document.getElementById(id)||{}).textContent}
window.onerror=function(m){L.push('ERR '+m)};
var t=0; function at(d,f){t+=d; setTimeout(f,t)}
at(100,function(){log('start'); L.push('home='+tx('h-eyebrow')+' / '+tx('h-title')+' / '+tx('h-by')); cl('.archive')});
at(900,function(){log('archive>wall'); L.push('room='+tx('w-name')+' nowleaf='+document.querySelectorAll('.nowleaf').length+' nowlit='+!!document.querySelector('.wt.lit[data-id="landscapes_1_13"]')); cl('#rooms [data-room="4"]')});
at(500,function(){L.push('room='+tx('w-name')); cl('#rooms [data-room="1"]')});
at(500,function(){cl('.wt[data-id="landscapes_1_05"]')});
at(300,function(){L.push('toast='+((document.getElementById('toast')||{}).textContent||'').slice(0,18)); cl('.wt[data-id="landscapes_1_02"]')});
at(900,function(){log('other>view'); L.push('view='+tx('v-title')); cl('[data-act="jigsaw"]')});
at(300,function(){log('other-jigsaw'); L.push('toast='+((document.getElementById('toast')||{}).textContent||'').slice(0,40)); cl('[data-act="back-wall"]')});
at(900,function(){log('back>wall'); cl('.wt[data-id="landscapes_1_13"]')});
at(900,function(){log('now>view'); L.push('view='+tx('v-title').slice(0,30)+' img='+document.getElementById('v-img').naturalWidth); cl('[data-act="jigsaw"]')});
at(900,function(){log('jigsaw>play'); L.push('play='+tx('p-name')+' / '+tx('p-sub')); var n=0; var iv=setInterval(function(){var s=document.querySelector('#well .slot'); if(s){s.click(); n++} else {clearInterval(iv); L.push('placed='+n)}},140)});
at(4200,function(){log('after-place'); L.push('story='+tx('s-title').slice(0,30)+' / '+tx('s-by')+' / '+tx('s-text').slice(0,24)); cl('#skip')});
at(1500,function(){L.push('end='+getComputedStyle(document.getElementById('s-end')).display); cl('#s-end [data-act="themes"]')});
at(800,function(){log('themes>wall'); L.push('room='+tx('w-name')); cl('.sealbtn')});
at(800,function(){log('seal>home'); L.push('pieces='+document.querySelectorAll('#puz .hp').length+' fly='+document.querySelectorAll('.lastfly').length); cl('#replay')});
at(1500,function(){log('next'); L.push('home='+tx('h-eyebrow')+' / '+tx('h-title')+' store='+(function(){try{return localStorage.getItem('pf-home-turn')}catch(e){return 'x'}})()); cl('#replay')});
at(1500,function(){L.push('home='+tx('h-title')); document.getElementById('pick').value='space_1_25'; document.getElementById('pick').dispatchEvent(new Event('change'))});
at(5500,function(){L.push('picked='+tx('h-title')+' intro='+st.className); cl('.cta')});
at(2200,function(){log('continue>play'); L.push('play='+tx('p-name')+' / '+tx('p-sub')+' board='+document.getElementById('peek').src.split('/').pop()); console.log('FLOW '+L.join(' | '))});
})()
