def redraw(boss):
    manager = boss.active_tab_manager
    if manager:
        manager.mark_tab_bar_dirty()


def on_set_user_var(boss, window, data):
    redraw(boss)


def on_focus_change(boss, window, data):
    redraw(boss)
