package main

import (
	"context"

	"github.com/Shougo/goda-cmp-ext/ext/filter/converterremoveoverlap"
	"github.com/Shougo/goda-cmp-ext/ext/filter/matcherhead"
	"github.com/Shougo/goda-cmp-ext/ext/filter/sorterhead"
	"github.com/Shougo/goda-cmp-ext/ext/filter/sorterrank"
	"github.com/Shougo/goda-cmp-ext/ext/source/around"
	"github.com/Shougo/goda-cmp-ext/ext/source/cmdline"
	"github.com/Shougo/goda-cmp-ext/ext/source/file"
	"github.com/Shougo/goda-cmp-ext/ext/source/input"
	"github.com/Shougo/goda-cmp-ext/ext/source/line"
	"github.com/Shougo/goda-cmp-ext/ext/source/shellnative"
	"github.com/Shougo/goda-cmp-ext/ext/ui/none"
	"github.com/Shougo/goda-cmp-ui-pum.vim/ext/ui/pum"
	"github.com/Shougo/goda-cmp.vim/cmp"
	"github.com/Shougo/goda.vim/sdk"
	"github.com/airRnot1106/goda-cmp-ext-nvimlsp.vim/ext/source/nvimlsp"

	"github.com/Shougo/goda-skk.vim/cmp/source/skk"
	"github.com/Shougo/goda-skk.vim/cmp/source/skkokuri"

	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/matcherfuzzy"
	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/sorterfuzzy"
	"github.com/delphinus/goda-cmp-ext-fuzzy.vim/ext/filter/sorterglobal"
)

func main() {
	b := cmp.New()

	b.AddUI(pum.New())
	b.AddUI(none.New())

	b.AddSource(snippetSource{})
	b.AddSource(around.New(around.Params{MinLength: 2}))
	b.AddSource(line.New(line.Params{}))
	b.AddSource(file.New(file.Params{}))
	b.AddSource(cmdline.New())
	b.AddSource(input.New())
	b.AddSource(shellnative.New(shellnative.Params{Shell: "zsh"}))
	b.AddSource(nvimlsp.New(nvimlsp.Params{
		EnableResolveItem:        true,
		EnableAdditionalTextEdit: true,
	}))

	b.AddFilter(matcherhead.New(matcherhead.Params{}))
	b.AddFilter(matcherfuzzy.New())
	b.AddFilter(sorterrank.New())
	b.AddFilter(sorterhead.New())
	b.AddFilter(sorterfuzzy.New())
	b.AddFilter(sorterglobal.New(map[string]int{}))
	b.AddFilter(converterremoveoverlap.New())

	p := newSkk()
	if p != nil {
		b.AddSource(skk.New(p, skk.Params{}))
		b.AddSource(skkokuri.New(p, skkokuri.Params{}))
	}

	configure(b)

	b.Main(p)
}

var (
	sources = []string{"snippet", "nvimlsp", "file", "around"}
)

func configure(b *cmp.Builder) {
	b.PatchGlobal(cmp.Config{
		UI: "pum",
		DynamicUI: func(ctx context.Context, h sdk.Host, a cmp.DynamicUIArgs) (string, error) {
			v, err := h.Eval(ctx, "g:started_by_firenvim")
			if err != nil {
				return "", err
			}
			if v.(bool) {
				return "none", nil
			}
			return "", nil
		},
		Sources:     sources,
		PostFilters: []string{"sorterglobal"},
		SourceOptions: map[string]cmp.SourceOption{
			"_": {
				Matchers:   []string{"matcherfuzzy"},
				Sorters:    []string{"sorterfuzzy"},
				Converters: []string{"converterremoveoverlap"},
			},
			"around": {Mark: "A"},
			"snippet": {
				Mark: "snip",
				// "#!/usr/bin/env" のように記号を含む prefix もあるので、空白以外をまとめて補完対象にする
				KeywordPattern: `\S*`,
			},
			"skk": {
				Mark:                  "skk",
				Matchers:              []string{},
				Sorters:               []string{},
				Converters:            []string{},
				IsVolatile:            new(true),
				MinAutoCompleteLength: new(1),
			},
			"skkokuri": {
				Mark:       "skk",
				Matchers:   []string{},
				Sorters:    []string{},
				Converters: []string{},
				IsVolatile: new(true),
			},
			"file": {
				Mark:                   "file",
				ForceCompletionPattern: `\S\/\S*`,
			},
			"cmdline": {
				Mark:                   "cmd",
				ForceCompletionPattern: `\S\s*`,
				IsVolatile:             new(true),
			},
			"input": {
				Mark:       "input",
				IsVolatile: new(true),
			},
			"shellnative": {
				Mark:       "sh",
				Matchers:   []string{"matcherhead"},
				IsVolatile: new(true),
			},
			"nvimlsp": {
				Mark:                   "LSP",
				IsVolatile:             new(true),
				Dup:                    "force",
				ForceCompletionPattern: `\.\w*|:\w*|->\w*`,
				HideTimeout:            new(2000),
			},
		},
		// PostFilters: []string{},
		AutoCompleteDelay: new(150),
		AutoCompleteEvents: []string{
			"InsertEnter",
			"TextChangedI",
			"TextChangedP",
			"CmdlineChanged",
		},
		CmdlineSources: map[string][]string{
			":": {"shellnative", "cmdline", "around"},
			"@": {"input", "file", "around"},
			">": {"input", "file", "around"},
			"/": {"around", "line"},
			"?": {"around", "line"},
			"-": {"around", "line"},
			"=": {"input"},
		},
	})
}
