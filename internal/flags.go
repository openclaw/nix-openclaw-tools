package internal

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"runtime/debug"
)

func ParseMaintenanceFlags() {
	showVersion := flag.Bool("version", false, "print maintenance command version and exit")
	flag.Parse()
	if *showVersion {
		version := "dev"
		if info, ok := debug.ReadBuildInfo(); ok && info.Main.Version != "" && info.Main.Version != "(devel)" {
			version = info.Main.Version
		}
		fmt.Printf("%s %s (%s)\n", filepath.Base(os.Args[0]), version, runtime.Version())
		os.Exit(0)
	}
	if flag.NArg() != 0 {
		fmt.Fprintln(os.Stderr, "unexpected positional argument; use --help for options")
		os.Exit(2)
	}
}
