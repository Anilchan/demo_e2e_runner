
#!/usr/bin/env bash
set -euo pipefail

echo "DERMS E2E Runner Verification"
python --version
pytest --version
git --version
kubectl version --client
helm version
argo version --client
echo "ALL E2E RUNNER TOOLS VERIFIED"