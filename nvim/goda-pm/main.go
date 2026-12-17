package main

// 値確認したいときは適当にstdoutとかに吐いとけば:GpLogで読める
import (
	"context"
	"os"
	"slices"

	"github.com/Shougo/goda-pm-ext-lazy.vim/ext/lazy"
	"github.com/Shougo/goda-pm-ext/ext/installer"
	"github.com/Shougo/goda-pm-ext/ext/protocol/git"
	"github.com/Shougo/goda-pm-ext/ext/toml"
	"github.com/Shougo/goda-pm.vim/pm"
)

func main() {
	b := pm.New()

	b.AddProtocol(git.New(git.Params{}))
	b.AddExt(installer.New(installer.Params{}))

	b.SetConfig(func(ctx context.Context, c *pm.ConfigArgs) (*pm.ConfigReturn, error) {
		tomls := []string{"common.toml"}

		switch c.Name {
		case "nvim":
			tomls = append(tomls, "goda.toml", "firenvim.toml", "plugins.toml")
		case "firenvim":
			tomls = append(tomls, "goda.toml", "firenvim.toml")
		}

		if _, err := os.Stat(os.ExpandEnv("$STD_CONFIG/goda-pm/local.toml")); err == nil {
			tomls = append(tomls, "local.toml")
		}

		var (
			plugins    = []pm.Plugin{}
			ftplugins  = map[string]string{}
			hooksFiles = []string{}
		)

		for _, t := range tomls {
			r, err := toml.Load(ctx, c.Host, "$STD_CONFIG/goda-pm/"+t, nil)
			if err != nil {
				return nil, err
			}
			plugins = slices.Concat(plugins, r.Plugins)

			for ft, lines := range r.Ftplugins {
				if _, ok := ftplugins[ft]; ok {
					ftplugins[ft] = ftplugins[ft] + "\n" + lines
				} else {
					ftplugins[ft] = lines
				}
			}
			if r.HooksFile != "" {
				hooksFiles = append(hooksFiles, r.HooksFile)
			}
		}

		r, err := lazy.MakeState(ctx, c.Host, plugins)
		if err != nil {
			return nil, err
		}
		return &pm.ConfigReturn{
			Plugins:    r.Plugins,
			StateLines: r.StateLines,
			Ftplugins:  ftplugins,
			HooksFiles: hooksFiles,
		}, nil
	})

	b.Main()
}
