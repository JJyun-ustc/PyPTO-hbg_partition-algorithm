#!/usr/bin/env bash
set -eo pipefail
source "$(dirname "$0")/env.sh"
dest=$1
[[ $dest == "$LAB/"* && $dest != *..* ]]
mkdir "$dest"
cd "$PACK/simpler"
source .venv/bin/activate
export PATH="$VIRTUAL_ENV/bin:/data/hbg/env/bin:$PATH"
for form in graph flat; do
    python -Bu "$PACK/tools/operator_bytes.py" "$form" "$dest/$form.csv"
done
cmp "$dest/graph.csv" "$dest/flat.csv"
echo "Both CPU regenerations agree in all input and Golden digests"
