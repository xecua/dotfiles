package main

import (
	"github.com/Shougo/goda-term-ui-terminal.vim/ext/ui/terminal"
	"github.com/Shougo/goda-term.vim/term"
)

func main() {
	b := term.New()

	b.AddUI(terminal.New(terminal.Params{
		Split:       "farright",
		Command:     []string{"zsh"},
		StartInsert: true,
	}))

	b.PatchGlobal(term.Options{UI: "terminal"})

	b.Main()
}
