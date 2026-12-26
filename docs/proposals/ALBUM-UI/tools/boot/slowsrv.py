# A test server for the draft: serves DIR on PORT; paths matching SLOW are sent after DELAY seconds, paths matching
# FAIL get 404. Logs every request with its size. Usage: slowsrv.py DIR PORT SLOW_RE DELAY FAIL_RE
import sys, re, time, os, http.server, socketserver
d, port, slow, delay, fail = sys.argv[1], int(sys.argv[2]), re.compile(sys.argv[3]), float(sys.argv[4]), re.compile(sys.argv[5])
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(s, *a, **k): super().__init__(*a, directory=d, **k)
    def send_head(s):
        p = s.path.split('?')[0]
        if fail.pattern and fail.search(p): s.send_error(404); return None
        if slow.pattern and slow.search(p): time.sleep(delay)
        return super().send_head()
    def end_headers(s): s.send_header('Cache-Control', 'no-store'); super().end_headers()
class T(socketserver.ThreadingMixIn, http.server.HTTPServer): daemon_threads = True
T(('127.0.0.1', port), H).serve_forever()
