"""Minimal Lua 5.1 checker: block balance + scope-aware unknown-identifier report."""
import re, sys
src = open(sys.argv[1], encoding='utf-8').read()
KW = set("and break do else elseif end false for function if in local nil not or repeat return then true until while".split())
toks = []  # (type, value, line)
i, line, n = 0, 1, len(src)
while i < n:
    c = src[i]
    if c == '\n': line += 1; i += 1; continue
    if c in ' \t\r': i += 1; continue
    if src.startswith('--', i):
        m = re.match(r'--\[(=*)\[', src[i:])
        if m:
            close = ']' + m.group(1) + ']'; j = src.index(close, i); line += src[i:j].count('\n'); i = j + len(close); continue
        j = src.find('\n', i); i = n if j < 0 else j; continue
    m = re.match(r'\[(=*)\[', src[i:])
    if m:
        close = ']' + m.group(1) + ']'; j = src.index(close, i); toks.append(('str', '', line)); line += src[i:j].count('\n'); i = j + len(close); continue
    if c in '"\'':
        j = i + 1
        while src[j] != c:
            if src[j] == '\\': j += 1
            if src[j] == '\n': print(f"line {line}: newline in string"); break
            j += 1
        toks.append(('str', src[i+1:j], line)); i = j + 1; continue
    m = re.match(r'0x[0-9a-fA-F]+|\d+\.?\d*(?:[eE][+-]?\d+)?|\.\d+', src[i:])
    if m and (c.isdigit() or (c == '.' and i+1 < n and src[i+1].isdigit())):
        toks.append(('num', m.group(0), line)); i += len(m.group(0)); continue
    m = re.match(r'[A-Za-z_][A-Za-z0-9_]*', src[i:])
    if m:
        w = m.group(0); toks.append(('kw' if w in KW else 'name', w, line)); i += len(w); continue
    for op in ('...', '..', '==', '~=', '<=', '>=', '::'):
        if src.startswith(op, i): toks.append(('op', op, line)); i += len(op); break
    else:
        toks.append(('op', c, line)); i += 1

# --- block balance
stack = []
for k, (t, v, ln) in enumerate(toks):
    if t == 'kw':
        if v in ('function', 'if', 'do', 'repeat'):
            stack.append((v, ln))
        elif v in ('for', 'while'):
            stack.append((v, ln))
        elif v == 'do' : pass
        elif v == 'end':
            if not stack: print(f"line {ln}: unexpected 'end'"); continue
            stack.pop()
        elif v == 'until':
            if not stack or stack[-1][0] != 'repeat': print(f"line {ln}: unexpected 'until'")
            else: stack.pop()
# 'for'/'while' push and then their 'do' also pushes: fix by removing the do that follows for/while
stack = []; pending_loop = 0; errors = 0
for k, (t, v, ln) in enumerate(toks):
    if t != 'kw': continue
    if v in ('for', 'while'): stack.append((v, ln)); pending_loop += 1
    elif v == 'do':
        if pending_loop: pending_loop -= 1
        else: stack.append(('do', ln))
    elif v in ('function', 'if', 'repeat'): stack.append((v, ln))
    elif v == 'end':
        if not stack: print(f"line {ln}: unexpected end"); errors += 1
        else:
            top = stack.pop()
            if top[0] == 'repeat': print(f"line {ln}: 'end' closes repeat from {top[1]}"); errors += 1
    elif v == 'until':
        if not stack or stack[-1][0] != 'repeat': print(f"line {ln}: bad until"); errors += 1
        else: stack.pop()
if stack: print("unclosed blocks:", stack[-5:]); errors += 1
# parens/brackets
pairs = {')': '(', ']': '[', '}': '{'}; st = []
for t, v, ln in toks:
    if t != 'op': continue
    if v in '([{': st.append((v, ln))
    elif v in ')]}':
        if not st or st[-1][0] != pairs[v]: print(f"line {ln}: unbalanced {v}"); errors += 1
        else: st.pop()
if st: print("unclosed brackets:", st[-5:]); errors += 1

# --- scope analysis
GLOBALS = set(sys.argv[2].split(',')) if len(sys.argv) > 2 else set()
scopes = [set()]
blockstack = []   # each entry: kind, pushes scope?
unknown = {}
def declared(name): return any(name in s for s in scopes)
k = 0
pending = []  # names to declare at end of current statement (local a = ...)
def flush():
    global pending
    for nm in pending: scopes[-1].add(nm)
    pending = []
brace_depth = 0
while k < len(toks):
    t, v, ln = toks[k]
    prev = toks[k-1] if k else ('op', '', 0)
    nxt = toks[k+1] if k + 1 < len(toks) else ('op', '', 0)
    if t == 'kw' and v == 'local':
        if nxt[1] == 'function':
            scopes[-1].add(toks[k+2][1]); k += 1; continue
        j = k + 1; names = []
        while toks[j][0] == 'name':
            names.append(toks[j][1]); j += 1
            if toks[j][1] == ',': j += 1
            else: break
        if toks[j][1] == '=':
            pending = names; k = j + 1; continue
        for nm in names: scopes[-1].add(nm)
        k = j; continue
    if t == 'kw' and v == 'function':
        flush()
        # find params
        j = k + 1
        while toks[j][1] != '(': j += 1
        params = []
        j += 1
        while toks[j][1] != ')':
            if toks[j][0] == 'name': params.append(toks[j][1])
            j += 1
        # function name (global form) e.g. function foo.bar() -> 'foo' is a use
        if toks[k+1][0] == 'name' and toks[k+1][1] not in params and k+1 < j:
            nm = toks[k+1][1]
            if not declared(nm) and nm not in GLOBALS: unknown.setdefault(nm, ln)
        s = set(params)
        if toks[k+2][1] == ':': s.add('self')
        scopes.append(s); blockstack.append('function'); k = j + 1; continue
    if t == 'kw' and v == 'for':
        flush()
        j = k + 1; names = []
        while toks[j][1] not in ('=', 'in'):
            if toks[j][0] == 'name': names.append(toks[j][1])
            j += 1
        blockstack.append(('for', set(names))); k = j + 1; continue
    if t == 'kw' and v == 'do':
        top = blockstack[-1] if blockstack else None
        if isinstance(top, tuple) and top[0] == 'for' and not top[1] == 'opened':
            blockstack[-1] = ('forbody',); scopes.append(set(top[1]))
        elif top == 'while':
            blockstack[-1] = 'whilebody'; scopes.append(set())
        else:
            blockstack.append('do'); scopes.append(set())
        k += 1; continue
    if t == 'kw' and v == 'while': flush(); blockstack.append('while'); k += 1; continue
    if t == 'kw' and v in ('if',): flush(); blockstack.append('if'); scopes.append(set()); k += 1; continue
    if t == 'kw' and v in ('elseif', 'else'):
        if v == 'else' or v == 'elseif':
            flush(); scopes[-1] = set()
        k += 1; continue
    if t == 'kw' and v == 'repeat': blockstack.append('repeat'); scopes.append(set()); k += 1; continue
    if t == 'kw' and v in ('end', 'until'):
        flush()
        if blockstack: blockstack.pop()
        if len(scopes) > 1: scopes.pop()
        k += 1; continue
    if t == 'op' and v == '{': brace_depth += 1
    if t == 'op' and v == '}': brace_depth -= 1
    if t == 'name':
        is_field = prev[1] in ('.', ':')
        is_key = brace_depth > 0 and nxt[1] == '=' and prev[1] in ('{', ',', ';')
        if not is_field and not is_key and not declared(v) and v not in GLOBALS:
            # assignment to a global? report anyway
            unknown.setdefault(v, ln)
    # statement end heuristics for pending locals: next token begins a new statement
    if pending and t in ('name', 'str', 'num', 'op') :
        nt = nxt
        if nt[0] == 'kw' and nt[1] in ('local', 'if', 'for', 'while', 'return', 'end', 'do', 'repeat', 'function', 'else', 'elseif', 'until', 'break'):
            if brace_depth == 0: flush()
        elif nt[0] == 'name' and t in ('name', 'str', 'num') or (t == 'op' and v in (')', '}', ']') and nt[0] == 'name'):
            if brace_depth == 0 and toks[k+2][1] in ('=', '(', ':', '.', '[', ','): flush()
    k += 1
print("errors:", errors)
print("unknown identifiers:", sorted(unknown.items(), key=lambda x: x[1]))
