#!/bin/bash
set -euo pipefail
go test -race -count=1 -v ./internal/plugins > plugins.log 2>&1 || { cat plugins.log; exit 1; }
cat plugins.log
cp internal/plugins/install.go validation/fixed-install.go.txt
cp internal/plugins/update.go validation/fixed-update.go.txt
trap 'cp validation/fixed-install.go.txt internal/plugins/install.go; cp validation/fixed-update.go.txt internal/plugins/update.go' EXIT
git show 566aef0:internal/plugins/install.go > internal/plugins/install.go
git show 566aef0:internal/plugins/update.go > internal/plugins/update.go
set +e
go test -race -count=1 ./internal/plugins -run '^TestInstallRetargetsAnUnchangedCommit$' > base-regression.log 2>&1
status=$?
set -e
cat base-regression.log
test "$status" -ne 0
grep -q -- '--- FAIL: TestInstallRetargetsAnUnchangedCommit' base-regression.log
cp validation/fixed-install.go.txt internal/plugins/install.go
cp validation/fixed-update.go.txt internal/plugins/update.go
git diff --exit-code -- internal/plugins
