#!/usr/bin/env python3
import os
import shutil
import subprocess
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
JAVA_HOME = os.environ.get("JAVA_HOME")
EXECUTABLE_SUFFIX = ".exe" if os.name == "nt" else ""
JAVAC = str(Path(JAVA_HOME, "bin", f"javac{EXECUTABLE_SUFFIX}")) if JAVA_HOME else shutil.which("javac")
JAVA = str(Path(JAVA_HOME, "bin", f"java{EXECUTABLE_SUFFIX}")) if JAVA_HOME else shutil.which("java")
if not JAVAC or not JAVA or not Path(JAVAC).is_file() or not Path(JAVA).is_file():
    raise SystemExit("Java 8+ javac/java are required to run the PKCE self-test.")

with tempfile.TemporaryDirectory(prefix="repower-pkce-test-") as output:
    subprocess.run(
        [
            JAVAC,
            "-source",
            "8",
            "-target",
            "8",
            "-d",
            output,
            str(ROOT / "java_src" / "OAuthPkce.java"),
            str(ROOT / "java_src" / "OAuthPkceSelfTest.java"),
        ],
        check=True,
    )
    subprocess.run(
        [JAVA, "-cp", output, "io.polyvpn.OAuthPkceSelfTest"],
        check=True,
    )
