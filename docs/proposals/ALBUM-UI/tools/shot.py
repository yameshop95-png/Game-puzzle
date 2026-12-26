# Screenshot helper: WebKitGTK offscreen. Usage: shot.py URL W H out.png [wait_ms] [js]
import sys, gi
gi.require_version('Gtk', '3.0'); gi.require_version('WebKit2', '4.1')
from gi.repository import Gtk, WebKit2, GLib
url, w, h, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
wait = int(sys.argv[5]) if len(sys.argv) > 5 else 2500
js = sys.argv[6] if len(sys.argv) > 6 else ''
zoom = float(sys.argv[7]) if len(sys.argv) > 7 else 1.0
w = int(w * zoom); h = int(h * zoom)
win = Gtk.OffscreenWindow(); win.set_default_size(w, h)
wv = WebKit2.WebView(); s = wv.get_settings()
s.set_allow_file_access_from_file_urls(True); s.set_enable_write_console_messages_to_stdout(True)
wv.set_zoom_level(zoom); wv.set_size_request(w, h); win.add(wv); win.show_all()
def done(obj, res):
    surf = wv.get_snapshot_finish(res); surf.write_to_png(out); Gtk.main_quit()
def snap():
    wv.get_snapshot(WebKit2.SnapshotRegion.VISIBLE, WebKit2.SnapshotOptions.NONE, None, done); return False
def ran(obj, res, *a):
    try: wv.evaluate_javascript_finish(res)
    except Exception as e: print('jsErr', e)
    GLib.timeout_add(wait, snap)
def loaded(v, ev):
    if ev == WebKit2.LoadEvent.FINISHED:
        if js: GLib.timeout_add(900, lambda: (wv.evaluate_javascript(js, -1, None, None, None, ran, None), False)[1])
        else: GLib.timeout_add(wait, snap)
wv.connect('load-changed', loaded); wv.load_uri(url)
GLib.timeout_add(30000, Gtk.main_quit); Gtk.main()
