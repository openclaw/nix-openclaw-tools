//go:build unix

package main

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/openclaw/nix-openclaw-tools/internal"
)

type registryFixture struct {
	t      *testing.T
	age    time.Duration
	status int
}

func (f registryFixture) RoundTrip(req *http.Request) (*http.Response, error) {
	code := http.StatusOK
	header := make(http.Header)
	var body string
	switch req.URL.Host {
	case "api.github.com":
		body = fmt.Sprintf(`{"tag_name":"v1.6.0","published_at":%q}`, time.Now().Add(-f.age).UTC().Format(time.RFC3339))
	case "registry.npmjs.org":
		if req.Method != "HEAD" || req.URL.Path != "/agentrinse/-/agentrinse-1.6.0.tgz" || req.Header.Get("Authorization") != "" {
			f.t.Fatal("unexpected npm request")
		}
		code = f.status
		if code == http.StatusFound {
			header.Set("Location", "https://cdn.invalid/missing")
		}
	case "cdn.invalid":
		code = http.StatusNotFound
	default:
		f.t.Fatalf("unexpected host %q", req.URL.Host)
	}
	return &http.Response{StatusCode: code, Header: header, Body: io.NopCloser(strings.NewReader(body))}, nil
}

func TestAgentRinsePublication(t *testing.T) {
	const original = `version = "1.5.0";
release = fetchurl { hash = "sha256-old"; };
src = fetchurl { hash = "sha256-old"; };
pnpmDeps = fetchPnpmDeps { hash = "sha256-old"; };`
	old, timeout := internal.HTTPClient, internal.BuildTimeout
	t.Cleanup(func() { internal.HTTPClient = old; internal.BuildTimeout = timeout })
	t.Setenv("GH_TOKEN", "")
	for _, tc := range []struct {
		name   string
		age    time.Duration
		status int
		want   string
	}{
		{"npm pending", 5 * time.Minute, 404, "pending"},
		{"redirect to missing object", 5 * time.Minute, 302, "failure"},
		{"still missing", time.Hour, 404, "failure"},
		{"registry unavailable", 5 * time.Minute, 503, "failure"},
		{"published", 5 * time.Minute, 200, "updated"},
		{"interrupted build", 5 * time.Minute, 200, "deadline"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			internal.HTTPClient = &http.Client{Transport: registryFixture{t, tc.age, tc.status}}
			internal.BuildTimeout = timeout
			if tc.want == "deadline" {
				internal.BuildTimeout = 200 * time.Millisecond
			}
			root, path := packageFixture(t, "agentrinse", original)
			dir := t.TempDir()
			marker := filepath.Join(dir, "called")
			t.Setenv("CALLED", marker)
			t.Setenv("RESULT", tc.want)
			script := `#!/bin/sh
touch "$CALLED"
case "$RESULT" in pending|failure) echo "prefetch unavailable" >&2; exit 1;; esac
if [ "$1" = build ]; then
  echo "got: sha256-verified" >&2
  if [ "$RESULT" = deadline ]; then exec sleep 10; fi
  exit 1
fi
echo '{"hash":"sha256-asset"}'
`
			if err := os.WriteFile(filepath.Join(dir, "nix"), []byte(script), 0o755); err != nil {
				t.Fatal(err)
			}
			t.Setenv("PATH", dir+string(os.PathListSeparator)+os.Getenv("PATH"))
			err := updateAgentRinse(root)
			switch tc.want {
			case "updated":
				data, readErr := os.ReadFile(path)
				if err != nil || readErr != nil || !strings.Contains(string(data), `version = "1.6.0"`) || strings.Count(string(data), "sha256-asset") != 2 || !strings.Contains(string(data), "sha256-verified") {
					t.Fatalf("update=%v read=%v data=%s", err, readErr, data)
				}
				return
			case "pending":
				if _, statErr := os.Stat(marker); err != nil || !os.IsNotExist(statErr) {
					t.Fatalf("Nix ran for pending release: %v %v", statErr, err)
				}
			case "failure":
				if err == nil {
					t.Fatal("expected error")
				}
			case "deadline":
				if !errors.Is(err, context.DeadlineExceeded) {
					t.Fatalf("missing deadline error: %v", err)
				}
			}
			assertPackageUnchanged(t, path, original)
		})
	}
}
