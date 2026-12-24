// Runs thermal_print_gui.py inside this process, so macOS shows the app's own
// name and icon instead of Python's. build_app.sh defines REPO_DIR.
#include <CoreFoundation/CoreFoundation.h>
#include <Python.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

#define SCRIPT REPO_DIR "/thermal_print_gui.py"
#define VENV_PYTHON REPO_DIR "/venv/bin/python3"

static int fail(const char *message) {
  CFStringRef text = CFStringCreateWithCString(NULL, message, kCFStringEncodingUTF8);
  CFOptionFlags response;
  CFUserNotificationDisplayAlert(0, kCFUserNotificationStopAlertLevel, NULL, NULL, NULL,
                                 CFSTR("Thermal Picture Print couldn't run"), text,
                                 NULL, NULL, NULL, &response);
  return 1;
}

int main(void) {
  if (access(SCRIPT, R_OK) != 0)
    return fail("Can't find " SCRIPT ". If the folder moved, run macos/build_app.sh again.");
  if (access(VENV_PYTHON, X_OK) != 0)
    return fail("Can't find " VENV_PYTHON ". Recreate the venv, then run macos/build_app.sh again.");

  const char *home = getenv("HOME");
  if (!home) return fail("HOME is not set.");
  char work[1024], log[1024], message[1200];

  // Printing writes a temporary PNG to the current folder, which is / for apps.
  snprintf(work, sizeof work, "%s/Library/Caches/Thermal Picture Print", home);
  mkdir(work, 0755);
  if (chdir(work) != 0) return fail("Can't open the app's cache folder.");

  snprintf(log, sizeof log, "%s/Library/Logs/Thermal Picture Print.log", home);
  if (freopen(log, "w", stdout)) dup2(fileno(stdout), STDERR_FILENO);

  // Makes Python use the venv's packages.
  setenv("__PYVENV_LAUNCHER__", VENV_PYTHON, 1);
  char *argv[] = {VENV_PYTHON, "-u", SCRIPT, NULL};
  int status = Py_BytesMain(3, argv);
  if (status != 0) {
    snprintf(message, sizeof message, "Python stopped with an error. Details are in %s", log);
    fail(message);
  }
  return status;
}
