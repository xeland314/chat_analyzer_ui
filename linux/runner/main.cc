#include "my_application.h"

#include <glib/gstdio.h>

// The application ID used to be "com.xeland314.chat_analyzer_ui", and the saved
// settings live in a directory named after it. Move them to the current ID.
static void migrate_legacy_data_dir() {
  g_autofree gchar* old_dir = g_build_filename(
      g_get_user_data_dir(), "com.xeland314.chat_analyzer_ui", nullptr);
  g_autofree gchar* new_dir =
      g_build_filename(g_get_user_data_dir(), APPLICATION_ID, nullptr);
  if (g_file_test(old_dir, G_FILE_TEST_IS_DIR) &&
      !g_file_test(new_dir, G_FILE_TEST_EXISTS) &&
      g_rename(old_dir, new_dir) != 0) {
    g_warning("Could not move settings from %s to %s", old_dir, new_dir);
  }
}

int main(int argc, char** argv) {
  migrate_legacy_data_dir();
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
