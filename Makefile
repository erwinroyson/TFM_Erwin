# -------------------------------------------
# CONFIG
# -------------------------------------------
NTHREADS := $(shell nproc)

# -------------------------------------------
# COMPILERS
# -------------------------------------------
CC_GCC = gcc
CC_ICX = icx   # Intel compiler

# -------------------------------------------
# COMMON FLAGS
# -------------------------------------------
CFLAGS_COMMON = -Wall -Wextra -fstrict-aliasing -funroll-loops -fomit-frame-pointer

# -------------------------------------------
# 1️⃣ SEQUENTIAL BUILD (no OpenMP)
# -------------------------------------------
CFLAGS_SEQ = -Ofast -march=native $(CFLAGS_COMMON)
LIBS_SEQ   = -lm

run_seq:
	$(CC_GCC) runo.c -o run $(CFLAGS_SEQ) $(LIBS_SEQ)

# -------------------------------------------
# 2️⃣ OPENMP BUILD (loops parallelized, no MKL threading)
# -------------------------------------------
CFLAGS_OMP = -Ofast -march=native -fopenmp $(CFLAGS_COMMON)
LIBS_OMP   = -lm

run_omp:
	$(CC_GCC) run.c -o run $(CFLAGS_OMP) $(LIBS_OMP)

# -------------------------------------------
# 3️⃣ MKL + OPENMP BUILD (GCC + mkl_rt)
# -------------------------------------------
run_mkl:
	CFLAGS_MKL="-Ofast -march=native -fopenmp -DMKL_ILP64 $(CFLAGS_COMMON)"; \
	LIBS_MKL="-I$$MKLROOT/include -L$$MKLROOT/lib/intel64 -lmkl_rt -lpthread -lm -ldl"; \
	$(CC_GCC) run.c -o run $$CFLAGS_MKL $$LIBS_MKL

# -------------------------------------------
# 4️⃣ MKL + OpenMP BUILD (ICX + ILP64 + Intel OpenMP)
# -------------------------------------------
run_icx_mkl:
	CFLAGS_ICX="-O3 -ffast-math -fma -qopenmp -DMKL_ILP64 $(CFLAGS_COMMON)"; \
	LIBS_ICX="-I$$MKLROOT/include -L$$MKLROOT/lib/intel64 -Wl,--no-as-needed -lmkl_intel_ilp64 -lmkl_intel_thread -lmkl_core -liomp5 -lpthread -lm -ldl"; \
	$(CC_ICX) run.c -o run $$CFLAGS_ICX $$LIBS_ICX

# -------------------------------------------
# CLEAN
# -------------------------------------------
clean:
	rm -f run 