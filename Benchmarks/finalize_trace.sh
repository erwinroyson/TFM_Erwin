#!/bin/bash


$EXTRAE_HOME/bin/mpi2prv -f TRACE.mpits -o "$TRACE_PREFIX.prv" -e ./run -paraver

rm -rf TRACE.mpits set-0 > /dev/null 2>&1
#mv TRACE* "$TRACE_PREFIX"/ 2>/dev/null || true
#mv set-0 "$TRACE_PREFIX"/ 2>/dev/null || true
mv TRACE.prv "$TRACE_PREFIX"/ 2>/dev/null || true
mv TRACE.pcf "$TRACE_PREFIX"/ 2>/dev/null || true
mv TRACE.row "$TRACE_PREFIX"/ 2>/dev/null || true

# Parse runtime and throughput
runtime_sec=$(grep -oE 'Runtime: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}')
tps=$(grep -oE 'tok/s: [0-9]+\.[0-9]+' "$OUTFILE" | awk '{print $2}' | tail -1)

echo "Runtime: $runtime_sec s, Tokens/s: $tps" | tee -a "$LOGFILE"
echo "✅ Benchmark completed."