#!/bin/bash
#SBATCH --job-name=llama2_benchmark
#SBATCH --output=llama2_benchmark_%j.out
#SBATCH --error=llama2_benchmark_%j.err
#SBATCH --nodes=1
#SBATCH --nodelist=sert-2504
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --time=00:10:00
#SBATCH --mem=64G
#SBATCH --exclusive
#SBATCH --partition=memory

#export MODEL_NAME="stories15M.bin"
#export MODEL_NAME="stories110M.bin"
export MODEL_NAME="llama2_7b.bin"
export NUM_CORES=$SLURM_CPUS_PER_TASK
echo $MODEL_NAME
echo $NUM_CORES

source /scratch/nas/3/erwinm/llama2.c/Benchmarks/configuration.sh


make clean
make runTask
export NANOS6_CONFIG_OVERRIDE="version.instrument=none"
numactl --cpunodebind=1 --membind=1 ./runTask $MODEL_NAME -t $TEMP -n 1 -i "Warm-up" > /dev/null 2>&1

#export LD_PRELOAD="$EXTRAE_HOME/lib/libomptrace.so"
#export EXTRAE_ON=1

#for i in $(seq 1 $iterations)
#    do
export NANOS6_CONFIG_OVERRIDE="version.instrument=ovni"
export OVNI_TMPDIR=/tmp/ovni_$$ 
numactl --cpunodebind=1 --membind=1 ./runTask $MODEL_NAME -t $TEMP -n $TOKENS -i "$PROMPT" > $OUTFILE 2>&1
        #numactl --cpunodebind=1 --membind=1 ./testpr > $OUTFILE 2>&1
        #echo "Runtime: $runtime_sec s, Tokens/s: $tps" | tee -a "$LOGFILE"
#export LD_PRELOAD=
#export EXTRAE_ON=0
runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}')
tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}' | tail -1)

ovniemu ovni
mv ovni $TRACE_PREFIX

echo "Trace saved to: $TRACE_PREFIX"
echo "Runtime: $runtime_sec s, Tokens/s: $tps"
#source /scratch/nas/3/erwinm/llama2.c/Benchmarks/finalize_trace.sh

echo "✅ Benchmark completed."