#!/bin/bash
#SBATCH --job-name=llama2_benchmark
#SBATCH --output=llama2_benchmark_%j.out
#SBATCH --error=llama2_benchmark_%j.err
#SBATCH --nodes=1
#SBATCH --nodelist=sert-2503
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --time=02:00:00 
#SBATCH --mem=64G
#SBATCH --exclusive
#SBATCH --partition=memory


export MODEL_NAME="stories15M.bin"
#export MODEL_NAME="stories110M.bin"
#export MODEL_NAME="llama2_7b.bin"
echo "Model: $MODEL_NAME"
echo "Cores: $NUM_CORES"

source /scratch/nas/3/erwinm/llama2.c/Benchmarks/configuration.sh

# Configuration
thread_counts=(1 2 4 8 16 32)
iterations=11
versions=("runo" "runfj" "runTaskloop" "runTaskloop2")
labels=("Original" "Fork Join" "Taskloop" "Taskloop NumThreads")

# Build and Run
make clean
make runo
make runfj
make runTaskloop
make runTaskloop2

echo "Starting Benchmark: $MODEL_NAME"
echo "------------------------------------------------"

for threads in "${thread_counts[@]}"
do
    export NUM_CORES=$threads
    export OMP_NUM_THREADS=$threads

    # Determine NUMA binding based on thread count
    if [ "$threads" -eq 32 ]; then
        BIND_OPTS="--cpunodebind=0,1 --membind=0,1"
    else
        BIND_OPTS="--cpunodebind=1 --membind=1"
    fi

    echo "==== Testing with $threads Threads ===="
    
    for i in $(seq 1 $iterations)
    do
        for idx in "${!versions[@]}"
        do
            version=${versions[$idx]}
            label=${labels[$idx]}
            
            # Use unique filenames to prevent data loss: results_threads_version_iter
            current_outfile="${OUTFILE}_T${threads}_${version}_${i}"
            
            echo "Iteration $i... for $label ($threads threads)"
            
            # Execute with numactl
            numactl $BIND_OPTS ./$version $MODEL_NAME \
                -t $TEMP -n $TOKENS -i "$PROMPT" > "$current_outfile" 2>&1
            
            # Extract values
            runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "$current_outfile" | awk '{print $2}')
            tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "$current_outfile" | awk '{print $2}' | tail -1)
            
            echo "$label | Threads: $threads | Runtime: $runtime_sec s | Tokens/sec: $tps"
        done
    done
    echo "------------------------------------------------"
done
