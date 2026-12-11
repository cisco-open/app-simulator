import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import yaml


class LoaderConfigTest(unittest.TestCase):
    def test_loader_mounts_its_generated_config(self):
        generator = Path(__file__).resolve().parents[1]
        urls = ["http://service/first", "http://service/second"]
        fixture = {
            "global": {"k8s": {"sleep": 1}},
            "loaders": {"browser": {"type": "curl", "urls": urls, "wait": 5}},
        }
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            (work / "templates").symlink_to(
                generator / "templates", target_is_directory=True
            )
            (work / "config.yaml").write_text(yaml.safe_dump(fixture))
            output = work / "deployments"
            output.mkdir()
            subprocess.run(
                [sys.executable, str(generator / "createManifests.py")],
                cwd=work, check=True, capture_output=True, text=True,
            )
            config = yaml.safe_load((output / "browser-configmap.yaml").read_text())
            deployment = yaml.safe_load((output / "browser-deployment.yaml").read_text())

        pod = deployment["spec"]["template"]["spec"]
        volume = pod["volumes"][0]
        mount = pod["containers"][0]["volumeMounts"][0]
        self.assertEqual(mount["mountPath"], "/config.json")
        self.assertEqual(mount["name"], volume["name"])
        self.assertEqual(volume["configMap"]["name"], config["metadata"]["name"])
        settings = json.loads(config["data"][mount["subPath"]])
        self.assertEqual(settings["urls"], urls)
        self.assertEqual(settings["wait"], 5)
        self.assertEqual(settings["sleep"], 1)
