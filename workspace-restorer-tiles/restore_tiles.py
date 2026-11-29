#!/usr/bin/env python3
"""Rebuild supported dwindle arrangements after Workspace Restorer has launched apps."""
import json
import re
import subprocess
import sys
import time
from collections import Counter


def query(what):
    return json.loads(subprocess.check_output(['hyprctl', '-j', what], text=True, timeout=5))


def dispatch(code):
    result = subprocess.run(['hyprctl', 'dispatch', code], capture_output=True, text=True, timeout=5)
    if result.returncode or result.stdout.strip() != 'ok':
        raise RuntimeError(f'dispatch rejected: {result.stdout.strip()} {result.stderr.strip()}')
    time.sleep(0.15)


def shape(windows):
    """Recognize side-by-side or full-height left + two stacked right tiles."""
    if len(windows) not in (2, 3):
        return None
    for w in windows:
        if w.get('floating') or w.get('fullscreen') or not re.fullmatch(r'[A-Za-z0-9_.-]{1,128}', w.get('class', '')):
            return None
        if not all(isinstance(v, (int, float)) and not isinstance(v, bool) and 0 <= v <= 16384 for v in w.get('size', [])) or len(w.get('size', [])) != 2:
            return None
        if not all(isinstance(v, (int, float)) and not isinstance(v, bool) and -16384 <= v <= 16384 for v in w.get('position', [])) or len(w.get('position', [])) != 2:
            return None
    ordered = sorted(windows, key=lambda w: (w['position'][0], w['position'][1]))
    left = ordered[0]
    right = sorted(ordered[1:], key=lambda w: w['position'][1])
    if right[0]['position'][0] < left['position'][0] + left['size'][0] - 30:
        return None
    if len(right) == 2:
        a, b = right
        if abs(a['position'][0] - b['position'][0]) > 30 or b['position'][1] < a['position'][1] + a['size'][1] - 30:
            return None
        if abs(left['size'][1] - (b['position'][1] + b['size'][1] - left['position'][1])) > 60:
            return None
    elif abs(left['position'][1] - right[0]['position'][1]) > 30:
        return None
    return [left] + right


def reconstruct(workspace, saved, live):
    ordered = shape(saved)
    if not ordered:
        return 'unsupported arrangement'
    classes = [w['class'].lower() for w in ordered]
    if any(n != 1 for n in Counter(classes).values()):
        return 'duplicate app classes'
    tiles = [w for w in live if str(w.get('workspace', {}).get('name')) == workspace and w.get('mapped') and not w.get('floating') and not w.get('fullscreen')]
    if Counter(str(w.get('class', '')).lower() for w in tiles) != Counter(classes):
        return 'missing or additional tiled windows'
    addresses = {w['class'].lower(): w['address'] for w in tiles}
    if any(not re.fullmatch(r'0x[0-9a-fA-F]+', a) for a in addresses.values()):
        return 'invalid window address'
    # Moving windows to a private scratch workspace avoids closing apps or
    # disturbing unmatched windows. Always return any staged window on error.
    stage = 'special:wsrestoretiles'
    if any(w.get('workspace', {}).get('name') == stage for w in live):
        return 'staging workspace already occupied'
    moved = []
    try:
        for w in ordered:
            addr = addresses[w['class'].lower()]
            dispatch("hl.dsp.window.move({workspace='%s',follow=false,window='address:%s'})" % (stage, addr))
            moved.append(addr)
        dispatch("hl.dsp.focus({workspace='%s'})" % workspace)
        for i, w in enumerate(ordered):
            if i:
                prev = addresses[ordered[i - 1]['class'].lower()]
                dispatch("hl.dsp.focus({window='address:%s'})" % prev)
            addr = addresses[w['class'].lower()]
            dispatch("hl.dsp.window.move({workspace='%s',follow=false,window='address:%s'})" % (workspace, addr))
            moved.remove(addr)
        left = ordered[0]
        addr = addresses[left['class'].lower()]
        dispatch("hl.dsp.window.resize({x=%d,y=%d,relative=false,window='address:%s'})" % (int(left['size'][0]), int(left['size'][1]), addr))
        if len(ordered) == 3:
            top = ordered[1]
            addr = addresses[top['class'].lower()]
            current = next(w for w in query('clients') if w['address'] == addr)
            dispatch("hl.dsp.window.resize({x=%d,y=%d,relative=false,window='address:%s'})" % (current['size'][0], int(top['size'][1]), addr))
        current = {w['address']: w for w in query('clients')}
        if any(max(abs(current[addresses[w['class'].lower()]][key][i] - w[src][i]) for key, src in [('at', 'position'), ('size', 'size')] for i in (0, 1)) > 35 for w in ordered):
            return 'geometry differs after reconstruction'
        return 'restored'
    finally:
        for addr in moved:
            try:
                dispatch("hl.dsp.window.move({workspace='%s',follow=false,window='address:%s'})" % (workspace, addr))
            except Exception as exc:
                print('could not return staged window:', exc, file=sys.stderr)


def main():
    with open(sys.argv[1], encoding='utf8') as f:
        profile = json.load(f)
    by_ws = {}
    for w in profile.get('windows', []):
        ws = str(w.get('workspace', ''))
        if re.fullmatch(r'[1-9][0-9]{0,5}', ws) and not w.get('floating') and not w.get('fullscreen'):
            by_ws.setdefault(ws, []).append(w)
    workspace_info = {str(w['id']): w for w in query('workspaces')}
    current_monitors = {m.get('name'): m for m in query('monitors')}
    saved_monitors = {m.get('name'): m for m in profile.get('monitors', [])}
    failures = []
    for ws, saved in by_ws.items():
        if len(saved) < 2:
            continue
        if workspace_info.get(ws, {}).get('tiledLayout') != 'dwindle':
            print(f'[tiles] workspace {ws}: unsupported layout', flush=True)
            failures.append(ws)
            continue
        name = saved[0].get('monitor')
        previous, current = saved_monitors.get(name, {}), current_monitors.get(name, {})
        if not previous or not current or any(previous.get(k) != current.get(k) for k in ('x', 'y', 'width', 'height', 'scale', 'transform')):
            print(f'[tiles] workspace {ws}: monitor geometry changed', flush=True)
            failures.append(ws)
            continue
        try:
            result = reconstruct(ws, saved, query('clients'))
        except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
            result = f'error: {exc}'
        print(f'[tiles] workspace {ws}: {result}', flush=True)
        if result != 'restored':
            failures.append(ws)
    if failures:
        subprocess.run(['notify-send', '-a', 'Workspace Restorer', 'Layout incompleto', 'Confira last-restore.log; desktops: ' + ', '.join(failures)], check=False)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
