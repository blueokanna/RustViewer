# Pasting files on macOS

RustViewer writes a temporary file named `/tmp/.rustviewer_<uuid>` and puts its file URL on the pasteboard. When Finder pastes it, a filesystem event identifies the destination for the transfer. The clipboard reader also recognizes placeholder URLs from earlier versions.

## Files

### `pasteboard_context.rs`

The context manager of the paste operations.

### `item_data_provider.rs`

Creates the placeholder and supplies its file URL to the pasteboard item.

### `paste_observer.rs`

Observes filesystem events for the placeholder being pasted.

### `paste_task.rs`

Perform the paste.
