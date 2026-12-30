# Copy to site.local.sh after replacing the paths with local dependencies.
# Initialize the compiler and runtime in each queue job.
eval "$(pypto-setup --export)"
source "$ASCEND_HOME_PATH/set_env.sh"
# Each must point to an offline, clean local Git checkout or bare repository.
export PTO_ISA_SRC="$ROOT/deps/pto-isa"
export PTO_ISA_SWITCH="$ROOT/deps/pto-isa-switch"
export PTO_ISA_CURRENT="$ROOT/deps/pto-isa-current"
# Optional if your environment needs additional Python paths
# export HBG_PTH="$ROOT/deps/site.pth"
# export HBG_PYTHON=python3.10
