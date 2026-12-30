"""Rebuild five unpatched upstream trees and validate the exact blobs."""
import argparse
import csv
import hashlib
from pathlib import Path, PurePosixPath
import subprocess
import tarfile

HERE = Path(__file__).resolve().parent
CODE = HERE.parent
META = {
    'U': ('e02b28c98c4a8d9aa0e8795696018b3717650819', '67ecb348101a581a396c6f6e7468ed79b3d9b1f4', 782,
          '0cda83e5ef4d7f3d3afeec677d7f3a4084d1ef72139187ae0a234c8f68220709'),
    'R': ('f1ddd45d497343d2576fc0f4c86ed5c043024723', 'dfd152c199da35e75b20337091118f868c2fab82', 784,
          '0f471295240b7ffa1e21d6c33a617c071348052240ef6e130e0a411ed0182dcb'),
    'L': ('18431ce77d719b5e04e87f33a759ab111544b865', '923c851a023dcf395265496d5f1151feddec7511', 918,
          '11fb62fe2199c257fae16a4a4a9b82ee945a8047a96b239177c0a0aaeb3712f3'),
    'O': ('9fbe239f7dff24a79ae4df8a39a80b1099d78c1e', 'dbf38b383dad7e1aa651eb3d6cc3f70d8252d7fb', 729,
          'fe3b68e26987b53cf22cf77671fc74ead25bf3d0d82440707dcc936f02c102f4'),
    'S': ('f06204fd559edc333356d1fa1dd0219aed436ea4', '0d97691e363c4195a81b69474a422fbb11f707c0', 732,
          'cef3e27f98fce43676865c2e70d90875579eaf2a2d22868cfa8609d9157775b9'),
}


def restore(label, check=False, git_dir=None):
    commit, tree, count, expected = META[label]
    if git_dir:
        def git(*args):
            return subprocess.check_output(['git', '-C', git_dir, *args]).decode().strip()
        assert git('rev-parse', commit + '^{tree}') == tree
        blobs = {name: meta.split()[2] for meta, name in
                 (line.split('\t') for line in git('ls-tree', '-r', commit).splitlines())}
    archive = HERE/(label+'.tar.xz') if label in 'LRU' else CODE/'versions'/'base.tar.xz'
    assert hashlib.sha256(archive.read_bytes()).hexdigest() == (
        '300ae83562210ee62784aca1e0515ecfe2251a6e5b2b40dfb9909314311bcadc' if label=='U' else
        '57325e0a38499df274334102f816415ac920fe277049bb251e7e1f4a3064979a' if label=='R' else
        'd5c25ad9353ebcc822d08ebe256312b8154c7644ba94a218102faec1abb98361' if label=='L' else
        '1d7bc5b259af55aae18d6d54e2215b9c4a1653297b45dd9baa4e094f41e65c87')
    src = {}
    with tarfile.open(archive, 'r:xz') as tf:
        for item in tf:
            assert item.isfile() and item.name not in src and item.size < 5000000
            src[item.name] = tf.extractfile(item).read()
    assert len(src) == (count if label in 'LRU' else 732)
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
    ap.add_argument('label', choices=sorted(META))
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--git-dir', help='Also verify all blob IDs against an upstream Git mirror')
    args = ap.parse_args()
    restore(args.label, args.check, args.git_dir)
