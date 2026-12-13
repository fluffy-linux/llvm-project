# RUN: %{python} %s
#
# END.
#
# lit.util.which and whichTools with wildcard PATH elements, where glob()
# takes search lists (posix.GLOB_PATHS: Fluffy's glibc).

import os
import tempfile
import unittest

import lit.util


@unittest.skipIf(lit.util._GLOB_PATHS is None, "glob() takes no search lists here")
class TestWildcardPath(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        t = self.tmp.name
        for exe in ("p1/bin/tool", "p2/bin/tool", "p2/bin/tool2", "p2/bin/tool3", "b/tool3", "b/tool4"):
            path = os.path.join(t, exe)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w") as f:
                f.write("")
            os.chmod(path, 0o755)
        self.path = os.pathsep.join(
            [os.path.join(t, "*", "bin"), os.path.join(t, "*", "none"), os.path.join(t, "b")]
        )

    def tearDown(self):
        self.tmp.cleanup()

    def test_which(self):
        t = self.tmp.name
        self.assertEqual(lit.util.which("tool", self.path), os.path.join(t, "p1", "bin", "tool"))
        self.assertEqual(lit.util.which("tool2", self.path), os.path.join(t, "p2", "bin", "tool2"))
        self.assertEqual(lit.util.which("tool3", self.path), os.path.join(t, "p2", "bin", "tool3"))
        self.assertEqual(lit.util.which("tool4", self.path), os.path.join(t, "b", "tool4"))
        self.assertIsNone(lit.util.which("missing", self.path))

    def test_which_tools(self):
        t = self.tmp.name
        self.assertEqual(lit.util.whichTools(["tool", "tool2"], self.path), os.path.join(t, "p2", "bin"))
        self.assertIsNone(lit.util.whichTools(["tool", "missing"], self.path))


if __name__ == "__main__":
    unittest.main(verbosity=2)
