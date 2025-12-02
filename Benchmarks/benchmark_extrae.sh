#!/bin/bash
#SBATCH --job-name=llama2_benchmark_trace
#SBATCH --output=llama2_benchmark_trace_%j.out
#SBATCH --error=llama2_benchmark_trace_%j.err
#SBATCH --nodes=1
#SBATCH --nodelist=sert-1910
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --time=02:00:00
#SBATCH --mem=64G

ulimit -c 0

# ===============================
# CONFIGURATION
# ===============================
MODELS=("stories110M.bin") # Recommended: Start with a smaller model and 1 run for testing
CORES_LIST=(16 32)
RUNS=1 
LLAMA2_PATH=/scratch/nas/3/erwinm/llama2.c
BENCHMARK_LOG=$LLAMA2_PATH/Benchmarks/logfile
OUTPUT_PATH=$LLAMA2_PATH/Benchmarks/output
TRACE_DIR=$LLAMA2_PATH/Benchmarks/traces # New directory for traces
mkdir -p $BENCHMARK_LOG
mkdir -p $OUTPUT_PATH
mkdir -p $TRACE_DIR
PROMPT="One day, Lily met a Shoggoth"
TOKENS=128
TEMP=0.8

export EXTRAE_HOME="/scratch/nas/3/erwinm/extrae-install"
export OMP_TRACING_LIB="$EXTRAE_HOME/lib/libomptrace.so"
export EXTRAE_CONFIG_FILE="$LLAMA2_PATH/extrae.xml"

if [ ! -f "$EXTRAE_CONFIG_FILE" ]; then
    echo "ERROR: Extrae config file not found at $EXTRAE_CONFIG_FILE"
    exit 1
fi
module load gcc

export OMP_NUM_THREADS=1
cd $LLAMA2_PATH

make clean
make run

#
#numactl -N 0 -m 0

# ===============================
# BENCHMARK LOOP
# ===============================
for model in "${MODELS[@]}"; do
  for cores in "${CORES_LIST[@]}"; do
    LOGFILE="$BENCHMARK_LOG/benchmark_${model%.bin}_${cores}cores.log"
    echo "==============================================" | tee -a $LOGFILE
    echo "Benchmarking model: $model with $cores cores (TRACED)" | tee -a $LOGFILE
    echo "==============================================" | tee -a $LOGFILE
    
    # Define the output trace file name prefix (Extrae will add '.prv', '.pcf', etc.)
    export EXTRAE_FILE="$TRACE_DIR/trace_${model%.bin}_${cores}cores"
    
    # ---------------------------
    # TRACED benchmark run
    # ---------------------------
    echo "Starting traced run. Output trace prefix: $EXTRAE_FILE" | tee -a $LOGFILE

    srun --nodes=1 --ntasks=1 --cpus-per-task=$cores bash -c "
      # Set the OpenMP thread count to match Slurm's allocation
      export OMP_NUM_THREADS=$cores 
      
      start_time=\$(date +%s.%N)
      # LD_PRELOAD injects the OpenMP tracing library 
      # >>> NUMACTL INTEGRATION HERE <<<
      numactl --cpunodebind=0 --membind=0 \\
        LD_PRELOAD=\"$OMP_TRACING_LIB\" ./run $model -t $TEMP -n $TOKENS -i \"$PROMPT\" > /dev/null 2>&1
      end_time=\$(date +%s.%N)
      runtime=\$(echo \"\$end_time - \$start_time\" | bc -l)

      echo \"Runtime: \$runtime s\" | tee -a $LOGFILE
    "
    
    echo "Trace files generated at $TRACE_DIR with prefix $EXTRAE_FILE" | tee -a $LOGFILE
    echo "----------------------------------------------" | tee -a $LOGFILE
  done
done

echo "✅ All traced runs completed. Find the .prv, .pcf, and .row files in $TRACE_DIR."
