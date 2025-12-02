#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <sys/time.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if(argc < 2) {
        fprintf(stderr, "Usage: %s command [args...]\n", argv[0]);
        return 1;
    }

    struct timeval start, end;
    gettimeofday(&start, NULL);

    // Build the command string
    char cmd[4096] = "";
    for(int i=1; i<argc; i++) {
        strcat(cmd, argv[i]);
        strcat(cmd, " ");
    }

    int ret = system(cmd); // run the command

    gettimeofday(&end, NULL);
    double runtime = (end.tv_sec - start.tv_sec) + (end.tv_usec - start.tv_usec)/1e6;

    printf("Runtime: %.6f s\n", runtime);

    return ret;
}
