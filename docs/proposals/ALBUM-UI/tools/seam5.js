(function(){
var L=[];
function diff(){ // compare the board canvas with the whole image drawn at the same size
  var c=document.getElementById('board'), w=c.width, h=c.height, im=document.getElementById('peek');
  var o=document.createElement('canvas'); o.width=w; o.height=h; var g=o.getContext('2d'); g.drawImage(im,0,0,w,h);
  var a=c.getContext('2d').getImageData(0,0,w,h).data, b=g.getImageData(0,0,w,h).data, mx=0, n=0;
  for(var i=0;i<a.length;i+=4){ var d=Math.max(Math.abs(a[i]-b[i]),Math.abs(a[i+1]-b[i+1]),Math.abs(a[i+2]-b[i+2])); if(d>mx) mx=d; if(d>6) n++; }
  return 'max='+mx+' px>6='+n+' of '+(w*h);
}
window.onerror=function(m){L.push('ERR '+m)};
window.__seam=function(tag){L.push(tag+': '+diff()+' done='+document.getElementById('play').classList.contains('is-done')); console.log('SEAM '+L.join(' | '))};
})()
