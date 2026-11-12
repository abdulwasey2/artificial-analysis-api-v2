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
import os

PORT = 8001
UPSTREAM = "https://artificialanalysis.ai"
STATIC_DIR = os.path.dirname(os.path.abspath(__file__))


class CORSProxyHandler(http.server.SimpleHTTPRequestHandler):
    """Serves static files and proxies /api/v2/* with CORS headers."""

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=STATIC_DIR, **kwargs)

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
        upstream_url = UPSTREAM + self.path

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
