"""Count locals active at the top level of a Lua chunk (what the 200-local limit measures)."""
import re, sys
src = open(sys.argv[1], encoding='utf-8').read()
# strip comments and strings
src = re.sub(r'--\[(=*)\[.*?\]\1\]', '', src, flags=re.S)
src = re.sub(r'--[^\n]*', '', src)
src = re.sub(r'\[(=*)\[.*?\]\1\]', '""', src, flags=re.S)
src = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', src)
src = re.sub(r"'(?:[^'\\\n]|\\.)*'", "''", src)
toks = re.findall(r'[A-Za-z_][A-Za-z0-9_]*|\S', src)
depth = 0; pending_loop = 0; count = 0; names = []
i = 0
while i < len(toks):
    t = toks[i]
    if t in ('for', 'while'): depth += 1; pending_loop += 1
    elif t == 'do':
        if pending_loop: pending_loop -= 1
        else: depth += 1
    elif t in ('function', 'if', 'repeat'): depth += 1
    elif t in ('end', 'until'): depth -= 1
    elif t == 'local' and depth == 0:
        if toks[i+1] == 'function':
            count += 1; names.append(toks[i+2]); depth += 1; i += 3; continue
        j = i + 1
        while re.match(r'[A-Za-z_]', toks[j]):
            count += 1; names.append(toks[j]); j += 1
            if toks[j] == ',': j += 1
            else: break
        i = j; continue
    i += 1
print(count)
if len(sys.argv) > 2: print(" ".join(names))
