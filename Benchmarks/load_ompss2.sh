export OMPSS2_HOME=/scratch/nas/3/erwinm/ompss2-install

export PATH=$OMPSS2_HOME/bin:$PATH
export LD_LIBRARY_PATH=$OMPSS2_HOME/lib:$LD_LIBRARY_PATH
export C_INCLUDE_PATH=$OMPSS2_HOME/include:$C_INCLUDE_PATH
export CPLUS_INCLUDE_PATH=$OMPSS2_HOME/include:$CPLUS_INCLUDE_PATH

echo "OmpSs-2 Clang environment loaded."
