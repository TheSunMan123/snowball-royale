# Safe edits for the very long lines in src/. Every old string must appear exactly once (or `count` times), otherwise nothing is written.
# from tools.patch import patch;  patch('src/ui.js', [('old', 'new'), ('old2', 'new2', 2)])
def patch(path, edits):
    s = open(path).read()
    for e in edits:
        old, new, n = e[0], e[1], e[2] if len(e) > 2 else 1
        assert s.count(old) == n, (path, s.count(old), old[:90])
        s = s.replace(old, new)
    open(path, 'w').write(s)
