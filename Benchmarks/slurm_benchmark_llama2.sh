#!/bin/bash
#SBATCH --job-name=llama2_benchmark
#SBATCH --output=llama2_benchmark_%j.out
#SBATCH --error=llama2_benchmark_%j.err
#SBATCH --nodes=1
#SBATCH --nodelist=sert-2203
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=00:30:00
#SBATCH --mem=16G

MODELS=("stories15M.bin")
CORES_LIST=(16)

source /scratch/nas/3/erwinm/llama2.c/Benchmarks/configuration.sh

#source /scratch/nas/3/erwinm/intel/oneapi/setvars.sh

source /scratch/nas/3/erwinm/extrae-install/etc/extrae.sh
export EXTRAE_CONFIG_FILE="$EXTRAE_HOME/share/example/OMP/extrae.xml"

cd $LLAMA2_PATH

make clean
#make run_seq
make run_omp
#make run_mkl
#make run_icx_mkl

# ===============================
# BENCHMARK LOOP
# ===============================
for model in "${MODELS[@]}"; do
  for cores in "${CORES_LIST[@]}"; do
    LOGFILE="$BENCHMARK_LOG/benchmark_${model%.bin}_${cores}cores.log"
    echo "==============================================" | tee -a $LOGFILE
    echo "Benchmarking model: $model with $cores cores" | tee -a $LOGFILE
    echo "==============================================" | tee -a $LOGFILE

    # ---------------------------
    # Warm-up run (loads model into memory)
    # ---------------------------
    echo "Warm-up run to load model into RAM..." | tee -a $LOGFILE
    numactl --cpunodebind=1 --membind=1 ./run $model -t $TEMP -n 1 -i "Warm-up" > /dev/null 2>&1

    # ---------------------------
    # Actual benchmark runs
    # ---------------------------

    
    echo "Starting traced run. Output trace prefix: $TRACE_PREFIX" | tee -a $LOGFILE
    OUTFILE="$OUTPUT_PATH/output_${model%.bin}_${cores}cores_run1.txt"
    TRACE_PREFIX="$TRACE_DIR/trace_${model%.bin}_${cores}cores"
    echo "Benchmarking actual run..." | tee -a $LOGFILE

    srun --nodes=1 --ntasks=1 --cpus-per-task=$cores bash -c "
      export OMP_NUM_THREADS=$cores
      export MKL_NUM_THREADS=$cores
      export MKL_DEBUG_CPU_TYPE=5
      #export MKL_DYNAMIC=1
      
      export EXTRAE_ON=1
      ###export EXTRAE_LOG=0
      export LD_PRELOAD=\"$EXTRAE_HOME/lib/libomptrace.so\"

      #Change when using more threads
      numactl --cpunodebind=1 --membind=1 ./run $model -t $TEMP -n $TOKENS -i \"$PROMPT\" > $OUTFILE 2>&1
      
      unset LD_PRELOAD
    "

    echo "Converting trace file..." | tee -a $LOGFILE
    $EXTRAE_HOME/bin/mpi2prv -f TRACE.mpits -o "$TRACE_PREFIX.prv" -e ./run -paraver
    rm -rf TRACE.mpits set-0 > /dev/null 2>&1
    mv TRACE* "$TRACE_PREFIX"/ 2>/dev/null || true
    mv set-0 "$TRACE_PREFIX"/ 2>/dev/null || true

    tps=$(grep -oE '([0-9]+\.[0-9]+) tokens/s' "$OUTFILE" | awk '{print $1}' | tail -1)
    if [[ -z "$tps" ]]; then
      runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}')
      tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}' | tail -1)
    fi

    echo "Runtime: $runtime_sec s, Tokens/s: $tps" | tee -a $LOGFILE

    echo "Trace files generated at $TRACE_DIR with prefix $TRACE_PREFIX" | tee -a $LOGFILE
    echo "----------------------------------------------" | tee -a $LOGFILE
  done
done

echo "✅ All benchmarks completed."
