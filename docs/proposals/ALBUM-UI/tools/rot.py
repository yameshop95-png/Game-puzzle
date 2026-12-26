# Loads the page N times in one WebView (same storage) and prints which painting the home shows each time.
import sys, gi
gi.require_version('Gtk', '3.0'); gi.require_version('WebKit2', '4.1')
from gi.repository import Gtk, WebKit2, GLib
url, n = sys.argv[1], int(sys.argv[2]); count = [0]
win = Gtk.OffscreenWindow(); win.set_default_size(440, 821)
wv = WebKit2.WebView(); s = wv.get_settings(); s.set_enable_write_console_messages_to_stdout(True)
wv.set_size_request(440, 821); win.add(wv); win.show_all()
JS = "console.log('TURN', document.getElementById('h-title').textContent, '|', (function(){try{return localStorage.getItem('pf-home-turn')}catch(e){return 'no-storage'}})())"
def after(*a):
    count[0] += 1
    if count[0] >= n: GLib.timeout_add(300, Gtk.main_quit)
    else: wv.reload()
    return False
def loaded(v, ev):
    if ev == WebKit2.LoadEvent.FINISHED:
        GLib.timeout_add(1200, lambda: (wv.evaluate_javascript(JS, -1, None, None, None, None, None), GLib.timeout_add(300, after), False)[2])
wv.connect('load-changed', loaded); wv.load_uri(url)
GLib.timeout_add(60000, Gtk.main_quit); Gtk.main()
