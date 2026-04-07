#!/bin/bash


#$EXTRAE_HOME/bin/mpi2prv -f TRACE.mpits -o "$TRACE_PREFIX.prv" -e ./run -paraver

#rm -rf TRACE.mpits set-0 > /dev/null 2>&1
#mv TRACE* "$TRACE_PREFIX"/ 2>/dev/null || true
#mv set-0 "$TRACE_PREFIX"/ 2>/dev/null || true
#mv run.prv "$TRACE_PREFIX"/ 2>/dev/null || true
#mv run.pcf "$TRACE_PREFIX"/ 2>/dev/null || true
#mv run.row "$TRACE_PREFIX"/ 2>/dev/null || true

mv runTask.prv Benchmarks/traces/runomp_${MODEL_NAME}.prv
mv runTask.pcf Benchmarks/traces/runomp_${MODEL_NAME}.pcf
mv runTask.row Benchmarks/traces/runomp_${MODEL_NAME}.row

rm -rf TRACE.mpits set-0 > /dev/null 2>&1
rm -rf Benchmarks/traces/set-0

# Parse runtime and throughput
runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}')
tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}' | tail -1)

echo "Runtime: $runtime_sec s, Tokens/s: $tps" | tee -a "$LOGFILE"
echo "✅ Benchmark completed."
