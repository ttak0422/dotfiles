"""Run the MacBook wrapper with an isolated home and stub-only command path."""

import shutil
import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

SCRIPTS = Path(__file__).resolve().parents[1] / "next/scripts"


class MacBook(unittest.TestCase):
    def setUp(self):
        work = TemporaryDirectory()
        self.addCleanup(work.cleanup)
        root = Path(work.name).resolve()
        commands = root / "bin"
        scripts = root / "scripts"
        commands.mkdir()
        scripts.mkdir()
        self.home = root / "Users/tester"
        self.identity = self.home / ".config/git/identity"
        self.identity.parent.mkdir(parents=True)
        self.identity.touch()
        self.log = root / "calls"
        self.app = root / "Nix Apps/Nagi.app"
        self.app.mkdir(parents=True)
        self.brew = root / "brew"
        self.brew.touch(mode=0o700)
        self.register = commands / "lsregister"
        self.env = dict(PATH=str(commands), HOME=str(self.home), USER="other", CALLS=str(self.log))

        def stub(name, body):
            path = commands / name
            path.write_text("#!/bin/sh\n" + body + "\n")
            path.chmod(0o700)

        (commands / "dirname").symlink_to(shutil.which("dirname"))
        stub("id", 'if [ "$1" = -u ]; then echo "${TEST_UID:-501}"; else echo tester; fi')
        stub("uname", 'if [ "$1" = -s ]; then echo "${OS:-Darwin}"; else echo "${ARCH:-arm64}"; fi')
        for name in ("nix", "sudo", "lsregister"):
            stub(name, f"printf '%s\\n' {name} \"$@\" >> \"$CALLS\"\n"
                       f'exit "${{{name.upper()}_STATUS:-0}}"')

        # Relocate only absolute host paths. The sudo stub records its argv
        # and never executes env or darwin-rebuild.
        wrapper = (SCRIPTS / "macbook").read_text()
        for source, target in [
            ("/Users/$DOTFILES_USERNAME", root / "Users/$DOTFILES_USERNAME"),
            ("/opt/homebrew/bin/brew", self.brew),
            ("/Applications/Nix Apps/Nagi.app", self.app),
            ("/System/Library/Frameworks/CoreServices.framework/Frameworks/"
             "LaunchServices.framework/Support/lsregister", self.register),
        ]:
            self.assertIn(source, wrapper)
            wrapper = wrapper.replace(source, str(target))
        self.wrapper = scripts / "macbook"
        self.wrapper.write_text(wrapper)
        shutil.copy(SCRIPTS / "preflight", scripts)

    def invoke(self, args, status, expected, **env):
        self.log.write_text("")
        result = subprocess.run(
            ["/bin/sh", self.wrapper, *args], env={**self.env, **env}, cwd=self.home,
            capture_output=True, text=True, timeout=5,
        )
        calls = self.log.read_text().splitlines()
        self.assertEqual(result.returncode, status, result.stderr)
        self.assertEqual([s for s in calls if s in ("nix", "sudo", "lsregister")], expected)
        if "nix" in expected:
            self.assertIn("build", calls)
            self.assertIn(".#darwinConfigurations.macbook.system", calls)
            self.assertEqual(calls.count("--no-update-lock-file"), 1 + ("sudo" in expected))
        if "sudo" in expected:
            self.assertIn("DOTFILES_USERNAME=tester", calls)
            self.assertIn(f"DOTFILES_HOME={self.home}", calls)
            self.assertIn("switch", calls)
        if "lsregister" in expected:
            self.assertEqual(calls[-2:], ["-f", str(self.app)])
        return result.stderr

    def test_reject_unexpected_arguments_before_build(self):
        for args in (["other"], [""], ["switch", "--dry-run"], ["build", "switch"]):
            with self.subTest(args=args):
                self.assertIn("Usage", self.invoke(args, 2, []))

    def test_preconditions(self):
        for env in (dict(TEST_UID="0"), dict(OS="Linux"), dict(ARCH="x86_64"), dict(HOME="/wrong")):
            with self.subTest(env=env):
                self.invoke(["switch"], 1, [], **env)
        self.identity.unlink()
        for action in ("build", "switch"):
            self.invoke([action], 1, [])

    def test_missing_nix(self):
        (Path(self.env["PATH"]) / "nix").unlink()
        self.assertIn("Install Nix", self.invoke(["switch"], 1, []))

    def test_build_never_activates_and_needs_no_homebrew(self):
        self.brew.unlink()
        self.invoke([], 0, ["nix"])
        self.invoke(["build"], 0, ["nix"])
        self.invoke(["switch"], 1, [])

    def test_stop_on_build_or_activation_failure(self):
        for action in ("build", "switch"):
            self.invoke([action], 7, ["nix"], NIX_STATUS="7")
        self.invoke(["switch"], 8, ["nix", "sudo"], SUDO_STATUS="8")

    def test_only_refresh_an_installed_app_after_activation(self):
        self.invoke(["switch"], 0, ["nix", "sudo", "lsregister"])
        self.app.rmdir()
        self.invoke(["switch"], 0, ["nix", "sudo"])

    def test_registration_failure_reports_completed_activation_and_retry(self):
        error = self.invoke(["switch"], 9, ["nix", "sudo", "lsregister"], LSREGISTER_STATUS="9")
        self.assertIn("activation succeeded", error)
        self.assertIn(f'"{self.register}" -f "{self.app}"', error)


if __name__ == "__main__":
    unittest.main()
