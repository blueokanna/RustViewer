#undef fl_dart_project_new
#include <flutter_linux/flutter_linux.h>

extern "C" FlDartProject* rustviewer_new_child_flutter_project() {
  FlDartProject* project = fl_dart_project_new();
  // The GTK Impeller path can leave remote textures without a raster callback.
  fl_dart_project_set_enable_impeller(project, FALSE);
  return project;
}
