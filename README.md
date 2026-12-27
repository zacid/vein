# Vein

A small, open source desktop REST client, written in [Blood](https://blood-lang.org/). No account, no cloud: each request is a plain JSON file on your computer.

![Vein](docs/vein.png)

![A run of a collection](docs/run.png)

## What it does

- Collections with folders in folders. Move, reorder and search requests.
- Params, headers, and JSON, text or form bodies
- Bearer, basic and API key auth. Set it on a folder, and the requests in it use it.
- Environments and folder variables: write `{{name}}` in a URL, header or body
- Values that change each time: `{{$guid}}`, `{{$timestamp}}`, `{{$isoTimestamp}}`, `{{$randomInt}}`
- Extract: save a value from one response and use it in the next request
- Tests: check the status, time, headers and body of each response, without scripts
- Run a folder or collection: Vein sends its requests in order, and tells you which ones fail and why
- Cookies: kept for each site, and sent back to it
- Responses with coloured JSON, text search, and filters such as `$.items[?(@.price<10)].name`
- History: the last 20 responses of each request. The last one comes back after a restart
- A line under the panes shows the real address before you send, or the name of a missing variable
- Secret values show as dots until you ask for them
- Import from Postman (v2.0 and v2.1), Insomnia (v4 and v5), OpenAPI 3, Swagger 2 and `curl`. Copy a request as `curl`.
- Dark and light themes, and automatic saving

| Shortcut | Action |
|---|---|
| Ctrl+Enter, or Enter in the URL field | Send |
| Ctrl+N | New request |
| Ctrl+D | Duplicate |
| Ctrl+L | Go to the URL field |
| Ctrl+F | Search the response. Enter and Shift+Enter go to the next and previous match. |
| Ctrl+I | Import |
| Ctrl+R | Run the collection of the open request |
| Alt+Up, Alt+Down | Move the open request in its folder |

On macOS, use Cmd in place of Ctrl.

## Install

| System | File | Then |
|---|---|---|
| Windows 10/11 | `vein-windows-x86_64.zip` | Start `vein.exe`. |
| macOS 15+ (Apple silicon) | `vein-macos-arm64.zip` | Move `Vein.app` to Applications. Apple has not checked it, so macOS stops the first start: allow it in System Settings, Privacy & Security. |
| Linux (x86-64, Ubuntu 24.04 or newer) | `vein-linux-x86_64.tar.gz` | Start `./vein`, or run `./install-linux.sh` to add it to your app menu. You need a Vulkan driver. |

The files are on the Releases page. Each run of the `build` workflow also makes them. A tag such as `v0.3.0` makes a draft release.

## Build

You need Blood 0.0.24 and Clang.

```sh
blood pkg fetch
blood test
blood build -o vein        # on Windows: blood build -o vein.exe
```

| System | Also needed | State |
|---|---|---|
| Windows 10/11 | MSVC C++ Build Tools and a Windows SDK | Used daily on Windows 11 |
| macOS 15+ (Apple silicon) | Xcode command line tools. `tools/package-mac.sh` makes `Vein.app`. | GitHub builds it, starts it and sends a request |
| Linux (x86-64) | Clang 19 or newer, the packages in [build.yml](.github/workflows/build.yml), and `sudo sh tools/get-wgpu.sh` | GitHub builds it, starts it and sends a request |

## Your data

| System | Folder |
|---|---|
| Windows | `%APPDATA%\Vein` |
| macOS | `~/Library/Application Support/Vein` |
| Linux | `$XDG_CONFIG_HOME/vein` or `~/.config/vein` |

Set `VEIN_HOME` to use another folder. It holds:

| Path | Content | Share it? |
|---|---|---|
| `workspace/` | One file for each request, folder and environment | Yes, for example with Git |
| `local.json` | Secrets, saved values, cookies, theme, window size | **No** |
| `history/` | Earlier responses | **No** |
| `replaced/` | Files that another program changed before Vein wrote them | No |

- Vein keeps tokens and passwords from the Auth tab, and variables marked Secret, out of `workspace/`. A token that you type in a URL, header or body does go into the file: use a secret variable for it.
- **`local.json` and `history/` are plain text.** They are not encrypted.
- Vein reads `workspace/` again when you come back to its window, so `git pull` just works.
- The first start of version 0.2 moves the data of version 0.1 over. The old file stays as `workspace.v1.json`.

## Extract

In the Extract tab, write a variable name and where its value is. `$.data.token` is a place in the JSON body, and `header:Location` is a header. Vein saves the value when the status is below 400. It belongs to the active environment, and goes before other variables with the same name. You can see and remove saved values under Variables.

## Tests

Each row of the Tests tab has a part of the response, a comparison, and a value. The value can use variables.

| Part | Meaning |
|---|---|
| `status` | The status code |
| `time` | Milliseconds until the full response is there |
| `size` | Bytes of the body |
| `body` | The body as text |
| `header:Name` | A header |
| `$.data.id` | A place in the JSON body |

- `1` and `1.0` are the same number.
- When a path finds more than one value, `contains` looks at all of them. The other comparisons use the first one.

## Runs

Press Run under the list of requests, or open the settings of a folder and press Run there.

- Vein sends the requests one after the other, in the order of the list. So a login request can save a token for the ones after it.
- A request fails when there is no response, when a test fails, or when Extract does not find a value.
- A status of 400 or more also fails, unless one of the tests looks at `status`.
- Click a request in the result to see its response. Copy report gives the result as text.

## Limits

- HTTPS needs a server with TLS 1.3. Older servers fail with a message.
- Blood is pre-alpha and its TLS code has had no security audit. Do not use Vein for sensitive production credentials.
- HTTP/1.1 and IPv4 only
- No file uploads (multipart), GraphQL, WebSocket, gRPC, OAuth flows, client certificates or scripts. Test scripts from Postman and Insomnia do not come along with an import. Import tells you what it leaves out.
- Vein reads up to 32 MB of a response, and shows and keeps the first 2 MB

## Code

| File | Job |
|---|---|
| `model.blood` | Folders, requests and environments |
| `files.blood`, `store.blood`, `legacy.blood` | Turn them into files and back |
| `compose.blood`, `curl.blood` | Turn a request into an HTTP request or a `curl` command, and back |
| `import.blood`, `postman.blood`, `insomnia.blood`, `openapi.blood`, `browse.blood` | Import |
| `net.blood`, `cookies.blood` | Send requests on worker threads, and keep cookies |
| `jsonpath.blood`, `saves.blood`, `history.blood` | Filters, extracted values, and earlier responses |
| `checks.blood`, `run.blood` | Tests, and runs of a folder |
| `app.blood` | State and every action, with no side effects |
| `area.blood`, `area_view.blood` | The text editor and response viewer |
| `view.blood`, `sidebar.blood`, `dialogs.blood`, `checks_view.blood`, `picker.blood`, `main.blood` | The window |
| `icon.c` | The window icon on Windows |
| `tools/` | Icons, and scripts that make and try the packages |

## License

[MIT](LICENSE)
