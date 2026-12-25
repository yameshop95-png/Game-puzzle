# Timed pictures from the start of the load, for the opening logo. Usage: shot3.py URL W H outprefix t1,t2,... [zoom]
# Env: GESTURE=1 makes media wait for a tap (as a phone browser does with sound); RM=1 reports Reduce Motion on;
# SHIM=1[,__GESTURE,...] plays the video by its frames (vshim.js, test only); ACTS="ms:js;;ms:js" runs scripts at those times. The profile (and its localStorage) is XDG_DATA_HOME's.
import sys, os, gi
gi.require_version('Gtk', '3.0'); gi.require_version('WebKit2', '4.1')
from gi.repository import Gtk, WebKit2, GLib
url, w, h, out, ts = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], [int(x) for x in sys.argv[5].split(',') if x]
zoom = float(sys.argv[6]) if len(sys.argv) > 6 else 1.0
win = Gtk.OffscreenWindow(); win.set_default_size(int(w * zoom), int(h * zoom))
ucm = WebKit2.UserContentManager()
if os.environ.get('RM') == '1':
    ucm.add_script(WebKit2.UserScript.new(
        "(function(){var m=window.matchMedia.bind(window);window.matchMedia=function(q){if(/prefers-reduced-motion/.test(q))"
        "return{matches:true,media:q,addEventListener:function(){},removeEventListener:function(){},addListener:function(){},removeListener:function(){}};return m(q);};})();",
        WebKit2.UserContentInjectedFrames.ALL_FRAMES, WebKit2.UserScriptInjectionTime.START, None, None))
if os.environ.get('SHIM'):
    pre = ''.join('window.%s=true;' % f for f in os.environ.get('SHIM').split(',') if f and f != '1')
    ucm.add_script(WebKit2.UserScript.new(pre + open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'vshim.js')).read(),
        WebKit2.UserContentInjectedFrames.ALL_FRAMES, WebKit2.UserScriptInjectionTime.START, None, None))
if os.environ.get('INJ'):   # test only: a script run before the page's own, e.g. a style for a wider game frame
    ucm.add_script(WebKit2.UserScript.new(os.environ['INJ'], WebKit2.UserContentInjectedFrames.ALL_FRAMES, WebKit2.UserScriptInjectionTime.START, None, None))
wv = WebKit2.WebView.new_with_user_content_manager(ucm); s = wv.get_settings(); s.set_enable_write_console_messages_to_stdout(True)
s.set_media_playback_requires_user_gesture(os.environ.get('GESTURE') == '1')
wv.set_zoom_level(zoom); wv.set_size_request(int(w * zoom), int(h * zoom)); win.add(wv); win.show_all()
left = [len(ts)]
def snap(t):
    def done(obj, res):
        try: wv.get_snapshot_finish(res).write_to_png(f'{out}-{t}.png'); print('shot', t, flush=True)
        except Exception as e: print('shotErr', t, e, flush=True)
        left[0] -= 1
        if not left[0]: GLib.timeout_add(300, Gtk.main_quit)
    wv.get_snapshot(WebKit2.SnapshotRegion.VISIBLE, WebKit2.SnapshotOptions.NONE, None, done); return False
def act(js):
    def ran(o, r, *a):
        try: wv.evaluate_javascript_finish(r)
        except Exception as e: print('jsErr', e, flush=True)
    wv.evaluate_javascript(js, -1, None, None, None, ran, None); return False
for t in ts: GLib.timeout_add(t, snap, t)
for a in [x for x in os.environ.get('ACTS', '').split(';;') if x.strip()]:
    t, js = a.split(':', 1); GLib.timeout_add(int(t), act, js)
def rot(w2, h2):
    W2, H2 = int(w2 * zoom), int(h2 * zoom); wv.set_size_request(W2, H2); win.set_size_request(W2, H2); win.resize(W2, H2)
    print('rotated', w2, h2, flush=True); return False
for r in [x for x in os.environ.get('ROT', '').split(';') if x.strip()]:   # ROT="ms:W:H;ms:W:H" turns the window
    t, w2, h2 = r.split(':'); GLib.timeout_add(int(t), rot, int(w2), int(h2))
wv.load_uri(url); GLib.timeout_add((max(ts) if ts else 0) + 12000, Gtk.main_quit); Gtk.main()
