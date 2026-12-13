"""Render just the public synthetic outputs, without external assets."""
from html import escape
from string import Template


def write_report(root, frames, sample):
    labels = {
        "empty": ("初始空帧", "No rows in the initial snapshot.", "初始快照没有记录。"),
        "present": ("首次出现", "A row is present without a distance.", "记录已出现，距离字段为空。"),
        "expired": ("记录过期", "The same input is now stale.", "复用原始输入，记录已过期。"),
        "refreshed": ("重新出现", "A new timestamp brings the row back.", "更新输入时间后，记录重新出现。"),
        "cleared": ("清空输入", "An empty snapshot clears the view.", "空快照清空当前视图。"),
    }
    steps = []
    for i in range(1, len(frames) + 1):
        row = frames[i]
        title, en, zh = labels[row.label]
        steps.append(
            f'<button type="button" data-status="{escape(row.status)}" '
            f'data-en="{en}" data-zh="{zh}" aria-pressed="false">'
            f'<b>{row.now:g} s</b>{escape(row.label.title())} · {title}</button>'
        )
    results = []
    for name in ("first", "stale"):
        tick = sample[name]
        results.append(
            f'<tr><th>{name}</th><td>{len(tick.tasks)}</td>'
            f'<td>{escape(tick.effects.status)}</td><td>{tick.effects.applied}</td></tr>'
        )
    template = Template((root / "tools" / "report.html").read_text(encoding="utf-8"))
    page = template.substitute(steps="\n".join(steps), results="\n".join(results))
    (root / "preview.html").write_text(page, encoding="utf-8")
