#include "remote_cursor.h"

namespace {

struct CursorChannel {
  FlView* view;
  FlMethodChannel* channel;
  GHashTable* cursors;
};

FlValue* argument(FlValue* args, const char* key, FlValueType type) {
  FlValue* value = fl_value_lookup_string(args, key);
  return value && fl_value_get_type(value) == type ? value : nullptr;
}

GdkCursor* create_cursor(GdkDisplay* display, FlValue* args) {
  FlValue* buffer = argument(args, "buffer", FL_VALUE_TYPE_UINT8_LIST);
  FlValue* width_value = argument(args, "width", FL_VALUE_TYPE_INT);
  FlValue* height_value = argument(args, "height", FL_VALUE_TYPE_INT);
  FlValue* x_value = argument(args, "hotX", FL_VALUE_TYPE_FLOAT);
  FlValue* y_value = argument(args, "hotY", FL_VALUE_TYPE_FLOAT);
  if (!buffer || !width_value || !height_value || !x_value || !y_value) {
    return nullptr;
  }

  const int64_t width = fl_value_get_int(width_value);
  const int64_t height = fl_value_get_int(height_value);
  const double x = fl_value_get_float(x_value);
  const double y = fl_value_get_float(y_value);
  if (width < 1 || width > 1024 || height < 1 || height > 1024 ||
      fl_value_get_length(buffer) != static_cast<size_t>(width * height * 4) ||
      !(0 <= x && x < width && 0 <= y && y < height)) {
    return nullptr;
  }

  g_autoptr(GBytes) pixels = g_bytes_new(fl_value_get_uint8_list(buffer),
                                        fl_value_get_length(buffer));
  g_autoptr(GdkPixbuf) bitmap = gdk_pixbuf_new_from_bytes(
      pixels, GDK_COLORSPACE_RGB, TRUE, 8, width, height, width * 4);
  return gdk_cursor_new_from_pixbuf(display, bitmap, x, y);
}

void handle_cursor(FlMethodChannel*, FlMethodCall* call, gpointer user_data) {
  auto* state = static_cast<CursorChannel*>(user_data);
  const char* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  FlValue* name_value = args && fl_value_get_type(args) == FL_VALUE_TYPE_MAP
      ? argument(args, "name", FL_VALUE_TYPE_STRING) : nullptr;
  if (!name_value || !*fl_value_get_string(name_value)) {
    fl_method_call_respond_error(call, "invalid_cursor", "Missing cursor name", nullptr, nullptr);
    return;
  }
  const char* name = fl_value_get_string(name_value);

  if (g_str_equal(method, "createCustomCursor")) {
    GdkCursor* cursor = create_cursor(gtk_widget_get_display(GTK_WIDGET(state->view)), args);
    if (!cursor) {
      fl_method_call_respond_error(call, "invalid_cursor", "Invalid cursor bitmap or hotspot", nullptr, nullptr);
      return;
    }
    g_hash_table_replace(state->cursors, g_strdup(name), cursor);
    fl_method_call_respond_success(call, name_value, nullptr);
  } else if (g_str_equal(method, "setCustomCursor")) {
    auto* cursor = static_cast<GdkCursor*>(g_hash_table_lookup(state->cursors, name));
    GtkWidget* toplevel = gtk_widget_get_toplevel(GTK_WIDGET(state->view));
    GdkWindow* window = gtk_widget_get_window(toplevel);
    if (!cursor || !window || gdk_window_is_destroyed(window)) {
      fl_method_call_respond_error(call, "cursor_unavailable", "Cursor or window is unavailable", nullptr, nullptr);
      return;
    }
    gdk_window_set_cursor(window, cursor);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else if (g_str_equal(method, "deleteCustomCursor")) {
    g_hash_table_remove(state->cursors, name);
    fl_method_call_respond_success(call, nullptr, nullptr);
  } else {
    fl_method_call_respond_not_implemented(call, nullptr);
  }
}

void destroy_channel(gpointer data) {
  auto* state = static_cast<CursorChannel*>(data);
  fl_method_channel_set_method_call_handler(state->channel, nullptr, nullptr, nullptr);
  g_object_unref(state->channel);
  g_hash_table_unref(state->cursors);
  delete state;
}

}  // namespace

void register_remote_cursor_channel(FlView* view) {
  constexpr char kStateKey[] = "rustviewer-remote-cursor";
  if (g_object_get_data(G_OBJECT(view), kStateKey)) return;

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  auto* state = new CursorChannel{
      view,
      fl_method_channel_new(fl_engine_get_binary_messenger(fl_view_get_engine(view)),
                            "com.blue.rustviewer/cursor", FL_METHOD_CODEC(codec)),
      g_hash_table_new_full(g_str_hash, g_str_equal, g_free, g_object_unref)};
  fl_method_channel_set_method_call_handler(state->channel, handle_cursor, state, nullptr);
  g_object_set_data_full(G_OBJECT(view), kStateKey, state, destroy_channel);
}
