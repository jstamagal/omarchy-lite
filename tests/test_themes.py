"""Render every theme in a throwaway home and check what comes out.

Needs an installed omarchy-lite (it reuses the downloads). The empty runtime
dir keeps it away from the running desktop.
Run: XDG_RUNTIME_DIR=$(mktemp -d) python3 -m unittest discover tests
"""
import importlib.machinery
import importlib.util
import json
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

TOOL = Path(__file__).resolve().parent.parent
DOWNLOADS = Path.home() / ".local/share/omarchy-lite"

KDL = 'include "basic.kdl"\nwindow-rule { match app-id="keep-me-last"; }\n'


class Themes(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if (Path(os.environ.get("XDG_RUNTIME_DIR", "/run")) / "bus").exists():
            raise unittest.SkipTest("set XDG_RUNTIME_DIR to an empty folder, see the top of this file")
        cls.real_home = os.environ["HOME"]
        cls.home = Path(tempfile.mkdtemp())
        os.environ["HOME"] = str(cls.home)
        (cls.home / ".local/share").mkdir(parents=True)
        (cls.home / ".local/share/omarchy-lite").symlink_to(DOWNLOADS)
        for path, text in {"niri/config.kdl": KDL, "foot/foot.ini": "font=mono\n", "ghostty/config": "font-size = 14\n",
                           "kitty/kitty.conf": "font_size 12\n"}.items():
            (cls.home / ".config" / path).parent.mkdir(parents=True)
            (cls.home / ".config" / path).write_text(text)
        (cls.home / ".zshrc").write_text("true\n")
        loader = importlib.machinery.SourceFileLoader("omarchy_lite", str(TOOL / "omarchy-lite"))
        cls.lite = importlib.util.module_from_spec(importlib.util.spec_from_loader("omarchy_lite", loader))
        loader.exec_module(cls.lite)
        cls.lite.install_wiring()

    @classmethod
    def tearDownClass(cls):
        os.environ["HOME"] = cls.real_home
        shutil.rmtree(cls.home)

    def test_every_theme_renders_valid_configs(self):
        lite = self.lite
        names = list(lite.theme_dirs())
        self.assertGreater(len(names), 15)
        for name in names:
            with self.subTest(theme=name):
                done = lite.engine("omarchy-theme-set", name)
                self.assertEqual(done.returncode, 0, done.stderr)
                self.assertEqual(lite.current_theme(), name)
                (lite.CURRENT / "niri.kdl").unlink(missing_ok=True)
                self.assertIn(lite.finish_render(), ("dark", "light"))
                for path in ("theme/foot.ini", "theme/ghostty.conf", "dms.json", "niri.kdl"):
                    text = (lite.CURRENT / path).read_text()
                    self.assertNotIn("{{", text, path)
                    self.assertNotRegex(text, r"@[A-Z]+@", path)
                self.assertIn("blur {", (lite.CURRENT / "niri.kdl").read_text())
                colors = json.loads((lite.CURRENT / "dms.json").read_text())["dark"]
                for key, value in colors.items():
                    if key != "name":
                        self.assertRegex(value, r"^#[0-9a-fA-F]{6}$", key)
                foot = subprocess.run(["foot", "--check-config", "-c", lite.THEME / "foot.ini"], capture_output=True, text=True)
                self.assertEqual(foot.returncode, 0, foot.stderr)
                self.assertTrue(lite.wallpapers(), "no wallpaper")

    def test_wiring_is_repeatable_and_removable(self):
        lite = self.lite
        config = self.home / ".config/niri/config.kdl"
        once = config.read_text()
        self.assertLess(once.index("omarchy-lite end"), once.index("keep-me-last"))
        lite.install_wiring()
        self.assertEqual(config.read_text(), once)
        self.assertEqual(lite.without_block(once, "//"), KDL)

    @unittest.skipUnless(shutil.which("dms"), "needs DMS")
    def test_uninstall_restores_dms_settings(self):
        lite = self.lite
        before = {"currentThemeName": "dynamic", "fontScale": 1.13,
                  "barConfigs": [{"id": "default", "spacing": 4, "rightWidgets": ["clock"]}], "dockConfigs": []}
        path = self.home / ".config/dms/settings.json"
        path.parent.mkdir(parents=True)
        path.write_text(json.dumps(before))
        lite.install_dms()
        lite.install_dms()
        during = json.loads(path.read_text())
        self.assertFalse(during["runDmsMatugenTemplates"])
        self.assertEqual(during["barConfigs"][0]["rightWidgets"], [{"id": "omarchyThemes", "enabled": True}, "clock"])
        lite.cmd_uninstall(None)
        self.assertEqual(json.loads(path.read_text()), before)
        self.assertNotIn("omarchy-lite", (self.home / ".zshrc").read_text())
        lite.install_wiring()

    def test_hyprland_borders_become_niri_rings(self):
        ring = self.lite.niri_ring
        self.assertEqual(ring('local active_border_color = { colors = { "rgba(8a8588ee)", "rgba(e2dddcee)" }, angle = 45 }'),
                         'active-gradient from="#8a8588ee" to="#e2dddcee" angle=135\n        inactive-color "#595959aa"')
        self.assertIn('active-color "#dcd7ba"', ring('local active_border_color = "rgb(dcd7ba)"'))


if __name__ == "__main__":
    unittest.main()
