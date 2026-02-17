#!/bin/bash
#SBATCH --job-name=llama2_benchmark
#SBATCH --output=llama2_benchmark_%j.out
#SBATCH --error=llama2_benchmark_%j.err
#SBATCH --nodes=1
#SBATCH --nodelist=sert-2202
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --time=00:30:00 
#SBATCH --mem=64G

#export MODEL_NAME="stories15M.bin"
#export MODEL_NAME="stories42M.bin"
export MODEL_NAME="stories110M.bin"
#export MODEL_NAME="llama2_7b.bin"
export NUM_CORES=$SLURM_CPUS_PER_TASK
echo "Model: $MODEL_NAME"
echo "Cores: $NUM_CORES"

source /scratch/nas/3/erwinm/llama2.c/Benchmarks/configuration.sh

make clean
make runTaskloop


iterations=10

echo "Starting $iterations iterations..."
echo "--------------------------------"

for (( i=1; i<=$iterations; i++ ))
do
    echo "Iteration $i..."
    
    # Run the benchmark
    numactl --cpunodebind=1 --membind=1 ./runTaskloop $MODEL_NAME -t $TEMP -n $TOKENS -i "$PROMPT" > "${OUTFILE}_${i}" 2>&1
    
    # Extract values
    runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "${OUTFILE}_${i}" | awk '{print $2}')
    tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "${OUTFILE}_${i}" | awk '{print $2}' | tail -1)
    
    echo "  Runtime: $runtime_sec s | Tokens/sec: $tps"
    
done
