"""Exercise the existing host against scripted UART frames without a COM port."""
import contextlib
import io
import pathlib
import queue
import runpy
import sys
import threading
import types
from unittest.mock import patch

root = pathlib.Path(__file__).resolve().parents[2]
serial = types.ModuleType("serial")
serial.tools = types.ModuleType("serial.tools")
serial.tools.list_ports = types.ModuleType("serial.tools.list_ports")
serial.SerialException = type("SerialException", (Exception,), {})
modules = {
    "serial": serial,
    "serial.tools": serial.tools,
    "serial.tools.list_ports": serial.tools.list_ports,
    "winsound": types.ModuleType("winsound"),
}
tones = []
modules["winsound"].Beep = lambda frequency, duration: tones.append((frequency, duration))


class MockPort:
    def __init__(self, incoming, stop):
        self.incoming = iter(incoming)
        self.stop = stop
        self.writes = []

    def read(self, size):
        assert size == 1
        value = next(self.incoming, None)
        if value is None:
            self.stop.set()
            return b""
        return bytes([value])

    def write(self, frame):
        self.writes.append(frame)

    def flush(self):
        pass


with patch.dict(sys.modules, modules):
    host = runpy.run_path(str(root / "host/morse_interface.py"))

stop = threading.Event()
port = MockPort(bytes.fromhex("B1 53 4F 53 20 35 3F B2 A1 01 02 00 00 07 03 A2"), stop)
with contextlib.redirect_stdout(io.StringIO()):
    assert host["send_english"](port, "a z")
    assert host["send_english"](port, "A" * 32)
    for invalid in ("A" * 33, "A1", "A!", "  "):
        assert not host["send_english"](port, invalid)
assert port.writes == [b"\x02A Z\x03", b"\x02" + b"A" * 32 + b"\x03"]
print("PASS: uppercase normalization, invalid-input checks, 32-byte limit, and request framing")

events = queue.Queue()
host["receive_messages"](port, events, stop)
assert events.get_nowait() == ("ascii", "SOS 5?")
kind, pairs = events.get_nowait()
assert kind == "morse" and pairs == [(1, 2), (0, 0), (7, 3)] and events.empty()
assert host["format_morse"](pairs) == ".- / ---"
print("PASS: ASCII and Morse frame parsing, multiple frames, and formatting")

with patch("time.sleep") as sleep, contextlib.redirect_stdout(io.StringIO()):
    host["play_morse"](".- . / -")
assert tones == [(600, 150), (600, 450), (600, 150), (600, 450)]
assert [call.args[0] for call in sleep.call_args_list] == [0.15, 0.45, 1.05]
print("PASS: mocked tone frequency, duration, and symbol/letter/word gaps")
