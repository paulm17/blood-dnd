# blood-dnd

Drag and drop for [Blood](https://github.com/anomalyco/blood) desktop apps, based on Atlassian's
[Pragmatic drag and drop](https://github.com/atlassian/pragmatic-drag-and-drop).

**Early work: the API will change.**

- `pkg/dnd`: the logic, with no UI dependency
- `pkg/dnd_ui` (`dnd.ui`): connects it to Blood's `ui` package

## Develop

```sh
blood check && blood lint && blood test
```

## License

Apache-2.0. See [LICENSE](LICENSE), and [NOTICE](NOTICE) for what comes from Atlassian.
