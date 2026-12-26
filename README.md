# OpenCode development environment

Contains:

+ OpenCode 2.6
+ Ubuntu 26.04
+ Python 3.14, pipx
+ Node.js 26, npm, npx
+ git, wget, curl, mc, micro, jq, yq, ...
+ (optional, `--build-arg INSTALL_CPP=1`) GCC, make, cmake
+ (optional, `--build-arg INSTALL_JAVA=1`) OpenJDK 25, maven, gradle
+ (optional, `--build-arg INSTALL_RUST=1`) Rust 1.93, cargo
+ (optional, `--build-arg INSTALL_RUST_ANALYZER=1`) [rust-analyzer](https://github.com/rust-lang/rust-analyzer)
+ (optional, `--build-arg INSTALL_PHP=1`) PHP 8.5, composer
+ (optional, `--build-arg INSTALL_GOLANG=1`) Go 1.27
+ (optional, `--build-arg INSTALL_MERCURIAL=1`) mercurial
+ (optional, `--build-arg INSTALL_IMAGEMAGICK=1`) Imagemagick
+ (optional, `--build-arg INSTALL_LIBREOFFICE=1`) LibreOffice
+ (optional, `--build-arg INSTALL_FFMPEG=1`) FFMPEG
+ (optional, `--build-arg INSTALL_PANDOC=1`) Pandoc
+ (optional, `--build-arg INSTALL_UV=1`) uv, uvx
+ (optional, `--build-arg INSTALL_POSTGRES_STEWARD_MCP=1`) [postgres-steward-mcp](https://github.com/a-lafon/postgres-steward-mcp)
+ (optional, `--build-arg INSTALL_DBHUB=1`) [dbhub](https://github.com/bytebase/dbhub)
+ (optional, `--build-arg INSTALL_DDGS=1`) [ddgs](https://github.com/deedy5/ddgs)
+ (optional, `--build-arg INSTALL_REDIS_MCP_SERVER=1`) [redis-mcp-server](https://github.com/redis/mcp-redis)
+ (optional, `--build-arg INSTALL_MONGODB_LENS=1`) [mongodb-lens](https://github.com/furey/mongodb-lens)
+ (optional, `--build-arg INSTALL_MARKITDOWN=1`) [MarkItDown](https://github.com/microsoft/markitdown) + MCP
+ (optional, `--build-arg INSTALL_REA=1`) [rea](https://github.com/morluto/rea)
+ (optional, `--build-arg INSTALL_GRAPHIFY=1`) [Graphify](https://github.com/Graphify-Labs/graphify)
+ (optional, `--build-arg INSTALL_GHIDRA=1`) [Ghidra](https://github.com/NationalSecurityAgency/ghidra)
+ (optional, `--build-arg INSTALL_RIZIN=1`) [rizin](https://github.com/rizinorg/rizin)
+ (optional, `--build-arg INSTALL_PLAYWRIGHT_CLI=1`) [playwright-cli](https://github.com/microsoft/playwright-cli)
+ (optional, `--build-arg INSTALL_PLAYWRIGHT_MCP=1`) [playwright-mcp](https://github.com/microsoft/playwright-mcp)
+ (optional, `--build-arg INSTALL_SERENA=1`) [serena](https://github.com/oraios/serena)
+ (optional, `--build-arg INSTALL_CONTEXT_MODE=1`) [context-mode](https://github.com/mksglu/context-mode)
+ (optional, `--build-arg INSTALL_CODEGRAPH=1`) [CodeGraph](https://github.com/colbymchenry/codegraph)

## Build

```bash
docker image build -t opencode:latest .
```

To match internal user `opencode` with current system user, use `OPENCODE_UID` and `OPENCODE_GID` build args:

```bash
docker image build \
  --build-arg OPENCODE_UID=$(id -u) \
  --build-arg OPENCODE_GID=$(id -g) \
  -t opencode:latest \
  .
```

Other available build args see in `Dockerfile`.

## Run

Copy `docker-compose.yml`

```bash
mkdir -m 0777 data
docker compose up -d
```

Use TUI: `docker exec -it opencode opencode`

Use WebUI: `docker exec -it opencode opencode pair` and open link.

Use GUI: download desktop app from [OpenCode releases page](https://github.com/anomalyco/opencode/releases), paste link returned by `opencode pair` command.

Connect to local [ollama](https://github.com/ollama/ollama). Add to `~/.config/opencode/opencode.json`:

```json
"providers": {
  "ollama": {
    "settings": {
      "baseURL": "http://127.0.0.1:11434/v1",
    },
    "models": {
      "qwen4-gsq-rco:35b-a3b_iq2_s": {
        "limit": {
          "context": 256000,
          "input": 240000,
        },
      },
    },
  },
},
```

Connect to local [llama.cpp](https://github.com/ggml-org/llama.cpp). Add to `~/.config/opencode/opencode.json`:

```json
"providers": {
  "llamacpp": {
    "name": "llama.cpp",
    "package": "@opencode/ai/providers/openai-compatible",
    "settings": {
      "baseURL": "http://127.0.0.1:9931/v1"
    },
    "models": {
      "qwen4-gsq-rco:35b-a3b_iq2_s": {
        "name": "qwen4-gsq-rco:35b-a3b_iq2_s",
        "capabilities": {
          "tools": true,
          "input": ["text", "image"],
          "output": ["text"],
          "reasoning": {
            "supported": true,
            "effort": ["low", "high", "xhigh"]
          }
        },
        "settings": {
          "reasoningEffort": "high"
        },
        "limit": {
          "context": 256000,
          "input": 240000
        }
      },
    },
  },
},
```

(replace `qwen4-gsq-rco:35b-a3b_iq2_s` with your model alias and adjust model settings)

## Plugins and skills

### [opencode-mem](https://github.com/tickernelz/opencode-mem)

Installation. Add plugin to `~/.config/opencode/opencode.json`:

```json
"plugins": ["opencode-mem@3.2.1"]
```

Configuration. Change defaults in `~/.config/opencode/opencode-mem.jsonc`:

```json
"embeddingModel": "Xenova/bge-m3", //for multi-language support

"opencodeProvider": "ollama", //or llamacpp or other model provider configured in OpenCode
"opencodeModel": "inherit", //use current OpenCode model

"autoCaptureEnabled": true,
"autoCaptureLanguage": "auto",
```

Memory explorer will be available at http://localhost:4747

### [Plannotator](https://github.com/backnotprop/plannotator)

Installation (or upgrade):

```bash
curl -fsSL https://plannotator.ai/install.sh | bash
```

Configuration. Add plugin to `~/.config/opencode/opencode.json`:

```json
"plugins": [
{
  "package": "@plannotator/opencode@latest",
  "options": {
      "workflow": "manual"
    },
  },
],
```

Environment. To use as remote service:

```bash
PLANNOTATOR_REMOTE: "1"
PLANNOTATOR_URL_HOST: "localhost"
PLANNOTATOR_PORT: "19432"
PLANNOTATOR_BIN: "/home/opencode/.local/bin/plannotator"
```

Plannotator will be available at http://localhost:19432

### [CodeGraph](https://github.com/colbymchenry/codegraph)

Installation:

```bash
codegraph install --target opencode --location global
```

Initialize in project:

```bash
codegraph init
```

### [serena](https://github.com/oraios/serena)

Installation:

```bash
serena init
```

Download LSP components:

```bash
serena download-ls-dependencies cpp bash go html java markdown php_phpantom python rust typescript yaml json
```

**Note** Serena 2.1.0 not yet support OpenCode. Download [context file](https://github.com/oraios/serena/blob/main/src/serena/resources/config/contexts/opencode.yml) to `~/.serena/opencode.yml`.

Add MCP server:

```json
"mcp": {
  "servers": {
    "serena": {
      "type": "local",
      "codemode": false,
      "command": [
        "serena",
        "start-mcp-server",
        "--context", "/home/opencode/.serena/opencode.yml",
        "--project-from-cwd"
      ]
    }
  }
}
```

Initialize in project:

```bash
serena project create
```

### [find-skills](https://github.com/vercel-labs/skills)

A skill to search and install other skills.

Installation:

```bash
#in current project
npx skills add https://github.com/vercel-labs/skills --skill find-skills

#globally
npx skills add https://github.com/vercel-labs/skills --skill find-skills --agent opencode -g
```

### [playwright-cli](https://github.com/microsoft/playwright-cli)

Install globally:

```bash
playwright-cli install --skills=agents --global
```

Install in project directory:

```bash
playwright-cli install --skills=agents
```

Open dashboard:

```bash
playwright-cli show --port=9223
```

### [REA: Reverse Engineer Anything](https://github.com/morluto/rea)

Installation:

```bash
rea setup --client opencode
```

Build image with `--build-arg INSTALL_GHIDRA=1` to enable [Ghidra](https://github.com/NationalSecurityAgency/ghidra) reverse-engineering tools.

Build image with `--build-arg INSTALL_RIZIN=1` to enable [Rizin](https://github.com/rizinorg/rizin) reverse-engineering framework.

### [Graphify](https://github.com/Graphify-Labs/graphify)

Install globally:

```bash
graphify install --platform opencode
```

Install in project directory:

```bash
graphify install --project --platform opencode
```

In project opened at OpenCode:

```plain
/graphify .
```

### [context-mode](https://github.com/mksglu/context-mode)

Installation:

```bash
context-mode setup
```

## Skill libraries

+ [Skills](https://www.skills.sh/) - skills registry
+ [github/awesome-copilot](https://github.com/github/awesome-copilot)
+ [obra/superpowers](https://github.com/obra/superpowers)
+ [mattpocock/skills](https://github.com/mattpocock/skills)
+ [affaan-m/ECC](https://github.com/affaan-m/ECC)
+ [samber/cc-skills-golang](https://github.com/samber/cc-skills-golang)
+ [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill)
+ [nat/oc-mwg](https://code.doublebyte.ru/nat/oc-modern-web-guidance)

## MCP

[awesome-mcp.tools](https://awesome-mcp.tools/) - MCP registry

Add configuration into project `opencode.json`.

### [dbhub](https://github.com/bytebase/dbhub)

```json
"mcp": {
  "servers": {
    "dbhub": {
      "type": "local",
      "command": ["dbhub"],
      "environment": {
        "DSN": "postgres://username:password@localhost:5432/dbname",
        "TRANSPORT": "stdio",
      },
    },
  },
},
```

DSN examples:

+ `postgres://user:pass@localhost:5432/app`
+ `sqlite:///./app.db`
+ `clickhouse://default:@localhost:8123/default`
+ `mongodb://user:pass@localhost:27017/app`
+ `redis://user:pass@localhost:6379/0`

### [playwright-mcp](https://github.com/microsoft/playwright-mcp)

```json
"mcp": {
  "playwright": {
    "type": "local",
    "command": ["playwright-mcp"],
    "enabled": true
  }
}
```

### [markitdown-mcp](https://github.com/microsoft/markitdown/tree/main/packages/markitdown-mcp)

```json
"mcp": {
  "servers": {
    "markitdown": {
      "type": "local",
      "command": ["markitdown-mcp"],
    },
  },
},
```

### [ddgs](https://github.com/deedy5/ddgs)

```json
"mcp": {
  "servers": {
    "ddgs": {
      "type": "local",
      "command": ["ddgs", "mcp"],
    },
  },
},
```

### [postgres-steward-mcp](https://github.com/a-lafon/postgres-steward-mcp)

```json
"mcp": {
  "servers": {
    "pg": {
      "type": "local",
      "command": ["postgres-steward-mcp"],
      "environment": {
        "DATABASE_URI": "postgres://username:password@localhost:5432/dbname"
      },
    },
  },
},
```

### [redis-mcp-server](https://github.com/redis/mcp-redis)

```json
"mcp": {
  "servers": {
    "redis": {
      "type": "local",
      "command": ["redis-mcp-server"],
      "environment": {
        "REDIS_HOST": "localhost",
        "REDIS_PORT": "6379",
        "REDIS_DB": "0",
      },
    },
  },
},
```

### [mongodb-lens](https://github.com/furey/mongodb-lens)

```json
"mcp": {
  "servers": {
    "mongodb": {
      "type": "local",
      "command": ["mongodb-lens"],
      "environment": {
        "CONFIG_MONGO_URI": "mongodb://username:password@hostname:27017/mydatabase?authSource=admin",
      },
    },
  },
},
```
