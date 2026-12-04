![fish-autovenv logo](./assets/logo.png)

# fish-autovenv

## Installation

Install with [fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install givensuman/fish-autovenv
```

## Usage

In interactive shells, the plugin activates the nearest `.venv` in the current directory or its parents, including when the shell starts there. It deactivates that environment when you leave the project. Environments that you activate yourself are not deactivated.

## Configuration

| Variable | Description | Default |
| --- | --- | --- |
| `autovenv_disable` | Turns the plugin off when set to any value | unset |

## License

[MIT](./LICENSE)
