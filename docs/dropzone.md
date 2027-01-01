# The dropzone and react-dropzone

`dnd.dropzone`, `dnd.files` and `examples/dropzone` are based on
[react-dropzone](https://github.com/react-dropzone/react-dropzone). This page lists how they differ from it, what was left
out, and what doesn't work yet.

## Differences

| | react-dropzone | Here |
|---|---|---|
| Checks during a drag | Only the type, as browsers give no more | Also names and sizes |
| A folder held over a zone | Judged like a file | "Unknown" until it is dropped, as it isn't opened before that |
| Callbacks, such as `onDrop` | Functions in the options | Events that `Dropzone` returns |
| Your own checks | `validator` in the options | Set `own_checks`, and pass what you find to `finish` |
| Other messages | A function in the options | Call `reword` after `finish` and `drag_over` |
| Opening the window for choosing files | Clears the files that were there | Keeps them, also if you cancel |
| `no_keyboard` | Tab skips the zone | Tab still stops at a zone that can be clicked |
| A pasted screenshot | A file in memory | Saved as `image.png` in a folder for temporary files |
| Types that aren't valid | A warning | Ignored without a warning |

Checks and messages aren't in the options because Blood can't keep functions in an app's state.

## Left out

| What | Why |
|---|---|
| Class component, no JSX, styled-components, refs, prop getters | They are ways to use React. |
| `useFsAccessApi`, `preventDropOnDocument`, the camera on Android | They deal with browsers. |
| Pintura | It is a paid image editor for web pages. |

## Known limits

In the packages:

- Dropping, choosing and pasting files only work on macOS. On other systems the code builds, but no files come in.
- `dnd.files.choose` holds up the whole app until the person has chosen or cancelled.
- A file's type comes from the ending of its name, not from what is in it. A file without an ending has no type.
- If one file or folder can't be read, `Reader.step` fails. The example then takes none of the files that came with it.
- Links to folders inside a dropped folder aren't followed.
- `.DS_Store` and `Thumbs.db` are left out. Other hidden files are not.
- Pasted pictures aren't deleted by the package. macOS clears its temporary files in time.

In the example app:

- If the window is too short for the whole list, the arrow keys stop at the last example in sight. Scroll with the mouse
  to get to the rest. Blood's UI can't move the focus to a row that is out of sight.

## Not tested yet

The tests and pictures use simulated drags, and the code for pasting and for filtering types was tried on its own. These
still have to be tried by hand in the running app:

- Dragging files and folders from Finder
- The window for choosing files, with folders and with the menu for groups of types
- Pasting with Command and V, both files from Finder and a screenshot
