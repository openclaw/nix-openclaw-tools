package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"
	"path/filepath"
	"regexp"
	"strings"
	"time"

	"github.com/openclaw/nix-openclaw-tools/internal"
)

func updateAgentRinse(repoRoot string) error {
	return editPackage(filepath.Join(repoRoot, "nix", "pkgs", "agentrinse.nix"), func(e *nixExpression) error {
		rel, err := internal.LatestRelease("vincentkoc/agentrinse")
		if err != nil {
			return err
		}
		version := strings.TrimPrefix(rel.TagName, "v")
		current := versionPattern.FindStringSubmatch(e.text)
		if len(current) == 2 && current[1] == version {
			return nil
		}
		tarball := fmt.Sprintf("https://registry.npmjs.org/agentrinse/-/agentrinse-%s.tgz", version)
		if awaitingAgentRinse(tarball, rel.PublishedAt) {
			log.Printf("[update-tools] agentrinse %s: npm tarball not published yet, retrying next run", version)
			return nil
		}
		if err := e.replace(versionPattern, fmt.Sprintf(`version = "%s";`, version)); err != nil {
			return err
		}
		for _, input := range []struct{ block, url string }{
			{"release", tarball},
			{"src", fmt.Sprintf("https://github.com/vincentkoc/agentrinse/archive/refs/tags/v%s.tar.gz", version)},
		} {
			hash, err := internal.PrefetchHash(input.url)
			if err != nil {
				return err
			}
			block := regexp.MustCompile(`(?s)` + input.block + ` = fetchurl \{.*?\};`)
			if err := e.replaceInBlock(block, hashPattern, fmt.Sprintf(`hash = "%s";`, hash)); err != nil {
				return err
			}
		}

		deps := regexp.MustCompile(`(?s)pnpmDeps = fetchPnpmDeps \{.*?\};`)
		if err := e.replaceInBlock(deps, hashPattern, `hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";`); err != nil {
			return err
		}
		if err := e.save(); err != nil {
			return err
		}
		logText, buildErr := internal.NixBuildPackage("agentrinse", "")
		if errors.Is(buildErr, context.Canceled) || errors.Is(buildErr, context.DeadlineExceeded) {
			return fmt.Errorf("agentrinse build interrupted: %w", buildErr)
		}
		hash := internal.ExtractGotHash(logText)
		if hash == "" {
			return fmt.Errorf("agentrinse pnpm hash not found (build err: %v)\n%s", buildErr, logText)
		}
		return e.replaceInBlock(deps, hashPattern, fmt.Sprintf(`hash = "%s";`, hash))
	})
}

func awaitingAgentRinse(tarball string, publishedAt time.Time) bool {
	if age := time.Since(publishedAt); age < 0 || age >= 30*time.Minute {
		return false
	}
	client := *internal.HTTPClient
	client.CheckRedirect = func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }
	resp, err := client.Head(tarball)
	if err != nil {
		return false
	}
	defer resp.Body.Close()
	return resp.StatusCode == http.StatusNotFound
}
