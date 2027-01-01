# Gallery

[Atlassian's examples](https://atlassian.design/components/pragmatic-drag-and-drop/examples) for Pragmatic drag and
drop, rebuilt in Blood. Pick one from the tree on the left, with the mouse or the arrow keys.

```sh
blood run gallery.main
```

Each example is a file here with its tests beside it, and names the files it comes from at its top. Some files serve
several entries: `board`, `list`, `tree`, `guidelines` and `rows`.

## What differs from Atlassian's

Because `ui` lacks it:

- The pointer never becomes a hand or a resize arrow, so the example of a delayed grab cursor is left out.
- Nothing tilts. In Grid, the target only grows.
- Lists only scroll up and down. Long columns has 3 columns of 30 cards, not 7 of 100.
- What you drag is drawn inside the window and can't leave it.
- Borders aren't dashed, pictures fade in without a blur, and drawn lines don't glow.

By choice:

- People have initials, and fruit and chess pieces are symbols or characters, in place of Atlassian's pictures.
- Alt and an arrow key moves the focused item in most examples.
- In action menus, the choices under "Move" take the place of the menu and don't open beside it.
- A menu that waits for the keyboard focus in List comparison waits for the pointer here.
- The ⋯ menus of Backlog move its items.
- The finished chessboard is the last stage of the tutorial.

## What is left out

- Side navigation: its source isn't in Atlassian's repository.
- Examples of things only a browser has. The tree lists them in grey, with the reason.
- The versions for moving over from `react-beautiful-dnd`, and the copies of Asana, Linear and Notion.
- A prototype of Jira's board, which adds nothing to "Board: several cards".
- The kinds in List comparison that don't use this library.
