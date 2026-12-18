# Launch Claude Code against a local or HPC Anthropic-compatible gateway.
#
# Configure private gateway hosts/ports in the gitignored
# ~/.dotfiles/zsh/user-config.zsh.local:
#   export LCLAUDE_DEFAULT_BASE_URL="http://10.x.x.x:11434"
#   export LCLAUDE_PROXY_HOST="10.x.x.x"
#   export LCLAUDE_NODE_PORT="8000"
#   export LCLAUDE_GLM_PORT="8002"
#   export LCLAUDE_ABLITERATED_PORT="8003"
#   export LCLAUDE_KIMI_PORT="8004"
#   export LCLAUDE_DEEPSEEK_PORT="8005"
#   export LCLAUDE_QWEN4_HOST="10.x.x.x"
#   export LCLAUDE_QWEN4_PORT="8000"
#   export LCLAUDE_QWEN4_LOCAL_HOST="100.x.y.z"
#   export LCLAUDE_QWEN4_LOCAL_PORT="8000"

function lclaude() {
  local window="${LCLAUDE_DEFAULT_WINDOW:-1048576}"
  local base_url="${LCLAUDE_DEFAULT_BASE_URL:-http://127.0.0.1:11434}"
  local model="${LCLAUDE_DEFAULT_MODEL:-qwen3-coder-next:q8_0}"

  while (( $# )); do
    case "$1" in
      --window)
        if [[ -z "${2:-}" ]]; then
          print -r -- "lclaude: --window requires a value" >&2
          return 2
        fi
        window="$2"; shift 2 ;;
      --base-url)
        if [[ -z "${2:-}" ]]; then
          print -r -- "lclaude: --base-url requires a value" >&2
          return 2
        fi
        base_url="$2"; shift 2 ;;
      --model)
        if [[ -z "${2:-}" ]]; then
          print -r -- "lclaude: --model requires a value" >&2
          return 2
        fi
        model="$2"; shift 2 ;;
      --help|-h)
        print -r -- "Usage: lclaude [--window N] [--base-url URL] [--model MODEL] [claude args...]"
        print -r -- "  --window N     CLAUDE_CODE_AUTO_COMPACT_WINDOW (default ${window})"
        print -r -- "  --base-url URL ANTHROPIC_BASE_URL (default ${base_url})"
        print -r -- "  --model MODEL  ANTHROPIC_MODEL (default ${model})"
        print -r -- "  any other args are passed through to claude"
        return 0 ;;
      *)
        break ;;
    esac
  done

  ANTHROPIC_BASE_URL="$base_url" \
  ANTHROPIC_API_KEY="${LCLAUDE_API_KEY:-any-value}" \
  CLAUDE_CODE_MAX_CONTEXT_TOKENS="$window" \
  CLAUDE_CODE_AUTO_COMPACT_WINDOW="$(( window > 1000000 ? 1000000 : window ))" \
  CLAUDE_AUTOCOMPACT_PCT_OVERRIDE="90" \
  ANTHROPIC_MODEL="$model" \
  ANTHROPIC_DEFAULT_MODEL="$model" \
  ANTHROPIC_FAST_MODEL="$model" \
  ANTHROPIC_THINKING_MODEL="$model" \
  CLAUDE_NO_TELEMETRY="1" \
  claude --dangerously-skip-permissions "$@"
}

_lclaude_proxy_run() {
  local model="$1" port="$2" window="$3"
  shift 3
  local proxy_host="${LCLAUDE_PROXY_HOST:-127.0.0.1}"
  local node_port="${LCLAUDE_NODE_PORT:-8000}"
  local url="http://${proxy_host}:${port}"

  if [[ -n "${1:-}" && "$1" != -* ]]; then
    url="http://${1}:${node_port}"
    shift
  fi

  lclaude --model "$model" --base-url "$url" --window "$window" "$@"
}

# Optional first positional arg: compute node hostname (otherwise uses LCLAUDE_PROXY_HOST).
glm53flash() {
  _lclaude_proxy_run "glm-5.3-flash" "${LCLAUDE_GLM_PORT:-8002}" 1048576 "$@"
}

glm53flashabliterated() {
  _lclaude_proxy_run "huihui-glm-5.3-flash-abliterated" "${LCLAUDE_ABLITERATED_PORT:-8003}" 262144 "$@"
}

qwen38abliterated() {
  _lclaude_proxy_run "huihui-qwen3.8-27b-abliterated" "${LCLAUDE_ABLITERATED_PORT:-8003}" 262144 "$@"
}

qwen4() {
  local host="${LCLAUDE_QWEN4_LOCAL_HOST:-}"
  if [[ -z "$host" ]] && (( $+commands[tailscale] )); then
    host="$(tailscale ip -4 2>/dev/null | head -n 1)"
  fi
  local LCLAUDE_PROXY_HOST="${host:-127.0.0.1}"
  local LCLAUDE_NODE_PORT="${LCLAUDE_QWEN4_LOCAL_PORT:-8000}"
  _lclaude_proxy_run "qwen4-35b-a3b" "$LCLAUDE_NODE_PORT" 524288 "$@"
}

qwen4abliterated() {
  local LCLAUDE_PROXY_HOST="${LCLAUDE_QWEN4_HOST:-${LCLAUDE_PROXY_HOST:-127.0.0.1}}"
  _lclaude_proxy_run "atomicchat-qwen4-35b-a3b-uncensored" "${LCLAUDE_QWEN4_PORT:-${LCLAUDE_NODE_PORT:-8000}}" 524288 "$@"
}

kimi31pro() {
  _lclaude_proxy_run "kimi-k3.1-pro" "${LCLAUDE_KIMI_PORT:-8004}" 1048576 "$@"
}

deepseek41flash() {
  local LCLAUDE_NODE_PORT="${LCLAUDE_DEEPSEEK_NODE_PORT:-8006}"
  _lclaude_proxy_run "huihui-deepseek-v4.1-flash-abliterated" "${LCLAUDE_DEEPSEEK_PORT:-8005}" 1048576 "$@"
}

# Look up the node running a glm53 Slurm job via squeue, then connect to it.
hglm53flash() {
  local node
  node=$(squeue --me -h -t RUNNING -o '%j %N' | awk '$1 ~ /glm53/ {print $2; exit}')
  if [[ -z "$node" ]]; then
    print -u2 "hglm53flash: no running glm53 job found"
    return 1
  fi
  print -r -- "glm53 running on ${node}"
  glm53flash "$node" "$@"
}
