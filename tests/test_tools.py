#!/usr/bin/python3
# SPDX-License-Identifier: BSD-3-Clause
"""Unit tests for the tools in tools/ (no root, no device needed)."""
import base64
import configparser
import importlib.machinery
import importlib.util
import os
import struct
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.join(HERE, "..", "tools")


def load(name):
    loader = importlib.machinery.SourceFileLoader(name.replace("-", "_"), os.path.join(TOOLS, name))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    mod = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    loader.exec_module(mod)
    return mod


class SetClientIdTest(unittest.TestCase):
    def run_tool(self, *args):
        return subprocess.run([sys.executable, "-I", os.path.join(TOOLS, "microsoft-mail-set-client-id"), *args],
                              capture_output=True, text=True)

    def test_roundtrip(self):
        cid = "01234567-89ab-cdef-0123-456789abcdef"
        with tempfile.TemporaryDirectory() as d:
            out = os.path.join(d, "x.ini")
            r = self.run_tool(cid, out)
            self.assertEqual(r.returncode, 0, r.stderr)
            cp = configparser.RawConfigParser()
            cp.optionxform = str
            cp.read(out)
            ps = "microsoft-mail/microsoft-mail-email"
            self.assertEqual(cp["encoding"][ps + "/scheme"], "xor")
            key = cp["encoding"][ps + "/key"].encode()
            enc = base64.b64decode(cp["encodedkeys"][ps + "/client_id"])
            dec = bytes(b ^ key[i % len(key)] for i, b in enumerate(enc)).decode()
            self.assertEqual(dec, cid)
            self.assertNotIn(0, enc)

    def test_rejects_non_guid(self):
        with tempfile.TemporaryDirectory() as d:
            self.assertNotEqual(self.run_tool("not-a-guid", os.path.join(d, "x.ini")).returncode, 0)


class PatchTimeoutsTest(unittest.TestCase):
    def setUp(self):
        self.m = load("patch-jolla-signon-timeouts")

    def test_mov_encoding_roundtrip(self):
        m = self.m
        site = (0, 4, 2)
        for ms in (300000, 600000, 1800000, 3600000, 60000000):
            data = m.write_ms(bytes(8), [site], ms)
            self.assertEqual(m.decode_ms(data, site), ms)

    def test_known_original_encoding(self):
        # 600000 = 0x927c0: movz w2,#0x27c0 ; movk w2,#0x9,lsl #16
        m = self.m
        data = m.write_ms(bytes(8), [(0, 4, 2)], 600000)
        self.assertEqual(struct.unpack("<2I", data), (0x5284F802, 0x72A00122))

    def test_unknown_build_is_refused(self):
        m = self.m
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "lib.so")
            with open(path, "wb") as f:
                f.write(os.urandom(0x10000))
            t = dict(m.TARGETS[1], path=path)
            with self.assertRaises(SystemExit):
                m.load_original(t)


if __name__ == "__main__":
    unittest.main(verbosity=2)
