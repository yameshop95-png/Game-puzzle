# Test server for the opening logo. This machine's browser has no H.264 decoder, so a request for the intro's .mp4
# gets a VP9/Opus copy made from it (test only, never published), with byte ranges as a phone's browser asks for them.
# With REWRITE=1 the page's splash.js asks for intro/zz-test.webm instead, since this browser decides by the name.
# Usage: splsrv.py DIR PORT WEBM FAIL_RE SLOW_RE DELAY   (FAIL_RE paths get 404; SLOW_RE paths wait DELAY s first)
import sys, re, os, time, http.server, socketserver
d, port, webm = sys.argv[1], int(sys.argv[2]), sys.argv[3]
fail = re.compile(sys.argv[4]) if len(sys.argv) > 4 and sys.argv[4] else None
slow = re.compile(sys.argv[5]) if len(sys.argv) > 5 and sys.argv[5] else None
delay = float(sys.argv[6]) if len(sys.argv) > 6 else 0
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(s, *a, **k): super().__init__(*a, directory=d, **k)
    def log_message(s, f, *a): sys.stderr.write('%s %s\n' % (time.strftime('%H:%M:%S'), f % a))
    def end_headers(s): s.send_header('Cache-Control', 'no-store'); super().end_headers()
    def do_GET(s):
        p = s.path.split('?')[0]
        if fail and fail.search(p): s.send_error(404); return
        if slow and slow.search(p): time.sleep(delay)
        if p == '/js/splash.js' and os.environ.get('REWRITE') == '1':
            b = open(os.path.join(d, 'js/splash.js'), 'rb').read().replace(b'intro/paperfoxtail-intro-v11@2x.mp4', b'intro/zz-test.webm')
            s.send_response(200); s.send_header('Content-Type', 'text/javascript'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b); return
        if p == '/zz-rot.html':   # test only: the draft in a frame of a given size, to turn it like a tablet
            from urllib.parse import urlsplit, parse_qs
            a = parse_qs(urlsplit(s.path).query); w = int(a.get('w', ['800'])[0]); h = int(a.get('h', ['1280'])[0]); qq = a.get('q', [''])[0]
            b = ('<!DOCTYPE html><html><body style="margin:0;background:#000"><iframe id="f" src="index.html?%s" style="border:0;display:block;width:%dpx;height:%dpx"></iframe></body></html>' % (qq, w, h)).encode()
            s.send_response(200); s.send_header('Content-Type', 'text/html'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b); return
        if p.startswith('/zz-frames/'):
            b = open('/tmp/intro/frames/' + os.path.basename(p), 'rb').read()
            s.send_response(200); s.send_header('Content-Type', 'image/jpeg'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b); return
        if p.endswith('.mp4') or p.endswith('zz-test.webm'):
            data = open(webm, 'rb').read(); n = len(data); a, b = 0, n - 1
            m = re.match(r'bytes=(\d*)-(\d*)', s.headers.get('Range', '') or '')
            if m:
                if m.group(1): a = int(m.group(1))
                if m.group(2): b = min(int(m.group(2)), n - 1)
                s.send_response(206); s.send_header('Content-Range', 'bytes %d-%d/%d' % (a, b, n))
            else: s.send_response(200)
            s.send_header('Content-Type', 'video/webm'); s.send_header('Accept-Ranges', 'bytes')
            s.send_header('Content-Length', str(b - a + 1)); s.end_headers()
            try: s.wfile.write(data[a:b + 1])
            except (BrokenPipeError, ConnectionResetError): pass
            return
        super().do_GET()
class T(socketserver.ThreadingMixIn, http.server.HTTPServer): daemon_threads = True
T(('127.0.0.1', port), H).serve_forever()
