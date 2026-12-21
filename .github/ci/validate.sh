#!/usr/bin/env bash
set -euo pipefail
go install github.com/rhysd/actionlint/cmd/actionlint@v1.7.12
"$(go env GOPATH)/bin/actionlint" -color
test -n "$DISPLAY"
node -e 'require("node:assert").strictEqual(process.versions.node.split(".")[0], "22")'
python -c 'import sys; assert sys.version_info[:2] == (3, 12)'
gradle --no-daemon -p fixtures/java test
test -s fixtures/java/build/test-results/test/TEST-ExampleTest.xml
mkdir -p ci-reports
printf 'access_token=redaction-fixture\nnormal line\n' > ci-reports/sample.log
