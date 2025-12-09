__attribute__((noinline)) void test_func() {
    for (volatile int i=0;i<1000;i++);
}

int main() {
    test_func();
    return 0;
}

