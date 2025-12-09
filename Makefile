# -------------------------------------------
# CONFIG
# -------------------------------------------
NTHREADS := $(shell nproc)

# -------------------------------------------
# COMPILERS
# -------------------------------------------
CC_GCC = gcc
CC_ICX = icx   # Intel compiler
CC_CLANG = clang

# -------------------------------------------
# COMMON FLAGS
# -------------------------------------------
CFLAGS_COMMON = -Wall -Wextra -fstrict-aliasing -funroll-loops -fomit-frame-pointer

# -------------------------------------------
# 1️⃣ SEQUENTIAL BUILD (no OpenMP)
# -------------------------------------------
CFLAGS_SEQ = -O3 -ffast-math -march=native $(CFLAGS_COMMON)
LIBS_SEQ   = -lm
run_seq_api:
    $(CC_GCC) run.c -o run_seq $(CFLAGS_SEQ) -I$(EXTRAE_HOME)/include $(LIBS_SEQ) -L$(EXTRAE_HOME)/lib -lseqtrace

run_seq:
	$(CC_GCC) runo.c -o run $(CFLAGS_SEQ) $(LIBS_SEQ)

# -------------------------------------------
# 2️⃣ OPENMP BUILD (loops parallelized, no MKL threading)
# -------------------------------------------
#CFLAGS_OMP = -O3 -ffast-math -march=native -fopenmp -g \
              -finstrument-functions -rdynamic \
              -fno-inline-functions -fno-inline -Wl,--export-dynamic \
               $(CFLAGS_COMMON)
#CFLAGS_OMP = -O0 -g \
             -fno-inline -fno-inline-functions \
             -fno-omit-frame-pointer \
             -finstrument-functions \
             -rdynamic \
             -fopenmp \
			 -Wl,--export-dynamic \
			 -fvisibility=default \
			 -I$(EXTRAE_HOME)/include \
             $(CFLAGS_COMMON)
CFLAGS_OMP = -O0 -g \
             -fno-inline -fno-inline-functions \
             -fno-omit-frame-pointer \
             -fopenmp \
             -I$(EXTRAE_HOME)/include \
             $(CFLAGS_COMMON)
LIBS_OMP   = -L$(EXTRAE_HOME)/lib -lomptrace -lseqtrace -ldl -lpthread -lm

run_omp:
	$(CC_GCC) run.c -o run $(CFLAGS_OMP) $(LIBS_OMP)


# -------------------------------------------
# 3️⃣ MKL + OPENMP BUILD (GCC + mkl_rt)
# -------------------------------------------
run_mkl:
	CFLAGS_MKL="-O3 -ffast-math -march=native -fno-inline -fno-inline-functions \
             -fno-omit-frame-pointer \
             -finstrument-functions \
             -rdynamic \
			 -fopenmp -DMKL_ILP64 $(CFLAGS_COMMON)"; \
	LIBS_MKL="-I$$MKLROOT/include -L$$MKLROOT/lib/intel64 -lmkl_rt -lpthread -lm -ldl"; \
	$(CC_GCC) run.c -o run $$CFLAGS_MKL $$LIBS_MKL

# -------------------------------------------
# 4️⃣ MKL + OpenMP BUILD (ICX + ILP64 + Intel OpenMP)
# -------------------------------------------
run_icx_mkl:
	CFLAGS_ICX="-O3 -ffast-math -fma -fno-inline -fno-inline-functions -fno-omit-frame-pointer -finstrument-functions -qopenmp -rdynamic -Wl,--export-dynamic -fvisibility=default -DMKL_ILP64 $(CFLAGS_COMMON)"; \
	LIBS_ICX="-I$$MKLROOT/include -L$$MKLROOT/lib/intel64 -Wl,--no-as-needed -lmkl_intel_ilp64 -lmkl_intel_thread -lmkl_core -liomp5 -lpthread -lm -ldl"; \
	$(CC_ICX) run.c -o run $$CFLAGS_ICX $$LIBS_ICX

# -------------------------------------------
# CLEAN
# -------------------------------------------
clean:
	rm -f run 