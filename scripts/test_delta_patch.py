#!/usr/bin/env python3
import random
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    with tempfile.TemporaryDirectory(prefix="repower-delta-test-") as temp:
        work = Path(temp)
        rng = random.Random(130)
        old = bytes(rng.randrange(256) for _ in range(256 * 1024))
        target = (
            old[:64 * 1024]
            + b"NEW!" * 31
            + old[64 * 1024:128 * 1024]
            + b"replacement-block".ljust(16 * 1024, b".")
            + old[144 * 1024:]
        )
        base_path = work / "base.apk"
        target_path = work / "target.apk"
        patch_path = work / "update.rpd"
        output_path = work / "output.apk"
        base_path.write_bytes(old)
        target_path.write_bytes(target)

        subprocess.run(
            [
                "python",
                str(ROOT / "scripts" / "create_delta_release.py"),
                "--base-apk", str(base_path),
                "--target-apk", str(target_path),
                "--from-version-code", "4",
                "--version-name", "1.4.0",
                "--version-code", "5",
                "--output-dir", str(work),
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        patch_path = work / "target-from-4.rpd"
        manifest = json.loads((work / "update-manifest.json").read_text(encoding="utf-8"))
        if (manifest["apk"]["size"] != len(target)
                or not manifest["patches"]
                or manifest["patches"][0]["fromVersionCode"] != 4
                or manifest["patches"][0]["size"] >= len(target) * 0.90):
            raise SystemExit("Delta release manifest is incomplete")

        classes = work / "classes"
        classes.mkdir()
        subprocess.run(
            [
                "javac", "-d", str(classes),
                str(ROOT / "java_src" / "DeltaPatch.java"),
                str(ROOT / "java_src" / "DeltaPatchSelfTest.java"),
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        subprocess.run(
            [
                "java", "-cp", str(classes), "io.polyvpn.DeltaPatchSelfTest",
                str(base_path), str(patch_path), str(output_path), str(len(target)),
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        if output_path.read_bytes() != target:
            raise SystemExit("Delta patch reconstruction differs from target")

        truncated_patch = work / "truncated.rpd"
        truncated_patch.write_bytes(patch_path.read_bytes()[:-1])
        failed = subprocess.run(
            [
                "java", "-cp", str(classes), "io.polyvpn.DeltaPatchSelfTest",
                str(base_path), str(truncated_patch), str(output_path), str(len(target)),
            ],
            capture_output=True,
            text=True,
        )
        if failed.returncode == 0 or output_path.exists():
            raise SystemExit("Truncated delta patch was not rejected safely")

        unrelated_rng = random.Random(131)
        unrelated = bytes(unrelated_rng.randrange(256) for _ in range(len(old)))
        unrelated_path = work / "unrelated.apk"
        fallback_dir = work / "fallback"
        fallback_dir.mkdir()
        unrelated_path.write_bytes(unrelated)
        subprocess.run(
            [
                "python", str(ROOT / "scripts" / "create_delta_release.py"),
                "--base-apk", str(base_path),
                "--target-apk", str(unrelated_path),
                "--from-version-code", "4",
                "--version-name", "1.4.0",
                "--version-code", "5",
                "--output-dir", str(fallback_dir),
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        fallback_manifest = json.loads(
            (fallback_dir / "update-manifest.json").read_text(encoding="utf-8"))
        if fallback_manifest["patches"]:
            raise SystemExit("Inefficient delta was not omitted for full-APK fallback")
        print("delta reconstruction, corruption rejection, and full-APK fallback: OK")


if __name__ == "__main__":
    main()
