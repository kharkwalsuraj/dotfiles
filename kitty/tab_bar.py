import os
import sys
import time

from kitty.boss import get_boss
from kitty.fast_data_types import Screen, add_timer, get_options, remove_timer, wcswidth
from kitty.utils import color_as_int

from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb

BLACK, RED, GREEN, YELLOW, BLUE, MAGENTA, CYAN = range(7)

# Segments with this priority are never dropped
ALWAYS = 100
# Columns kept for the middle text before segments are dropped
MIN_CENTER = 32

MODES = {
    "n": ("NORMAL", BLUE),
    "i": ("INSERT", GREEN),
    "v": ("VISUAL", MAGENTA),
    "V": ("V-LINE", MAGENTA),
    "\x16": ("V-BLOCK", MAGENTA),
    "s": ("SELECT", MAGENTA),
    "R": ("REPLACE", RED),
    "c": ("COMMAND", YELLOW),
    "t": ("TERMINAL", CYAN),
}

LSP_FRAMES = ["\U000f0766", "\U000f0a9f", "\U000f0aa1", "\U000f0aa3", "\U000f0aa5"]

GIT_COUNTS = [("added", "\uf055", GREEN), ("changed", "\uf192", YELLOW), ("removed", "\uf056", RED)]

# (name, icon, color, priority)
DIAGNOSTICS = [
    ("errors", "\uf057", RED, 85),
    ("warnings", "\uf071", YELLOW, 80),
    ("infos", "\uf05a", BLUE, 40),
    ("hints", "\uf0eb", CYAN, 35),
]

active_tab_index = 1


def color_value(number):
    # Read on every draw, so a theme reload is picked up
    return as_rgb(color_as_int(getattr(get_options(), f"color{number}")))


def segment(priority, text, color=None):
    # (priority, [(text, foreground, background)])
    return priority, [(text, color, None)]


def mode_badge(text, color):
    return ALWAYS, [(f" {text}", BLACK, color), ("\ue0b4", color, None)]


def block(icon, text, color):
    # Colored icon badge followed by text in the same color
    return ALWAYS, [("\ue0b6", color, None), (f"{icon} ", BLACK, color), (f" {text}", color, None)]


def join(segments):
    parts = []

    for _, segment_parts in segments:
        if parts:
            parts.append(("  ", None, None))

        parts += segment_parts

    return parts


def width(parts):
    return sum(wcswidth(text) for text, _, _ in parts)


def shorten(text, limit):
    if wcswidth(text) <= limit:
        return text

    # Keep the end, where the file name is
    while text and wcswidth(text) >= limit:
        text = text[1:]

    return f"…{text}" if limit > 0 else ""


def drop_to_fit(left, right, columns, center_width):
    reserved = min(center_width, MIN_CENTER)

    # Both sides need as much room as the wider one, to keep the middle centered
    while 2 * max(width(join(left)), width(join(right))) + reserved + 4 > columns:
        sides = sorted((left, right), key=lambda side: width(join(side)), reverse=True)
        side = next((side for side in sides if any(item[0] < ALWAYS for item in side)), None)
        if side is None:
            break

        side.remove(min(side, key=lambda item: item[0]))


def draw(screen, column, parts):
    # Never draw over what is already there
    screen.cursor.x = max(column, screen.cursor.x)

    for text, foreground, background in parts:
        screen.cursor.fg = 0 if foreground is None else color_value(foreground)
        screen.cursor.bg = 0 if background is None else color_value(background)
        screen.cursor.bold = background is not None
        screen.cursor.italic = False
        screen.draw(text)


def git_head(path):
    dot_git = os.path.join(path, ".git")

    # Worktrees and submodules have a .git file that points to the real directory
    if os.path.isfile(dot_git):
        with open(dot_git) as pointer:
            dot_git = os.path.join(path, pointer.read().strip().removeprefix("gitdir: "))

    with open(os.path.join(dot_git, "HEAD")) as head:
        return head.read().strip()


def git_branch(path):
    while path != os.path.dirname(path):
        try:
            return git_head(path).removeprefix("ref: refs/heads/")[:30]
        except OSError:
            path = os.path.dirname(path)

    return ""


def uptime():
    minutes = int(time.clock_gettime(time.CLOCK_BOOTTIME)) // 60
    hours, minutes = divmod(minutes, 60)
    days, hours = divmod(hours, 24)

    return f"{days}d {hours}h" if days else f"{hours}h {minutes}m"


def neovim_status(variables):
    mode = variables["nvim_mode"]
    label, color = MODES.get(mode[:1], (mode.upper(), BLUE))
    line = int(variables.get("nvim_line", 1))
    line_count = int(variables.get("nvim_line_count", 1))

    left = []

    branch = variables.get("nvim_git_branch")
    if branch:
        left.append(segment(60, f"\uf418 {branch[:30]}", MAGENTA))

    for key, icon, count_color in GIT_COUNTS:
        count = int(variables.get(f"nvim_git_{key}", 0))
        if count:
            left.append(segment(30, f"{icon} {count}", count_color))

    recording = variables.get("nvim_recording")
    if recording:
        left.append(segment(90, f"\U000f044a @{recording}", RED))

    total_matches = int(variables.get("nvim_search_total", 0))
    if total_matches:
        current_match = variables.get("nvim_search_current", "0")
        left.append(segment(70, f"\uf002 {current_match}/{total_matches}"))

    if mode[:1] in ("v", "V", "\x16"):
        selected = abs(line - int(variables.get("nvim_visual_line", line))) + 1
        left.append(segment(75, f"{selected} selected", MAGENTA))

    name = variables.get("nvim_file_name") or "[No Name]"
    if variables.get("nvim_file_modified") == "true":
        name += " [+]"
    if variables.get("nvim_readonly") == "true":
        name += " [RO]"

    percent = line * 100 // line_count
    # Padded at the end, so the middle keeps the same width
    padding = " " * (3 - len(str(percent)))
    details = [(f"  \uf036 {percent}% of {line_count}L{padding}", None, None)]

    encoding = variables.get("nvim_encoding")
    if encoding not in (None, "", "utf-8"):
        details.append((f"  {encoding}", YELLOW, None))

    file_format = variables.get("nvim_format", "unix")
    if file_format != "unix":
        details.append((f"  {file_format}", YELLOW, None))

    center = variables.get("nvim_file_icon", "\uf15b"), name, details

    right = []

    for diagnostic, icon, count_color, priority in DIAGNOSTICS:
        count = int(variables.get(f"nvim_{diagnostic}", 0))
        if count:
            right.append(segment(priority, f"{icon} {count}", count_color))

    servers = variables.get("nvim_lsp_name")
    if servers:
        loading = variables.get("nvim_lsp_loading")
        icon = "\U000f05e0" if loading is None else LSP_FRAMES[min(int(float(loading) * 4), 4)]
        right.append(segment(50, f"{icon} {servers.replace(',', ', ')}", GREEN))

    return (label, color), left, center, right


def kitty_status(window):
    path = window.cwd_of_child or ""
    home = os.path.expanduser("~")
    short_path = "~" + path[len(home) :] if path == home or path.startswith(home + "/") else path

    left = []

    branch = git_branch(path)
    if branch:
        left.append(segment(60, f"\uf418 {branch}", MAGENTA))

    return ("TERMINAL", CYAN), left, ("\uf07b", short_path, []), []


def redraw_tab_bars(timer_id):
    for tab_manager in get_boss().all_tab_managers:
        tab_manager.mark_tab_bar_dirty()


# Keeps the uptime current while nothing else is redrawing the bar
# This file runs again on config reload, so the id is kept on sys to replace the old timer
if hasattr(sys, "tab_bar_timer"):
    remove_timer(sys.tab_bar_timer)
sys.tab_bar_timer = add_timer(redraw_tab_bars, 60, True)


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
    global active_tab_index

    if tab.is_active:
        active_tab_index = index

    # The whole bar is drawn once, after every tab has been seen
    window = get_boss().active_window
    if not is_last or not window:
        return screen.cursor.x

    in_neovim = "nvim_mode" in window.user_vars
    status = neovim_status(window.user_vars) if in_neovim else kitty_status(window)
    mode, left, (icon, name, details), right = status

    left.insert(0, mode_badge(*mode))

    right += [
        block("\uf017", uptime(), RED),
        block("\uf2d0", f"{active_tab_index}/{index}", YELLOW),
    ]

    # Everything in the middle except the name itself
    extra_width = wcswidth(icon) + 1 + width(details)
    full_width = wcswidth(name) + extra_width

    drop_to_fit(left, right, screen.columns, full_width)

    left_parts = join(left)
    right_parts = join(right)
    left_width = width(left_parts)
    right_width = width(right_parts)

    space = screen.columns - 2 * max(left_width, right_width) - 4
    # Too narrow to center, so use whatever is free between the sides
    if space < min(full_width, MIN_CENTER):
        space = screen.columns - left_width - right_width - 4

    name = shorten(name, space - extra_width)
    center = [(f"{icon} {name}", None, None), *details] if name else []
    center_width = width(center)

    column = (screen.columns - center_width) // 2
    # Shifts off center only if a side would otherwise be covered
    column = max(left_width + 2, min(column, screen.columns - right_width - center_width - 2))

    screen.cursor.x = 0
    draw(screen, 0, left_parts)
    draw(screen, column, center)
    draw(screen, screen.columns - right_width, right_parts)

    return screen.cursor.x
