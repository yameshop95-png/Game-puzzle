# Like shot.py, but takes pictures at fixed times after the load starts (no wait for the load to finish).
# Usage: shot2.py URL W H outprefix t1,t2,... [zoom]
import sys, gi
gi.require_version('Gtk', '3.0'); gi.require_version('WebKit2', '4.1')
from gi.repository import Gtk, WebKit2, GLib
url, w, h, out, ts = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], [int(x) for x in sys.argv[5].split(',')]
zoom = float(sys.argv[6]) if len(sys.argv) > 6 else 1.0
win = Gtk.OffscreenWindow(); win.set_default_size(int(w * zoom), int(h * zoom))
wv = WebKit2.WebView(); s = wv.get_settings(); s.set_enable_write_console_messages_to_stdout(True)
wv.set_zoom_level(zoom); wv.set_size_request(int(w * zoom), int(h * zoom)); win.add(wv); win.show_all()
left = [len(ts)]
def snap(t):
    def done(obj, res):
        try: wv.get_snapshot_finish(res).write_to_png(f'{out}-{t}.png'); print('shot', t, flush=True)
        except Exception as e: print('shotErr', t, e, flush=True)
        left[0] -= 1
        if not left[0]: Gtk.main_quit()
    wv.get_snapshot(WebKit2.SnapshotRegion.VISIBLE, WebKit2.SnapshotOptions.NONE, None, done); return False
for t in ts: GLib.timeout_add(t, snap, t)
wv.load_uri(url); GLib.timeout_add(max(ts) + 8000, Gtk.main_quit); Gtk.main()
