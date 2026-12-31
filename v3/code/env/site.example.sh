# Optional local site setup. Supply only offline, pinned dependencies.
eval "$(pypto-setup --export)"
source "$ASCEND_HOME_PATH/set_env.sh"
export PTO_ISA_SRC="$ROOT/../deps/pto-isa"
export PTO_ISA_SWITCH="$ROOT/../deps/pto-materialize.git"
# export HBG_PTH="$ROOT/../deps/site.pth"
# export HBG_PYTHON=python3.10
