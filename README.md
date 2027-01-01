# blood-dnd

Drag and drop for [Blood](https://github.com/anomalyco/blood) desktop apps, based on Atlassian's
[Pragmatic drag and drop](https://github.com/atlassian/pragmatic-drag-and-drop).

**Early work: the API will change.**

- `pkg/dnd`: the logic, with no UI dependency
- `pkg/dnd_ui` (`dnd.ui`): connects it to Blood's `ui` package
- `pkg/dnd_dropzone` (`dnd.dropzone`): which files a zone takes and what happens in it, based on
  [react-dropzone](https://github.com/react-dropzone/react-dropzone), with no UI dependency
- `pkg/dnd_files` (`dnd.files`): drops files from Finder, asks for files, and pastes them (macOS only)
- `examples/dropzone`: [react-dropzone's examples](examples/dropzone/README.md), from simple to complex
- `examples/files`: two places to drop files
- `examples/board`: cards that are dragged between two columns, which scroll
- `examples/gallery`: [Atlassian's own examples](examples/gallery/README.md), in one window with a tree to pick from
- `examples/gallery_app`: the window of the gallery
- `examples/shots`: saves pictures of the gallery
- `examples/sortable`: a list whose rows are dragged into order
- `examples/tree`: a tree whose items are dragged into each other

[What's missing](docs/whats-missing.md) lists what Atlassian's library and examples have and this doesn't.
[The dropzone and react-dropzone](docs/dropzone.md) lists differences from react-dropzone and known limits.

## Try it

```sh
blood run gallery_app.main
blood run dropzone.main
blood run board.main
blood run sortable.main
blood run tree.main
blood run files.main
```

## Use it

1. Keep a `dnd.ui.Controller<S, T>` in the app's state. `S` is your data about what is dragged, and `T` your data
   about a place to drop it.
2. Call `dnd.ui.draggable` right after closing a node, and wrap the signals it sends in your message.
3. Pass each signal to `Controller.handle` and act on the events it returns. Its callback says whether a zone accepts.
4. Run your own window loop, and call `Controller.sync_window` after each `Runner.next`. If it returns a signal, send
   it to the app like any other. `ui.app.run` can't be used, as it gives no chance to measure the zones.

`examples/board` shows all four. Things to know:

- A zone comes after the one it is inside in the list of zones.
- A dragged node has to stay in the view. If it goes away, the drag is cancelled.
- A zone with `clips` is a `scroll` node, and scrolls by itself when something is dragged near its top or bottom. With
  `reach`, it also does so while the pointer is above or below it.
- To drag something by a part of it, call `dnd.ui.drag_handle` on that part. `Controller.is_click` tells a click on it
  from a drag, for a button that is also a handle.
- Alt and an arrow key on a focused draggable sends a signal whose `step()` is a direction. What it moves is up to you.
- `Controller.announce` has the screen reader say something, such as where an item went.
- `dnd.closest_edge`, `dnd.landing_index` and `dnd.reorder` are for lists, and `dnd.tree_move` for trees.
- To show the drag, call `dnd.ui.layer` last in a `stack` that fills the window.
- `sync_window` uses `Runner.take_slot`, which Blood calls internal, and `Scene.eph`, which it doesn't document. A
  Blood update could break either.
- Call `Controller.handle` from a plain function. Blood 0.0.25 refuses its callback inside an `impl ui.App`.

## Drop files from Finder

Provide `dnd.files.Drops` in `main`, and send on what `dnd.files.next` returns after each `sync_window`, as
`examples/files` does. Files then go through the same zones and events as anything else. It relies on private parts of
Blood, so try a real drop after each Blood update. It works for apps with one window, and not for text or links.

## Make a dropzone

`dnd.dropzone.Dropzone` keeps the state of one zone: whether files over it would be taken, which files it has, and why
others were rejected. `examples/dropzone/dropzone.blood` shows all of this:

1. Make one with `Dropzone.new(Options { .. })`, and give it a `dnd.ui.Zone` too. Offer a drop if `takes_drops` says so.
2. Call `drag_over` with `dnd.files.look(paths)` when files come over it, and `drag_leave` when they go.
3. When files come, call `begin`. Read the paths with `dnd.files.Reader`, and pass the files and what your own checks found
   to `finish`. This can take as many turns as it needs.
4. To ask for files, call `open_dialog`, then `dnd.files.choose`, and then `begin` or `cancel_dialog`. For Command and V,
   call `dnd.files.paste`.

`dnd.files.choose` holds up the app until the person has chosen.

## Develop

```sh
blood check && blood lint && blood test
```

## License

Apache-2.0. See [LICENSE](LICENSE), and [NOTICE](NOTICE) for what comes from Atlassian, react-dropzone and others.
