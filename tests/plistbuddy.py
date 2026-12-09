#!/usr/bin/env python3
"""The part of /usr/libexec/PlistBuddy that install/efi-27.sh uses, for the tests on Linux:
   plistbuddy.py -c 'Print :A:0:B' [-c ...] file.plist   (Print, Set, Add <key> dict|string|bool [value])"""
import plistlib, shlex, sys

def walk(root, path):
    keys = [k for k in path.split(':') if k]
    node = root
    for k in keys[:-1]:
        node = node[int(k)] if isinstance(node, list) else node[k]
    return node, (keys[-1] if keys else None)

def child(node, key):
    return node[int(key)] if isinstance(node, list) else node[key]

def main(argv):
    cmds, f = [], argv[-1]
    i = 0
    while i < len(argv) - 1:
        if argv[i] == '-c':
            cmds.append(argv[i + 1]); i += 2
        else:
            i += 1
    with open(f, 'rb') as h:
        root = plistlib.load(h)
    changed = False
    for c in cmds:
        verb, rest = c.split(' ', 1)
        if verb == 'Print':
            parent, key = walk(root, rest)
            try:
                v = child(parent, key)
            except (KeyError, IndexError, ValueError):
                print('Print: Entry, "%s", Does Not Exist' % rest, file=sys.stderr); return 1
            print('true' if v is True else 'false' if v is False else v)
        elif verb == 'Set':
            path, val = rest.split(' ', 1) if ' ' in rest else (rest, '')
            parent, key = walk(root, path)
            try:
                old = child(parent, key)
            except (KeyError, IndexError, ValueError):
                print('Set: Entry, "%s", Does Not Exist' % path, file=sys.stderr); return 1
            new = (val == 'true') if isinstance(old, bool) else val
            if isinstance(parent, list): parent[int(key)] = new
            else: parent[key] = new
            changed = True
        elif verb == 'Add':
            parts = rest.split(' ', 2)
            path, typ, val = parts[0], parts[1], (parts[2] if len(parts) > 2 else '')
            parent, key = walk(root, path)
            new = {} if typ == 'dict' else [] if typ == 'array' else (val == 'true') if typ == 'bool' else val
            if isinstance(parent, list):
                if int(key) != len(parent): print('Add: index', file=sys.stderr); return 1
                parent.append(new)
            else:
                if key in parent: print('Add: Entry Already Exists', file=sys.stderr); return 1
                parent[key] = new
            changed = True
        else:
            print('unsupported: ' + verb, file=sys.stderr); return 1
    if changed:
        with open(f, 'wb') as h:
            plistlib.dump(root, h)
    return 0

if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
