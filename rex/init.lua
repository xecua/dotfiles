-- Prefix pass-through
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })

rex.bind("ctrl+q>[", "pane.copy_mode.enter")
rex.bind("ctrl+q>c", "client.tab.new")
rex.bind("ctrl+q>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+q>-", "pane.split", { direction = "down" })
rex.bind("ctrl+q>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+q>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+q>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+q>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+q>n", "client.tab.next")
rex.bind("ctrl+q>p", "client.tab.previous")

rex.bind("cmd+a", "pane.select_all")
rex.bind("cmd+c", "pane.copy")
rex.bind("cmd+v", "pane.paste")
