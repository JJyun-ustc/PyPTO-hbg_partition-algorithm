"""Rebuild two unpatched upstream trees and validate the exact blobs."""
import argparse
import csv
import hashlib
from pathlib import Path, PurePosixPath
import subprocess
import tarfile

HERE = Path(__file__).resolve().parent
CODE = HERE.parent
META = {
    'R': ('f1ddd45d497343d2576fc0f4c86ed5c043024723', 'dfd152c199da35e75b20337091118f868c2fab82', 784,
          '0f471295240b7ffa1e21d6c33a617c071348052240ef6e130e0a411ed0182dcb'),
    'O': ('9fbe239f7dff24a79ae4df8a39a80b1099d78c1e', 'dbf38b383dad7e1aa651eb3d6cc3f70d8252d7fb', 729,
          'fe3b68e26987b53cf22cf77671fc74ead25bf3d0d82440707dcc936f02c102f4'),
}


def restore(label, check=False, git_dir=None):
    commit, tree, count, expected = META[label]
    if git_dir:
        def git(*args):
            return subprocess.check_output(['git', '-C', git_dir, *args]).decode().strip()
        assert git('rev-parse', commit + '^{tree}') == tree
        blobs = {name: meta.split()[2] for meta, name in
                 (line.split('\t') for line in git('ls-tree', '-r', commit).splitlines())}
    archive = HERE/(label+'.tar.xz') if label == 'R' else CODE/'versions'/'base.tar.xz'
    assert hashlib.sha256(archive.read_bytes()).hexdigest() == (
        '57325e0a38499df274334102f816415ac920fe277049bb251e7e1f4a3064979a' if label=='R' else
        '1d7bc5b259af55aae18d6d54e2215b9c4a1653297b45dd9baa4e094f41e65c87')
    src = {}
    with tarfile.open(archive, 'r:xz') as tf:
        for item in tf:
            assert item.isfile() and item.name not in src and item.size < 5000000
            src[item.name] = tf.extractfile(item).read()
    assert len(src) == (count if label == 'R' else 732)
    with (HERE / (label + '.csv')).open(encoding='utf-8') as f:
        records = list(csv.DictReader(f))
    edits = 0
    files = {}
    lines = []
    for row in records:
        name = row['path']
        path = PurePosixPath(name)
        assert not path.is_absolute() and '..' not in path.parts and path.as_posix() == name
        assert ':' not in name and chr(92) not in name and name not in files
        b = src[name]
        if label == 'O' and (HERE / 'official' / name).is_file():
            b = (HERE / 'official' / name).read_bytes()
            edits += 1
        assert len(b) == int(row['bytes'])
        assert hashlib.sha1(b'blob ' + str(len(b)).encode() + bytes(1) + b).hexdigest() == row['git_blob']
        assert hashlib.sha256(b).hexdigest() == row['sha256']
        if git_dir:
            assert blobs[name] == row['git_blob'], name
        lines.append(row['sha256'] + '  ' + name + '\n')
        files[name] = b
    assert len(files) == count and edits == (6 if label == 'O' else 0)
    manifest = ''.join(lines).encode('utf8')
    assert hashlib.sha256(manifest).hexdigest() == expected
    root = CODE / 'work' / label
    sha = root.with_suffix('.sha256')
    if not check:
        root.mkdir(exist_ok=False, parents=True)
        for path, data in files.items():
            target = root / path
            target.parent.mkdir(exist_ok=True, parents=True)
            with target.open('xb') as f:
                f.write(data)
        sha.write_bytes(manifest)
    if root.exists():
        assert sha.read_bytes() == manifest
        for name, b in files.items():
            assert not (root / name).is_symlink() and (root / name).read_bytes() == b
    print('UPSTREAM', label, commit, tree, count, expected, 'verified')


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run without -O')
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('label', choices=list("OR"))
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--git-dir', help='Also verify all blob IDs against an upstream Git mirror')
    args = ap.parse_args()
    restore(args.label, args.check, args.git_dir)
