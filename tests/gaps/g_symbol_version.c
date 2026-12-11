/* The C side of tests/gaps/g_symbol_version.tg: the same posix_spawn on the same file returns ENOEXEC. */
#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <spawn.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/wait.h>
int main(void) {
  int fd = open("/tmp/dmv_gap_noshebang", O_WRONLY | O_CREAT | O_TRUNC, 0755);
  write(fd, "echo hi\n", 8); close(fd);
  pid_t p; char *a[] = {"x", 0};
  int rc = posix_spawn(&p, "/tmp/dmv_gap_noshebang", 0, 0, a, 0);
  printf("posix_spawn returned %d (%s)\n", rc, strerror(rc));
  if (rc == 0) { int st; waitpid(p, &st, 0); }
  return 0;
}