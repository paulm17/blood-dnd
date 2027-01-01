# What's missing

What Atlassian's [Pragmatic drag and drop](https://github.com/atlassian/pragmatic-drag-and-drop) and
[its examples](https://atlassian.design/components/pragmatic-drag-and-drop/examples) have, and blood-dnd doesn't.

## Missing because Blood's `ui` lacks it

| Missing | What happens instead |
|---|---|
| Grab cursors | The pointer stays an arrow, except on edges that resize something. The example of a delayed grab cursor is left out. |
| Scrolling sideways | Lists only scroll up and down. "Board: long columns" has 3 columns of 30 cards, not 7 of 100. |
| Dragging out of the window | What you drag is drawn inside the window and can't leave it. |
| Tilting | In Grid, the target only grows. |
| Dashed borders, blur and glow | Borders are solid, pictures fade in without a blur, and drawn lines don't glow. |

## Missing from file drops

- They only work on macOS, and in apps with one window.
- Text and links can't be dropped, only files.

## Examples that are left out

| Example | Why |
|---|---|
| Side navigation | Its source isn't in Atlassian's repository. |
| Board in iframes | A desktop window has no pages inside each other. |
| File drop without the library | It shows the browser's own events. |
| Deferred loading | A desktop app is loaded at once. |
| Text selection | It logs what the browser does with selected text. |
| Versions for moving over from `react-beautiful-dnd` | There is nothing to move over from in Blood. |
| Copies of Asana, Linear and Notion | They weren't rebuilt. |
| A prototype of Jira's board | "Board: several cards" covers it. |
| The kinds in List comparison that don't use this library | They show other ways to reorder a list. |

The gallery's tree lists the first five in grey, with the reason.

## Different by choice

- People have initials, and the Grid and the chessboard have symbols or characters, in place of Atlassian's pictures.
- Alt and an arrow key moves the focused item in most examples.
- In action menus, the choices under "Move" take the place of the menu and don't open beside it.
- A menu that waits for the keyboard focus in List comparison waits for the pointer here.
- The ⋯ menus of Backlog move its items.
- The finished chessboard is the last stage of the tutorial.

## Compared with react-dropzone

See [The dropzone and react-dropzone](dropzone.md).
