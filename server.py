#!/usr/bin/env python3
"""
AA Explorer - Local Dev Server with API Proxy
Solves CORS by proxying /api/v2/* to artificialanalysis.ai
Usage:  python3 server.py
Then open: http://localhost:8000
"""

import http.server
import json
import ssl
import urllib.request
import urllib.error
import urllib.parse
import os

PORT = 8001
UPSTREAM = "https://artificialanalysis.ai"
STATIC_DIR = os.path.dirname(os.path.abspath(__file__))


class CORSProxyHandler(http.server.SimpleHTTPRequestHandler):
    """Serves static files and proxies /api/v2/* with CORS headers."""

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=STATIC_DIR, **kwargs)
    

    def end_headers(self):
        """Browser/HTTP cache ko kabhi bhi data store karne na dein."""
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
        self.send_header("Pragma", "no-cache")
        self.send_header("Expires", "0")
        super().end_headers()

    def send_head(self):
        """304 ki jagah hamesha poora fresh response bhejein."""
        for h in ("If-Modified-Since", "If-None-Match"):
            if h in self.headers:
                del self.headers[h]
        return super().send_head()


    def do_OPTIONS(self):
        """Handle preflight CORS requests."""
        self.send_response(204)
        self._cors_headers()
        self.end_headers()

    def do_GET(self):
        if self.path.startswith("/api/v2/"):
            self._proxy_request("GET")
        else:
            super().do_GET()

    def do_POST(self):
        if self.path.startswith("/api/v2/"):
            self._proxy_request("POST")
        else:
            self.send_error(405, "Method Not Allowed")

    def _proxy_request(self, method):
        """Forward request to upstream API and return response with CORS."""
        # _aa_ts sirf browser cache todne ke liye hai, upstream ko na bhejein
        parsed = urllib.parse.urlsplit(self.path)
        query = [(k, v) for k, v in urllib.parse.parse_qsl(parsed.query, keep_blank_values=True)
                 if k != "_aa_ts"]
        clean_path = urllib.parse.urlunsplit(
            ("", "", parsed.path, urllib.parse.urlencode(query), "")
        )
        upstream_url = UPSTREAM + clean_path

        # Gather request headers to forward
        headers = {}
        if "x-api-key" in self.headers:
            headers["x-api-key"] = self.headers["x-api-key"]
        if "Content-Type" in self.headers:
            headers["Content-Type"] = self.headers["Content-Type"]

        # Read POST body if present
        body = None
        if method == "POST":
            content_length = int(self.headers.get("Content-Length", 0))
            if content_length > 0:
                body = self.rfile.read(content_length)

        # Build upstream request (with SSL context for HTTPS)
        req = urllib.request.Request(
            upstream_url,
            data=body,
            headers=headers,
            method=method
        )

        ctx = ssl.create_default_context()

        try:
            with urllib.request.urlopen(req, context=ctx, timeout=30) as resp:
                resp_body = resp.read()
                self.send_response(resp.status)
                self._cors_headers()
                self.send_header("Content-Type", resp.headers.get("Content-Type", "application/json"))
                self.send_header("Content-Length", str(len(resp_body)))
                self.end_headers()
                self.wfile.write(resp_body)

        except urllib.error.HTTPError as e:
            resp_body = e.read()
            self.send_response(e.code)
            self._cors_headers()
            self.send_header("Content-Type", e.headers.get("Content-Type", "application/json"))
            self.send_header("Content-Length", str(len(resp_body)))
            self.end_headers()
            self.wfile.write(resp_body)

        except Exception as e:
            error_body = json.dumps({"error": str(e)}).encode()
            self.send_response(502)
            self._cors_headers()
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(error_body)))
            self.end_headers()
            self.wfile.write(error_body)

    def _cors_headers(self):
        """Add CORS headers to every response."""
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "x-api-key, Content-Type")
        self.send_header("Access-Control-Max-Age", "86400")

    def log_message(self, fmt, *args):
        """Clean logging."""
        print("  " + str(args[0]))


if __name__ == "__main__":
    print("")
    print("  AA Explorer dev server running at http://localhost:" + str(PORT))
    print("  Proxying /api/v2/* -> " + UPSTREAM + "/api/v2/*")
    print("  Press Ctrl+C to stop")
    print("")

    with http.server.HTTPServer(("0.0.0.0", PORT), CORSProxyHandler) as srv:
        try:
            srv.serve_forever()
        except KeyboardInterrupt:
            print("")
            print("  Server stopped.")
