/* main.m: the app's beginning, the one file Xcode compiles; the rest is libsnowboardkids.a
 * (link.sh, HOST=ios; host_ios.m) */
int host_ios_main(int argc, char **argv);

int main(int argc, char **argv) { return host_ios_main(argc, argv); }
