import json
import os

from kitty.boss import get_boss
from kitty.fast_data_types import Screen, get_options, wcswidth
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb
from kitty.utils import color_as_int

# Terminal palette numbers, so the colors follow the kitty theme
BLACK, RED, GREEN, YELLOW, BLUE, MAGENTA, CYAN = range(7)

# Keyed by the first character of Neovim's mode code; \x16 is Ctrl-V
MODES = {
    "n": ("NORMAL", BLUE),
    "i": ("INSERT", GREEN),
    "v": ("VISUAL", MAGENTA),
    "V": ("V-LINE", MAGENTA),
    "\x16": ("V-BLOCK", MAGENTA),
    "R": ("REPLACE", RED),
    "c": ("COMMAND", YELLOW),
    "t": ("TERMINAL", CYAN),
}

LSP_FRAMES = ["\U000f0766", "\U000f0a9f", "\U000f0aa1", "\U000f0aa3", "\U000f0aa5"]

# Same order as the severity levels sent by Neovim
DIAGNOSTICS = [("\uf057", RED), ("\uf071", YELLOW), ("\uf05a", BLUE), ("\uf0eb", CYAN)]

GIT_COUNTS = [("added", "\uf055", GREEN), ("changed", "\uf192", YELLOW), ("removed", "\uf056", RED)]

# (index, title) of the active tab, noted while kitty walks through the tabs
active_tab = (1, "")


def color_value(number: int) -> int:
    # Read on every draw, so a theme reload is picked up
    return as_rgb(color_as_int(getattr(get_options(), f"color{number}")))


def left_badge(text: str, color: int) -> list[tuple]:
    # (text, foreground, background); flat left edge, rounded right
    return [
        (f" {text}", BLACK, color),
        ("\ue0b4", color, None),
        (" ", None, None),
    ]


def right_badge(text: str, color: int) -> list[tuple]:
    # Rounded left, flat right edge
    return [
        ("\ue0b6", color, None),
        (f"{text} ", BLACK, color),
    ]


def plain(text: str, color: int | None = None) -> list[tuple]:
    return [(text + "  ", color, None)]


def width(parts: list[tuple]) -> int:
    return sum(wcswidth(text) for text, _, _ in parts)


def draw(screen: Screen, column: int, parts: list[tuple]) -> None:
    # Never draw over what is already there
    screen.cursor.x = max(column, screen.cursor.x)

    for text, foreground, background in parts:
        screen.cursor.fg = 0 if foreground is None else color_value(foreground)
        screen.cursor.bg = 0 if background is None else color_value(background)
        # Only badge text is bold; kitty's tab style would otherwise carry over
        screen.cursor.bold = background is not None
        screen.cursor.italic = False
        screen.draw(text)


def git_branch(path: str) -> str:
    while path != os.path.dirname(path):
        try:
            with open(os.path.join(path, ".git", "HEAD")) as head:
                return head.read().strip().removeprefix("ref: refs/heads/")[:30]
        except OSError:
            path = os.path.dirname(path)

    return ""


def neovim_status(state: dict) -> tuple[list[tuple], list[tuple]]:
    mode = state["mode"]
    label, color = MODES.get(mode[0], (mode, BLUE))
    flags = (" [+]" if state["modified"] else "") + (" [RO]" if state["readonly"] else "")

    left = left_badge(label, color) + plain(f'{state["icon"]} {state["path"] or "[No Name]"}{flags}')

    git = state.get("git") or {}
    if git.get("head"):
        left += plain(f'\uf418 {git["head"]}', MAGENTA)

        for key, icon, count_color in GIT_COUNTS:
            if git.get(key):
                left += plain(f"{icon} {git[key]}", count_color)

    right = []
    if state["recording"]:
        right += plain(f'\U000f044a @{state["recording"]}', RED)

    search = state.get("search")
    if search and search.get("total"):
        right += plain(f'\uf002 {search["current"]}/{search["total"]}')

    for count, (icon, count_color) in zip(state["diagnostics"], DIAGNOSTICS):
        if count:
            right += plain(f"{icon} {count}", count_color)

    if state["lsp"]:
        progress = state["lsp_progress"]
        icon = "\U000f05e0" if progress < 0 else LSP_FRAMES[min(progress // 25, 4)]
        right += plain(f'{icon} {", ".join(state["lsp"])}', GREEN)

    if state["encoding"] not in ("", "utf-8"):
        right += plain(state["encoding"], YELLOW)

    if state["format"] != "unix":
        right += plain(state["format"], YELLOW)

    if mode[0] in ("v", "V", "\x16"):
        right += plain(f'{abs(state["line"] - state["visual_line"]) + 1} selected', MAGENTA)

    percent = state["line"] * 100 // state["line_count"]
    right += right_badge(f'{percent}% of {state["line_count"]} lines', color)

    return left, right


def kitty_status(window) -> tuple[list[tuple], list[tuple]]:
    path = window.cwd_of_child or ""
    home = os.path.expanduser("~")
    short_path = "~" + path[len(home):] if path == home or path.startswith(home + "/") else path

    left = left_badge("TERMINAL", CYAN) + plain(f"\uf07b {short_path}")

    branch = git_branch(path)
    if branch:
        left += plain(f"\uf418 {branch}", MAGENTA)

    splits = list(get_boss().active_tab)
    label = "split" if len(splits) == 1 else "splits"
    right = right_badge(f"{splits.index(window) + 1} of {len(splits)} {label}", CYAN)

    return left, right


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    global active_tab

    if tab.is_active:
        active_tab = (index, tab.title)

    # The whole bar is drawn once, after every tab has been seen
    window = get_boss().active_window
    if not is_last or not window:
        return screen.cursor.x

    payload = window.user_vars.get("nvim_state")
    left, right = neovim_status(json.loads(payload)) if payload else kitty_status(window)
    center = plain(f"{active_tab[0]}/{index}  {active_tab[1][:30]}")

    screen.cursor.x = 0
    draw(screen, 0, left)
    draw(screen, (screen.columns - width(center)) // 2, center)
    draw(screen, screen.columns - width(right), right)

    return screen.cursor.x
