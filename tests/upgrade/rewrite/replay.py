"""Offline Arch regression. Usage: python3 -I replay.py OLD.tar.gz NEW.tar.gz"""
import hashlib
import io
import os
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

PINS = {
    '0.0.25': '0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84',
    '0.0.26': '48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6',
}
OLD, NEW = PINS
B = '/compiler/blood'
REWRITE = [B, 'rewrite', '--to', NEW, '--from', OLD]
FIXTURE = Path(__file__).resolve().parent / 'fixture'


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def verified(version, path):
    with open(path, 'rb') as source:
        data = source.read(150_000_001)
    digest = hashlib.sha256(data).hexdigest()
    require(len(data) <= 150_000_000 and digest == PINS[version], f'{version}: SHA-256 mismatch')
    print(version, digest)
    return data


def sandbox(root, version, phase, files):
    print('\n#', phase, version)
    work = root / phase
    pkg = work / 'pkg'
    pkg.mkdir(parents=True)
    for name, data in files.items():
        (pkg / name).write_bytes(data)
    for name in ('home', 'cache'):
        (work / name).mkdir()
    base = ['/usr/bin/bwrap', '--unshare-all', '--die-with-parent', '--new-session',
            '--clearenv', '--ro-bind', '/usr', '/usr', '--symlink', 'usr/bin', '/bin',
            '--symlink', 'usr/lib', '/lib', '--symlink', 'usr/lib', '/lib64',
            '--dev', '/dev', '--proc', '/proc', '--tmpfs', '/tmp',
            '--ro-bind', root / version, '/compiler', '--bind', work, '/work',
            '--setenv', 'HOME', '/work/home', '--setenv', 'PATH', '/usr/bin',
            '--setenv', 'LC_ALL', 'C', '--setenv', 'BLOOD_CACHE_DIR', '/work/cache',
            '--setenv', 'BLOOD_OFFLINE', '1', '--setenv', 'BLOOD_NO_VERDICT_CACHE', '1',
            '--chdir', '/work/pkg']

    def run(*args, local=False, code=0, stdin=b''):
        override = ['--setenv', 'BLOOD_TOOLCHAIN', 'local'] if local else []
        p = subprocess.run(base + override + ['--', *args], input=stdin,
                           capture_output=True, check=False, timeout=120, env={'PATH': '/usr/bin'})
        print('local' if local else '$', *args, stdin.hex(), 'exit', p.returncode, repr(p.stdout), repr(p.stderr))
        require(p.returncode == code, f'unexpected exit for {args}')
        require(not (p.stdout if code else p.stderr), 'unexpected output stream')
        return p.stderr if code else p.stdout
    return pkg, run


VERSIONS = {
    OLD: b'blood 0.0.25 (store vintage #e480e909)\n',
    NEW: b'blood 0.0.26 (#9278c48e, store vintage #33f2e756)\n',
}
CASES = {0: b'\x03SD\x00', 1: b'\x03SW\x01', 127: b'\x03SW\x7f',
         128: b'\x03RW\x80', 255: b'\x03RW\xff'}
NOTE = b'main.blood:20:13: std.bytes.Writer.new: removed; use Vec.new<u8>()'


def snapshot(pkg):
    return {p.name: p.read_bytes() for p in pkg.iterdir() if p.name != ".git"}


def clean(root, version, phase, files):
    pkg, run = sandbox(root, version, phase, files)
    require(run(B, '--version') == VERSIONS[version], 'wrong driver')
    require(run(B, 'pkg', 'lock', '--offline') == b'pkg: 0 verified dependencies\n', 'unexpected deps')
    locked = snapshot(pkg)
    require(locked == {**files, 'package.lock': locked['package.lock']}, 'lock changed sources')
    require(run(B, 'check') == b'ok: check\n', 'check failed')
    require(run(B, 'lint') == b'ok: 0 lint findings\n', 'lint findings')
    require(run(B, 'test') == b'ok listed=0 picked=2 executed=2 passed=2 failed=0 skipped=0 refused=0\n',
            'expected two fresh tests')
    exe = pkg / 'probe'
    require(not exe.exists(), 'stale binary')
    run(B, 'build', '-o', './probe')
    with exe.open('rb') as built:
        require(built.read(4) == b'\x7fELF', 'expected native ELF')
    outputs = {n: run('./probe', stdin=bytes([n])) for n in CASES}
    require(outputs == CASES, 'wrong native frames')
    require({p.name for p in pkg.iterdir() if p.name != ".git"} == set(locked) | {'probe'} and
            all((pkg / name).read_bytes() == data for name, data in locked.items()),
            'unexpected package changes')
    stores = sorted(p.name for p in (pkg.parent / 'cache').glob('v1/ws/*/f*') if p.is_dir())
    print('store:', stores)
    require(stores == (['f37'] if version == OLD else ['f43']), 'wrong store')
    return locked, outputs


def replay(root):
    original = {name: (FIXTURE / name).read_bytes() for name in ('main.blood', 'package.blood')}
    before, baseline = clean(root, OLD, 'before', original)
    pkg, run = sandbox(root, NEW, 'migration', before)
    require(run(B, '--version', local=True) == VERSIONS[NEW], 'wrong rewrite driver')
    require(run(B, 'pkg', 'update', '--offline', local=True) == b'pkg: update: unchanged\n',
            'unexpected dependency update')
    require(snapshot(pkg) == before, 'dependency-free update changed the package')
    preview = run(*REWRITE, local=True)
    require(snapshot(pkg) == before and NOTE in preview and b'2 files would change, 1 note.' in preview,
            'unexpected preview or write')
    # Use a new Git repository inside the disposable mount, never the user's index.
    run('git', 'init', '-q', '-b', 'baseline')
    run('git', 'add', 'main.blood', 'package.blood', 'package.lock')
    run('git', '-c', 'user.name=Fixture', '-c', 'user.email=test@example.invalid',
        'commit', '-q', '-m', 'baseline')
    require(not run('git', 'status', '--porcelain'), 'dirty baseline')
    applied = run(*REWRITE, '--apply', local=True)
    require(NOTE in applied and b'2 files changed, 1 note.' in applied, 'missing edit or note')
    expected = dict(before)
    for name in (b'std.sys.FileAdvice', b'std.MmapAdvice'):
        require(expected['main.blood'].count(name) == 1 and name in preview, 'missing rename')
        expected['main.blood'] = expected['main.blood'].replace(name, b'std.sys.AccessAdvice')
    expected['package.blood'] = before['package.blood'].replace(b'"0.0.25"', b'"0.0.26"')
    require(snapshot(pkg) == expected, 'unexpected applied edits')
    require(run(B, '--version') == VERSIONS[NEW], 'new pin did not select expected driver')
    again = run(*REWRITE)
    require(NOTE in again and again.endswith(b'0 files would change, 1 note.\n')
            and snapshot(pkg) == expected, 'residual note lost')
    for args in [('check',), ('build', '-o', './probe')]:
        error = run(B, *args, code=1)
        require(error.startswith(b'[load] rejected unbound_name: std.bytes.Writer is not bound;')
                and b'at main.blood:20:13\n' in error and not (pkg / 'probe').exists(),
                'expected Writer refusal without executable')

    source = pkg / 'main.blood'
    repaired = (source.read_bytes().replace(b'std.bytes.Writer.new()', b'Vec.new<u8>()')
                .replace(b'w.push_u8(', b'w.push(').replace(b'w.put_u8(0, 3)', b'w[0] = 3')
                .replace(b'w.into_vec()', b'w'))
    print('repair: Writer -> Vec, push_u8 -> push, put_u8 -> index assignment, drop into_vec')
    source.write_bytes(repaired)
    fixed = snapshot(pkg)
    require(fixed == {**expected, 'main.blood': repaired}, 'unexpected repair')
    final = run(*REWRITE)
    require(final == b'0 files would change.\n' and snapshot(pkg) == fixed, 'repair incomplete')
    upgraded, outputs = clean(root, NEW, 'repaired', fixed)
    require(upgraded == fixed and outputs == baseline, 'upgrade mismatch')

    for name, data in before.items():
        (pkg / name).write_bytes(data)
    restored = snapshot(pkg)
    require(restored == before, 'rollback snapshot mismatch')
    require(clean(root, OLD, 'rollback', restored) == (before, baseline), 'rollback mismatch')
    print('PASS: before, repaired, rollback. Exact package rollback and native output parity.')


if __name__ == '__main__':
    require(os.getuid() != 0 and os.geteuid() != 0, 'run as a normal user')
    require(len(sys.argv) == 3, __doc__)
    blobs = {v: verified(v, path) for v, path in zip(PINS, sys.argv[1:], strict=True)}
    with tempfile.TemporaryDirectory(prefix='advice-') as tmp:
        root = Path(tmp)
        for version, blob in blobs.items():
            with tarfile.open(fileobj=io.BytesIO(blob), mode='r:gz') as bundle:
                require(all(x.isfile() or x.isdir() for x in bundle), 'unexpected archive member')
                bundle.extractall(root / version, filter='data')
        replay(root)
