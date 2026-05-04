# CONFIG & COMPILERS
# -------------------------------------------
NTHREADS  := $(shell nproc)
CC_GCC    := gcc
CC_ICX    := icx
CC_CLANG  := clang

# -------------------------------------------
# COMMON FLAGS
# -------------------------------------------
CFLAGS_COMMON = -Wall -Wextra -fstrict-aliasing -funroll-loops -fomit-frame-pointer
LIBS_COMMON   = -lm

# Sequential
CFLAGS_SEQ = -O3 -ffast-math -march=native $(CFLAGS_COMMON)

# OpenMP
CFLAGS_OMP = -O3 -ffast-math -march=native -fopenmp -g \
             -finstrument-functions -rdynamic \
             -Wl,--export-dynamic \
             $(CFLAGS_COMMON)

CFLAGS_CLANG = -O3 -ffast-math -march=native -fopenmp=libomp \
			   -fno-omit-frame-pointer -finstrument-functions \
			   -rdynamic -Wl,--export-dynamic \
			   $(CFLAGS_COMMON)

CFLAGS_OSS = -O3 -ffast-math -march=native -fompss-2 \
             -fno-omit-frame-pointer $(CFLAGS_COMMON)
LIBS_OSS   = -lnanos6 $(LIBS_COMMON)

# MKL (Moved outside the recipe so it's readable and functional)
MKL_CFLAGS = -O3 -ffast-math -march=native -fno-inline -fno-inline-functions \
             -fno-omit-frame-pointer -finstrument-functions -rdynamic \
             -fopenmp -DMKL_ILP64 $(CFLAGS_COMMON)
MKL_LIBS   = -I$(MKLROOT)/include -L$(MKLROOT)/lib/intel64 -lmkl_rt -lpthread -lm -ldl

# -------------------------------------------
# 4️⃣ MKL + OpenMP BUILD (ICX + ILP64 + Intel OpenMP)
# -------------------------------------------
run_icx_mkl:
	CFLAGS_ICX="-O3 -ffast-math -fma -fno-inline -fno-inline-functions -fno-omit-frame-pointer -finstrument-functions -qopenmp -rdynamic -Wl,--export-dynamic -fvisibility=default -DMKL_ILP64 $(CFLAGS_COMMON)"; \
	LIBS_ICX="-I$$MKLROOT/include -L$$MKLROOT/lib/intel64 -Wl,--no-as-needed -lmkl_intel_ilp64 -lmkl_intel_thread -lmkl_core -liomp5 -lpthread -lm -ldl"; \
	$(CC_ICX) run.c -o run $$CFLAGS_ICX $$LIBS_ICX

# -------------------------------------------
# TARGETS
# -------------------------------------------
.PHONY: all clean

all: runseq runo runfj runTask runmkl runTaskloop runTaskloop2 run_oss

# Standard Compilation Rule
runseq: run.c
	$(CC_GCC) run.c -o runseq $(CFLAGS_SEQ) $(LIBS_COMMON)

runo: runo.c
	$(CC_GCC) runo.c -o runo $(CFLAGS_OMP) $(LIBS_COMMON)

runoclang: runo.c
	$(CC_CLANG) runo.c -o runo $(CFLAGS_CLANG) $(LIBS_COMMON)

runfj: runfj.c
	$(CC_GCC) runfj.c -o runfj $(CFLAGS_OMP) $(LIBS_COMMON)

runfjclang: runfj.c
	$(CC_CLANG) runfj.c -o runfj $(CFLAGS_CLANG) $(LIBS_COMMON)

runTask: runTask.c
	$(CC_CLANG) runTask.c -o runTask $(CFLAGS_CLANG) $(LIBS_COMMON)

run_oss: runompss2.c
	$(CC_CLANG) runompss2.c -o run_oss $(CFLAGS_OSS) $(LIBS_OSS)

runTaskloop: runTaskloop.c
	$(CC_GCC) runTaskloop.c -o runTaskloop $(CFLAGS_OMP) $(LIBS_COMMON)

runTaskloop2: runTaskloop2.c
	$(CC_GCC) runTaskloop2.c -o runTaskloop2 $(CFLAGS_OMP) $(LIBS_COMMON)

runTaskloopclang: runTaskloop.c
	$(CC_CLANG) runTaskloop.c -o runTaskloop $(CFLAGS_CLANG) $(LIBS_COMMON)

runTaskloop2clang: runTaskloop2.c
	$(CC_CLANG) runTaskloop2.c -o runTaskloop2 $(CFLAGS_CLANG) $(LIBS_COMMON)

runmkl: run.c
	$(CC_GCC) run.c -o runmkl $(MKL_CFLAGS) $(MKL_LIBS)

clean:
	rm -f runseq runo runfj runTask runmkl runTaskloop runTaskloop2 run_oss

