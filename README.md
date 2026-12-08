# httpYac for Zed

在 Zed 中编辑 `.http` / `.rest` 文件，并直接调用 [httpyac CLI](https://httpyac.github.io/guide/installation_cli.html) 发送请求。

- HTTP 方法、URL、请求头、变量、注释、元数据和响应状态高亮。
- 请求大纲，以及 JSON、XML、GraphQL 请求体的语言注入。
- 请求行旁的运行按钮，支持省略方法的 GET 请求。
- 运行当前请求或整个文件，执行前自动保存当前文件。
- 在 Zed 集成终端查看响应状态、响应头、响应体和测试结果。

## 安装

需要支持语言任务的 Zed、Node.js 和可从终端 `PATH` 找到的 httpyac：

```sh
npm install -g httpyac
httpyac --version
```

首版支持 macOS / Linux，任务使用 POSIX shell 语法，可配合 `sh`、`bash`、`zsh` 使用。测试基线为 httpyac `6.16.7`。

安装开发扩展：

1. 在 Zed 命令面板执行 `zed: install dev extension`，选择本仓库根目录。
2. 首次安装时，Zed 会下载固定版本的 grammar 及所需构建工具。
3. 打开 [examples/requests.http](examples/requests.http)，确认状态栏的语言为 **HTTP (httpyac)**。

本项目使用声明式语言扩展。修改配置或查询后，可在扩展页面重新构建开发扩展；加载异常时用 `zed: open log` 查看日志。

### 已安装其他 HTTP 扩展

如果 `.http` 文件当前使用的是另一个语言扩展，在 Zed 设置中指定文件关联：

```json
{
  "file_types": {
    "HTTP (httpyac)": ["http", "rest"]
  }
}
```

也可以通过状态栏的语言选择器，手动切换为 **HTTP (httpyac)**。运行按钮和语言任务仅在该语言下提供。

## 使用

先将文件保存为 `.http` 或 `.rest`，用 `###` 分隔多个请求：

```http
@baseUrl = https://httpbingo.org

### Read
GET {{baseUrl}}/get
Accept: application/json

### Create
POST {{baseUrl}}/post
Content-Type: application/json

{
  "message": "hello from Zed"
}
```

| 入口 | 操作 |
| --- | --- |
| 请求行左侧的运行按钮 | 执行该请求 |
| 光标位于请求内，执行 `task: spawn` → `httpyac: Send Request` | 执行当前请求，支持请求头和请求体内的光标位置 |
| `task: spawn` → `httpyac: Send All Requests` | 按 httpyac 的顺序执行当前文件中的全部请求 |

任务会保存当前文件，从文件所在目录调用 httpyac，并在集成终端显示结果。同一任务复用终端，保留输出和退出状态。没有可执行路径的未命名缓冲区需要先保存。

示例直接调用 [httpbingo](https://httpbingo.org/) 远程测试服务；可把 `@baseUrl` 改为自己的服务地址。`examples/payload.json` 演示了相对于 `.http` 文件加载请求体。

### 环境和变量

变量、`.env`、`http-client.env.json`、`httpyac.config.js`、认证和脚本均使用 httpyac 原生行为。例如，在项目的 `.env` 中定义：

```dotenv
API_TOKEN=example-token
```

然后在请求头中引用：

```http
GET https://httpbingo.org/headers
Authorization: Bearer {{API_TOKEN}}
```

需要选择环境或添加 CLI 参数时，可通过 `zed: open project tasks` 在 `.zed/tasks.json` 中覆盖语言任务。相同 runnable 标签的项目任务优先于扩展默认任务。例如使用 `dev` 环境：

```json
[
  {
    "label": "httpyac: Send Request (dev)",
    "command": "httpyac",
    "args": [
      "send",
      "\"./$HTTPYAC_TASK_FILE\"",
      "--line",
      "\"$((HTTPYAC_TASK_ROW - 1))\"",
      "--output",
      "response",
      "--env",
      "dev"
    ],
    "env": {
      "HTTPYAC_TASK_FILE": "$ZED_FILENAME",
      "HTTPYAC_TASK_ROW": "$ZED_ROW"
    },
    "cwd": "$ZED_DIRNAME",
    "tags": ["httpyac-request"],
    "save": "current"
  }
]
```

使用项目本地安装的 httpyac 时，也可把任务的 `command` 改为 `npx --no-install httpyac`。更多参数见 [httpyac CLI 文档](https://httpyac.github.io/guide/installation_cli.html)。

### 排查问题

- **看不到按钮或任务**：确认文件语言为 `HTTP (httpyac)`，请求用 `###` 分隔，并检查请求语法是否完整。
- **终端提示找不到 httpyac**：在 Zed 终端运行 `httpyac --version`，确认登录 shell 的 `PATH` 包含安装位置。
- **请求失败或断言失败**：查看终端中 httpyac 的错误信息和退出状态。
- **请求体高亮异常**：语法覆盖以固定版本的 tree-sitter-http 为基础。建议请求体末尾保留换行；该 grammar 对部分未完成内容、紧凑 JSON 和 httpyac 特有语法的识别有限。JSON / XML / GraphQL 注入还需要 Zed 中有对应语言支持。

## 开发和远程测试

语言配置、查询和任务位于 `languages/http/`。执行任务时，通过环境变量传递文件名，保留 shell 引用；以文件目录作为工作目录，避免含空格、中文或符号链接的绝对路径被错误处理。Zed 行号从 1 开始，传入 httpyac 的 `--line` 前减 1。

测试直接使用 httpyac 调用 `https://httpbingo.org`，需要网络连接。测试请求位于 [examples/requests.http](examples/requests.http)，从仓库根目录执行：

```sh
cd examples

# 运行文件中的全部四个请求
httpyac send ./requests.http --all --output response

# 运行第 5 行的 GET 请求，CLI 行号从 0 开始
httpyac send ./requests.http --line 4 --output response

# 从第 14 行的 JSON 请求体定位对应的 POST 请求
httpyac send ./requests.http --line 13 --output response
```

四个请求预期均返回 HTTP 200，可检查以下回显内容：

| 请求 | 预期回显 |
| --- | --- |
| GET `/get?client=httpyac` | `args.client` 包含 `httpyac` |
| POST `/post`，内联 JSON | `json` 包含 `client: httpyac` 和 `editor: Zed` |
| 省略方法的 GET `/headers` | `headers` 包含 `Accept: application/json` |
| POST `/post`，读取 `payload.json` | `json` 包含 `client: httpyac` 和 `source: payload.json` |

在 Zed 中打开同一示例文件，确认语言为 `HTTP (httpyac)`，并验证：

1. 请求高亮、大纲和请求行旁的运行按钮正常显示。
2. 点击运行按钮，或从请求头、JSON 请求体内启动 `httpyac: Send Request`，仅执行对应请求。
3. 修改查询参数后直接运行，确认文件已自动保存，httpbingo 回显最新参数。
4. 启动 `httpyac: Send All Requests`，确认终端显示四个请求的响应和执行汇总。

## 参考

- [zed-extension-hurl](https://github.com/charlesvhe/zed-extension-hurl)：行内 runnable 与任务交互参考。
- [rest-nvim/tree-sitter-http](https://github.com/rest-nvim/tree-sitter-http)：HTTP grammar，扩展清单固定到具体提交。
- [Zed 语言扩展文档](https://zed.dev/docs/extensions/languages)与[任务文档](https://zed.dev/docs/tasks)。
