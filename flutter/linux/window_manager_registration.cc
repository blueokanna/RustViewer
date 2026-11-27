#undef g_signal_add_emission_hook
#include <gtk/gtk.h>
#include <window_manager/window_manager_plugin.h>

namespace {
thread_local GtkWidget* registering_window = nullptr;

struct WindowEmissionHook {
  GtkWidget* window;
  GSignalEmissionHook callback;
  gpointer data;
  GDestroyNotify destroy_data;
  guint signal_id;
  gulong hook_id;
  gulong destroy_handler_id;
};

gboolean ForwardWindowEmission(GSignalInvocationHint* hint, guint count,
                               const GValue* values, gpointer data) {
  auto* hook = static_cast<WindowEmissionHook*>(data);
  auto* widget = GTK_WIDGET(g_value_get_object(values));
  if (gtk_widget_get_toplevel(widget) == hook->window) {
    return hook->callback(hint, count, values, hook->data);
  }
  return TRUE;
}

void RemoveWindowHook(GtkWidget*, gpointer data) {
  auto* hook = static_cast<WindowEmissionHook*>(data);
  g_signal_remove_emission_hook(hook->signal_id, hook->hook_id);
}

void FreeWindowHook(gpointer data) {
  auto* hook = static_cast<WindowEmissionHook*>(data);
  if (hook->destroy_handler_id) {
    g_signal_handler_disconnect(hook->window, hook->destroy_handler_id);
  }
  if (hook->destroy_data) hook->destroy_data(hook->data);
  delete hook;
}
}  // namespace

extern "C" gulong rustviewer_add_window_emission_hook(
    guint signal_id, GQuark detail, GSignalEmissionHook callback,
    gpointer data, GDestroyNotify destroy_data) {
  if (!registering_window) {
    return g_signal_add_emission_hook(signal_id, detail, callback, data,
                                      destroy_data);
  }
  auto* hook = new WindowEmissionHook{registering_window, callback, data,
                                      destroy_data, signal_id, 0, 0};
  const gulong id = g_signal_add_emission_hook(
      signal_id, detail, ForwardWindowEmission, hook, FreeWindowHook);
  if (id) {
    hook->hook_id = id;
    hook->destroy_handler_id = g_signal_connect(
        registering_window, "destroy", G_CALLBACK(RemoveWindowHook), hook);
  } else {
    FreeWindowHook(hook);
  }
  return id;
}

extern "C" __attribute__((visibility("default"))) void
rustviewer_register_window_manager(FlPluginRegistrar* registrar) {
  FlView* view = fl_plugin_registrar_get_view(registrar);
  if (!view) return;
  GtkWidget* window = gtk_widget_get_toplevel(GTK_WIDGET(view));
  if (!GTK_IS_APPLICATION_WINDOW(window)) return;

  registering_window = window;
  window_manager_plugin_register_with_registrar(registrar);
  registering_window = nullptr;
}
