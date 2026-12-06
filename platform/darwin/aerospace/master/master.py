#!/opt/homebrew/bin/python3
"""Maintain master-left tiling on membership changes, without changing focus."""
import json
import logging
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
AERO = '/opt/homebrew/bin/aerospace'
FIELDS = '%{window-id}|%{workspace}|%{window-layout}|%{window-is-fullscreen}|%{monitor-appkit-nsscreen-screens-id}'
logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')

def run(*args):
    return subprocess.check_output([AERO, *map(str, args)], text=True, timeout=5).strip()

def snapshot():
    groups = {}
    for line in run('list-windows', '--all', '--format', FIELDS).splitlines():
        wid, ws, layout, full, monitor = line.split('|')
        if layout == 'floating':
            continue
        group = groups.setdefault(ws, {'ids': [], 'full': False, 'monitor': int(monitor)})
        group['ids'].append(int(wid))
        group['full'] |= full == 'true'
    return groups

def arrange(ws, ids, width):
    # Keep the first surviving window as master; focus is never modified.
    master = ids[0]
    run('flatten-workspace-tree', '--workspace', ws)
    run('layout', '--workspace', ws, '--root', 'h_tiles')
    ordered = list(ids)
    for wid in reversed(ordered):
        for _ in range(len(ids)):
            run('move', '--window-id', wid, '--boundaries', 'workspace', '--boundaries-action', 'stop', 'left')
    for wid in reversed(ordered[1:-1]):
        run('join-with', '--window-id', wid, 'right')
    run('balance-sizes', '--workspace', ws)
    if len(ids) > 1:
        run('resize', '--window-id', master, 'width', round(width * .6))
    logging.info('Arranged %s: master=%s windows=%s', ws, master, ordered)

def main():
    previous = {}
    orders = {}
    while True:
        try:
            groups = snapshot()
            for ws in set(previous) - set(groups):
                previous.pop(ws)
                orders.pop(ws, None)
            widths = None
            for ws, group in groups.items():
                live = group['ids']
                order = [wid for wid in orders.get(ws, []) if wid in live]
                order += [wid for wid in live if wid not in order]
                orders[ws] = order
                signature = (tuple(sorted(live)), group['monitor'], group['full'])
                if signature == previous.get(ws):
                    continue
                # Leave fullscreen untouched, then reflow when it exits.
                if group['full']:
                    previous[ws] = signature
                    continue
                if widths is None:
                    widths = json.loads(subprocess.check_output([str(ROOT / 'screen-widths')], text=True, timeout=5))
                arrange(ws, order, widths[group['monitor'] - 1])
                previous[ws] = signature
        except Exception:
            logging.exception('Master layout update failed; retrying in two seconds')
            time.sleep(2)
        time.sleep(.75)

if __name__ == '__main__':
    main()
