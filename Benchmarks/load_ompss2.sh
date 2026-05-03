export OMPSS2_HOME=/scratch/nas/3/erwinm/ompss2-install
export NANOS6_HOME=/scratch/nas/3/erwinm/nanos6-install
export LD_LIBRARY_PATH=$NANOS6_HOME/lib:$LD_LIBRARY_PATH
export PATH=$NANOS6_HOME/bin:$PATH
export PATH=$OMPSS2_HOME/bin:$PATH
export LIBRARY_PATH=$NANOS6_HOME/lib:$LIBRARY_PATH
export LD_LIBRARY_PATH=$OMPSS2_HOME/lib:$LD_LIBRARY_PATH
export C_INCLUDE_PATH=$OMPSS2_HOME/include:$C_INCLUDE_PATH
export CPLUS_INCLUDE_PATH=$OMPSS2_HOME/include:$CPLUS_INCLUDE_PATH
#export NANOS6_CONFIG_OVERRIDE="version.instrument=ovni,version.dependencies=discrete,version.optimized=true"

echo "OmpSs-2 Clang environment loaded."
