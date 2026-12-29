# Copy to env/site.local.sh and configure it inside the job environment.
# Set paths using local configuration. Never commit tokens or local machine paths.
# If CANN and PTOAS are already available, no additional setup is needed.
if [[ -n ${HBG_CANN_SETUP:-} ]]; then
    source "$HBG_CANN_SETUP"
fi
# Optional exports for build.sh
# export HBG_PYTHON=python3.10
# export PTO_ISA_SRC=...    # absolute path to a clean checkout at the recorded pin
# export HBG_ARCH_CHECK=... # optional site precheck accepting the argument a2a3
