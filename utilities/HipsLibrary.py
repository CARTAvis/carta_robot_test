"""A server on this computer that takes the place of the online HiPS service.

The backend asks the service over HTTPS. libcurl sends the requests to the proxy in the environment variable "https_proxy", so the
server is a proxy that answers the requests itself instead of forwarding them. Nothing is sent to the internet.
"""

import http.server
import ssl
import subprocess
import tempfile
import threading
import urllib.parse
from pathlib import Path

from robot.api import logger
from robot.api.deco import keyword

HOST = "alasky.cds.unistra.fr"


class _Handler(http.server.BaseHTTPRequestHandler):
    def do_CONNECT(self):
        self.server.hosts.append(self.path)
        self.send_response(200, "Connection established")
        self.end_headers()
        # the encrypted request follows on the same connection. The FITS library of the backend first refuses the certificate of this server,
        # and then connects again without checking it
        try:
            self.connection = self.server.context.wrap_socket(self.connection, server_side=True)
        except ssl.SSLError:
            return
        self.rfile = self.connection.makefile("rb", self.rbufsize)
        self.wfile = self.connection.makefile("wb", 0)
        self.close_connection = False

    def do_GET(self):
        url = urllib.parse.urlsplit(self.path)
        self.server.requests.append(dict(urllib.parse.parse_qsl(url.query)))
        status, content = self.server.reply
        self.send_response(status)
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def do_HEAD(self):
        self.send_response(self.server.reply[0])
        self.end_headers()

    def log_message(self, *args):
        pass


class HipsLibrary:
    ROBOT_LIBRARY_SCOPE = "TEST"

    def __init__(self):
        self._server = None

    @keyword
    def start_hips_server(self):
        """Start the server, and return the address for the variable "https_proxy"."""
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        with tempfile.TemporaryDirectory() as folder:
            key, certificate = f"{folder}/key.pem", f"{folder}/certificate.pem"
            command = ["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1", "-subj", f"/CN={HOST}"]
            subprocess.run([*command, "-keyout", key, "-out", certificate], check=True, capture_output=True)
            context.load_cert_chain(certificate, key)
        # the system selects a free port
        server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), _Handler)
        server.daemon_threads = True
        server.context, server.hosts, server.requests, server.reply = context, [], [], (404, b"")
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self._server = server
        return f"http://127.0.0.1:{server.server_port}"

    @keyword
    def stop_hips_server(self):
        if self._server:
            self._server.shutdown()
            self._server.server_close()
            self._server = None

    @keyword
    def set_hips_reply(self, status, path=None):
        """Answer the next requests with an HTTP status and the content of a file."""
        self._server.reply = (int(status), Path(path).read_bytes() if path else b"")

    @keyword
    def get_hips_requests(self):
        """Return the parameters of the requests since the last call of this keyword."""
        requests, self._server.requests = self._server.requests, []
        hosts, self._server.hosts = self._server.hosts, []
        logger.info(f"The requests to {hosts} are {requests}")
        return requests
