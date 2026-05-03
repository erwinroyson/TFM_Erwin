export LLAMA2_PATH=/scratch/nas/3/erwinm/llama2.c
export BENCHMARK_LOG=$LLAMA2_PATH/Benchmarks/logfile
export OUTPUT_PATH=$LLAMA2_PATH/Benchmarks/output
export TRACE_DIR=$LLAMA2_PATH/Benchmarks/traces
mkdir -p $BENCHMARK_LOG
mkdir -p $OUTPUT_PATH
mkdir -p $TRACE_DIR

export LIBOMP_DIR=/scratch/nas/3/erwinm/libomp
export LD_LIBRARY_PATH=$LIBOMP_DIR/lib:$LD_LIBRARY_PATH
export LIBRARY_PATH=$LIBOMP_DIR/lib:$LIBRARY_PATH
export CPATH=$LIBOMP_DIR/include:$CPATH

export PROMPT="One day, Lily met a Shoggoth"
export TOKENS=128
export TEMP=0.8
cd $LLAMA2_PATH
#source /scratch/nas/3/erwinm/extrae/etc/extrae.sh
source /scratch/nas/3/erwinm/llama2.c/Benchmarks/load_ompss2.sh
#source /scratch/nas/3/hcenteno/usr/extrae/etc/extrae.sh

#export NANOS6_CONFIG_OVERRIDE="version.instrument=ovni,version.dependencies=discrete,version.optimized=true"
#export OVNI_PREFIX=/scratch/nas/3/erwinm/ovni-install
#export LD_LIBRARY_PATH=$OVNI_PREFIX/lib:$LD_LIBRARY_PATH
#export PATH=$OVNI_PREFIX/bin:$PATH

#export EXTRAE_CONFIG_FILE="/scratch/nas/3/erwinm/llama2.c/Benchmarks/extrae.xml"
export KMP_TASK_HELPER_MAX=1000000
export OMP_NUM_THREADS=$NUM_CORES
export NANOS6_CPUS=0-$((NUM_CORES-1))
export MKL_NUM_THREADS=$NUM_CORES
export MKL_DEBUG_CPU_TYPE=5
#export OMP_PROC_BIND=true
#export OMP_PLACES=cores
#export EXTRAE_ON=1

#export NANOS6_CONFIG_OVERRIDE="version.instrument=ovni"

export LOGFILE="$BENCHMARK_LOG/benchmark_${MODEL_NAME%.bin}_${NUM_CORES}cores.log"
export OUTFILE="$OUTPUT_PATH/output_${MODEL_NAME%.bin}_${NUM_CORES}cores_run1.txt"
export TRACE_PREFIX="$TRACE_DIR/trace_${MODEL_NAME%.bin}_${NUM_CORES}cores"
