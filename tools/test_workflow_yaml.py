import unittest
from pathlib import Path

try:
    import yaml
except ModuleNotFoundError:  # pragma: no cover - exercised only when PyYAML is absent
    yaml = None


@unittest.skipUnless(yaml, "PyYAML is required to validate workflow YAML")
class WorkflowYamlTest(unittest.TestCase):
    def test_workflow_files_parse_as_yaml_mappings(self):
        repo_root = Path(__file__).resolve().parents[1]
        workflow_dir = repo_root / ".github" / "workflows"
        workflows = sorted(workflow_dir.glob("*.yml"))
        self.assertTrue(workflows, f"no workflow files found in {workflow_dir}")
        for path in workflows:
            with self.subTest(workflow=path.name):
                data = yaml.safe_load(path.read_text(encoding="utf-8"))
                self.assertIsInstance(data, dict, f"{path.name} must parse as a YAML mapping")
                self.assertIn("jobs", data, f"{path.name} must define jobs")


if __name__ == "__main__":
    unittest.main()
