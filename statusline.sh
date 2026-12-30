#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────────╮
# │  Claude Code status line · sleek / colorful / informative                    │
# │  Wired up via ~/.claude/settings.json → "statusLine": {"command": ...}       │
# ╰──────────────────────────────────────────────────────────────────────────────╯
#
#  What it shows (left → right):
#    ✦ model · effort · fast     project/dir     ⌥ branch +staged ~modified ?untracked ✗conflicts ↑ahead ↓behind #PR
#    ━━━━╸───── 45% 450k/1M      5h 24% · 7d 41% (rate limits, Pro/Max only)     $cost     ◷ duration
#    +added -removed             ● cache 91%     “session name”
#  Fits on one row when the terminal is wide enough, otherwise splits into two.
#  Low-priority segments are dropped first when space is tight.
#
#  Knobs — edit below, or export the CC_SL_* variable before launching claude:
#    CC_SL_ICONS      unicode | nerd | ascii     (nerd needs a Nerd Font in your terminal)
#    CC_SL_LAYOUT     auto | 1 | 2               (rows)
#    CC_SL_BAR        width of the context bar   (cells, default 10)
#    CC_SL_TRUECOLOR  1 | 0                      (force / disable 24-bit color; auto-detected from $COLORTERM)
#    SHOW_*           1 | 0                      (toggle segments)
#
#  Test it:
#    echo '{"model":{"display_name":"Opus"},"workspace":{"current_dir":"'"$PWD"'"},"context_window":{"used_percentage":42}}' \
#      | COLUMNS=140 ~/.claude/statusline.sh

shopt -s extglob
export LC_NUMERIC=C
case "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" in
  *[Uu][Tt][Ff]-8*|*[Uu][Tt][Ff]8*) ;;
  *) export LC_ALL=C.UTF-8 ;;
esac

ICONS=${CC_SL_ICONS:-unicode}
LAYOUT=${CC_SL_LAYOUT:-auto}
BAR_WIDTH=${CC_SL_BAR:-10}
SHOW_GIT=1
SHOW_RATE=1
SHOW_COST=1
SHOW_DURATION=1
SHOW_LINES=1
SHOW_CACHE=1
SHOW_SESSION=1
SHOW_VERSION=0

# ── input ────────────────────────────────────────────────────────────────────
input=$(cat)
[[ -z $input ]] && exit 0

eval "$(jq -r '
  def s(f): (f // "") | tostring;
  @sh "MODEL=\(s(.model.display_name))",
  @sh "CUR=\(s(.workspace.current_dir // .cwd))",
  @sh "PROJ=\(s(.workspace.project_dir))",
  @sh "WT=\(s(.workspace.git_worktree // .worktree.name))",
  @sh "COST=\(s(.cost.total_cost_usd))",
  @sh "DUR_MS=\(s(.cost.total_duration_ms))",
  @sh "ADDED=\(s(.cost.total_lines_added))",
  @sh "REMOVED=\(s(.cost.total_lines_removed))",
  @sh "CTX_PCT=\(s(.context_window.used_percentage))",
  @sh "CTX_SIZE=\(s(.context_window.context_window_size))",
  @sh "CTX_IN=\(s(.context_window.total_input_tokens))",
  @sh "CU_IN=\(s(.context_window.current_usage.input_tokens))",
  @sh "CU_CC=\(s(.context_window.current_usage.cache_creation_input_tokens))",
  @sh "CU_CR=\(s(.context_window.current_usage.cache_read_input_tokens))",
  @sh "RL5=\(s(.rate_limits.five_hour.used_percentage))",
  @sh "RL5_AT=\(s(.rate_limits.five_hour.resets_at))",
  @sh "RL7=\(s(.rate_limits.seven_day.used_percentage))",
  @sh "RL7_AT=\(s(.rate_limits.seven_day.resets_at))",
  @sh "CACHE_WARM=\(s(.prompt_cache.warm))",
  @sh "CACHE_HIT=\(s(.prompt_cache.hit_ratio))",
  @sh "FAST=\(s(.fast_mode))",
  @sh "EFFORT=\(s(.effort.level))",
  @sh "VIM=\(s(.vim.mode))",
  @sh "AGENT=\(s(.agent.name))",
  @sh "PR_NUM=\(s(.pr.number))",
  @sh "PR_URL=\(s(.pr.url))",
  @sh "PR_STATE=\(s(.pr.review_state))",
  @sh "SESSION=\(s(.session_name))",
  @sh "VERSION=\(s(.version))"
' <<<"$input" 2>/dev/null)"
: "${MODEL:=Claude}" "${CUR:=$PWD}"

# ── color engine (24-bit with automatic 256-color fallback) ──────────────────
TC=0
[[ ${COLORTERM:-} == @(truecolor|24bit) ]] && TC=1
[[ ${CC_SL_TRUECOLOR:-} == 1 ]] && TC=1
[[ ${CC_SL_TRUECOLOR:-} == 0 ]] && TC=0

rgb_esc() { # rgb_esc VAR 38|48 R G B
  if (( TC )); then
    printf -v "$1" '\e[%d;2;%d;%d;%dm' "$2" "$3" "$4" "$5"
  else
    local r=$3 g=$4 b=$5 idx
    if (( r == g && g == b )); then
      if (( r < 8 )); then idx=16; elif (( r > 248 )); then idx=231; else idx=$(( 232 + (r - 8) * 24 / 240 )); fi
    else
      idx=$(( 16 + 36 * ((r * 5 + 127) / 255) + 6 * ((g * 5 + 127) / 255) + (b * 5 + 127) / 255 ))
    fi
    printf -v "$1" '\e[%d;5;%dm' "$2" "$idx"
  fi
}
hex_fg() { local h=${2#\#}; rgb_esc "$1" 38 $((16#${h:0:2})) $((16#${h:2:2})) $((16#${h:4:2})); }
hex_bg() { local h=${2#\#}; rgb_esc "$1" 48 $((16#${h:0:2})) $((16#${h:2:2})) $((16#${h:4:2})); }

# palette (tuned for dark backgrounds)
hex_fg C_MAUVE  cba6f7;  hex_fg C_LAV   b4befe;  hex_fg C_BLUE  89b4fa;  hex_fg C_SKY   89dceb
hex_fg C_TEAL   94e2d5;  hex_fg C_GREEN a6e3a1;  hex_fg C_YELLOW f9e2af; hex_fg C_PEACH fab387
hex_fg C_RED    f38ba8;  hex_fg C_PINK  f5c2e7;  hex_fg C_DIM   6c7086;  hex_fg C_MUTED 9399b2
hex_fg C_BASE   1e1e2e
R=$'\e[0m'; B=$'\e[1m'

# gradient used for every "how close to a limit" value: green → yellow → peach → red
GRAD=(a6e3a1 f9e2af fab387 f38ba8)
grad_fg() { # grad_fg VAR T   (T in 0..1000)
  local t=$2 nseg=$(( ${#GRAD[@]} - 1 )) seg u h0 h1 r g b
  (( t < 0 )) && t=0; (( t > 1000 )) && t=1000
  seg=$(( t * nseg / 1000 )); (( seg >= nseg )) && seg=$(( nseg - 1 ))
  u=$(( t * nseg - seg * 1000 ))
  h0=${GRAD[seg]}; h1=${GRAD[seg+1]}
  r=$(( 16#${h0:0:2} + (16#${h1:0:2} - 16#${h0:0:2}) * u / 1000 ))
  g=$(( 16#${h0:2:2} + (16#${h1:2:2} - 16#${h0:2:2}) * u / 1000 ))
  b=$(( 16#${h0:4:2} + (16#${h1:4:2} - 16#${h0:4:2}) * u / 1000 ))
  rgb_esc "$1" 38 "$r" "$g" "$b"
}

# ── glyphs ───────────────────────────────────────────────────────────────────
case $ICONS in
  # icons that precede a word carry their own trailing space; icons that prefix a number don't
  nerd)  I_MODEL=' ' I_DIR=' ' I_GIT=' ' I_CLOCK=' ' I_CACHE=' ' I_AGENT=' ' I_RESET=' ' I_CONF=' ' I_WT=' '
         BAR_FULL='━' BAR_HALF='╸' BAR_EMPTY='─' SEP=' │ ' ;;
  ascii) I_MODEL='* ' I_DIR='' I_GIT='' I_CLOCK='' I_CACHE='o ' I_AGENT='@' I_RESET='r' I_CONF='x' I_WT='wt:'
         BAR_FULL='#' BAR_HALF='#' BAR_EMPTY='-' SEP=' | ' ;;
  *)     I_MODEL='✦ ' I_DIR='' I_GIT='⌥ ' I_CLOCK='◷ ' I_CACHE='● ' I_AGENT='◈ ' I_RESET='↺' I_CONF='✗' I_WT='⊞'
         BAR_FULL='━' BAR_HALF='╸' BAR_EMPTY='─' SEP=' │ ' ;;
esac
SEP="${C_DIM}${SEP}${R}"; SEP_W=3

# ── helpers ──────────────────────────────────────────────────────────────────
fmt_dur() { # fmt_dur VAR SECONDS
  local s=$2 o
  if   (( s < 60 ));    then o="${s}s"
  elif (( s < 3600 ));  then o="$(( s / 60 ))m"
  elif (( s < 86400 )); then o="$(( s / 3600 ))h$(( (s % 3600) / 60 ))m"
  else                       o="$(( s / 86400 ))d$(( (s % 86400) / 3600 ))h"; fi
  printf -v "$1" '%s' "$o"
}
fmt_tok() { # fmt_tok VAR N
  local n=$2 o
  if   (( n >= 1000000 )); then
    if (( n % 1000000 == 0 )); then o="$(( n / 1000000 ))M"; else o="$(( n / 1000000 )).$(( (n % 1000000) / 100000 ))M"; fi
  elif (( n >= 10000 ));   then o="$(( (n + 500) / 1000 ))k"
  elif (( n >= 1000 ));    then o="$(( n / 1000 )).$(( (n % 1000) / 100 ))k"
  else                          o="$n"; fi
  printf -v "$1" '%s' "$o"
}
short_dir() { # short_dir VAR CUR PROJ
  local cur=$2 proj=$3 out parts
  if [[ $cur == "$HOME" ]]; then
    out='~'
  elif [[ -n $proj && $proj != "$HOME" && ( $cur == "$proj" || $cur == "$proj"/* ) ]]; then
    local base=${proj##*/} rel=${cur#"$proj"}; rel=${rel#/}
    if [[ -z $rel ]]; then out=$base
    else
      IFS=/ read -ra parts <<<"$rel"
      (( ${#parts[@]} > 2 )) && rel="…/${parts[-2]}/${parts[-1]}"
      out="$base/$rel"
    fi
  else
    out=${cur/#"$HOME"/\~}
    IFS=/ read -ra parts <<<"$out"
    (( ${#parts[@]} > 4 )) && out="${parts[0]}/…/${parts[-2]}/${parts[-1]}"
  fi
  printf -v "$1" '%s' "$out"
}
build_bar() { # build_bar VAR PCT
  local pct=$2 units full half i c s=""
  units=$(( (pct * BAR_WIDTH * 2 + 50) / 100 ))      # half-cell resolution
  full=$(( units / 2 )); half=$(( units % 2 ))
  for (( i = 0; i < BAR_WIDTH; i++ )); do
    if (( i < full )); then
      grad_fg c $(( (2 * i + 1) * 1000 / (2 * BAR_WIDTH) )); s+="${c}${BAR_FULL}"
    elif (( i == full && half )); then
      grad_fg c $(( (2 * i + 1) * 1000 / (2 * BAR_WIDTH) )); s+="${c}${BAR_HALF}"
    else
      s+="${C_DIM}${BAR_EMPTY}"
    fi
  done
  printf -v "$1" '%s' "${s}${R}"
}
git_info() { # populates GIT_* ; returns 1 when not in a repo
  local out line ab xy
  out=$(timeout 2 git --no-optional-locks -C "$1" status --porcelain=v2 --branch 2>/dev/null) || return 1
  GIT_BRANCH='' GIT_OID='' GIT_AHEAD=0 GIT_BEHIND=0 GIT_STAGED=0 GIT_MOD=0 GIT_UNTR=0 GIT_CONF=0
  while IFS= read -r line; do
    case $line in
      '# branch.head '*) GIT_BRANCH=${line#'# branch.head '} ;;
      '# branch.oid '*)  GIT_OID=${line#'# branch.oid '} ;;
      '# branch.ab '*)   ab=${line#'# branch.ab '}; GIT_AHEAD=${ab%% *}; GIT_AHEAD=${GIT_AHEAD#+}
                         GIT_BEHIND=${ab##* }; GIT_BEHIND=${GIT_BEHIND#-} ;;
      '1 '*|'2 '*)       xy=${line:2:2}
                         [[ ${xy:0:1} != . ]] && (( GIT_STAGED++ ))
                         [[ ${xy:1:1} != . ]] && (( GIT_MOD++ )) ;;
      'u '*)             (( GIT_CONF++ )) ;;
      '? '*)             (( GIT_UNTR++ )) ;;
    esac
  done <<<"$out"
  return 0
}

# ── segments ─────────────────────────────────────────────────────────────────
SEG_TXT=() SEG_W=() SEG_PRI=() SEG_GRP=()
add_seg() { # add_seg GROUP PRIORITY TEXT   (lower priority number = kept longer)
  SEG_TXT+=("$3"); SEG_PRI+=("$2"); SEG_GRP+=("$1")
}

# vim mode chip
if [[ -n $VIM ]]; then
  case $VIM in
    INSERT)  hex_bg vb a6e3a1 ;;
    VISUAL*) hex_bg vb cba6f7 ;;
    *)       hex_bg vb 89b4fa ;;
  esac
  add_seg 1 1 "${vb}${C_BASE}${B} ${VIM} ${R}"
fi

# model · effort · fast
MODEL=${MODEL%% (*}
seg="${C_MAUVE}${B}${I_MODEL}${MODEL}${R}"
[[ -n $EFFORT ]]        && seg+=" ${C_DIM}·${R} ${C_LAV}${EFFORT}${R}"
[[ $FAST == true ]]     && seg+=" ${C_DIM}·${R} ${C_PEACH}fast${R}"
[[ -n $AGENT ]]         && seg+=" ${C_PINK}${I_AGENT}${AGENT}${R}"
add_seg 1 1 "$seg"

# directory
short_dir dir "$CUR" "$PROJ"
add_seg 1 2 "${C_BLUE}${I_DIR}${dir}${R}"

# git
if (( SHOW_GIT )) && git_info "$CUR"; then
  if [[ $GIT_BRANCH == '(detached)' || -z $GIT_BRANCH ]]; then name="@${GIT_OID:0:7}"; else name=$GIT_BRANCH; fi
  if (( GIT_STAGED + GIT_MOD + GIT_UNTR + GIT_CONF > 0 )); then bc=$C_PEACH; else bc=$C_GREEN; fi
  seg="${bc}${I_GIT}${name}${R}"
  [[ -n $WT ]]           && seg+=" ${C_MUTED}${I_WT}${WT}${R}"
  (( GIT_STAGED > 0 ))   && seg+=" ${C_GREEN}+${GIT_STAGED}${R}"
  (( GIT_MOD > 0 ))      && seg+=" ${C_YELLOW}~${GIT_MOD}${R}"
  (( GIT_UNTR > 0 ))     && seg+=" ${C_MUTED}?${GIT_UNTR}${R}"
  (( GIT_CONF > 0 ))     && seg+=" ${C_RED}${B}${I_CONF}${GIT_CONF}${R}"
  (( GIT_AHEAD > 0 ))    && seg+=" ${C_SKY}↑${GIT_AHEAD}${R}"
  (( GIT_BEHIND > 0 ))   && seg+=" ${C_PINK}↓${GIT_BEHIND}${R}"
  if [[ -n $PR_NUM ]]; then
    case $PR_STATE in
      approved)          pc=$C_GREEN ;;
      changes_requested) pc=$C_RED ;;
      draft)             pc=$C_MUTED ;;
      *)                 pc=$C_YELLOW ;;
    esac
    pr="#${PR_NUM}"
    [[ -n $PR_URL ]] && pr=$'\e]8;;'"${PR_URL}"$'\e\\'"${pr}"$'\e]8;;\e\\'
    seg+=" ${pc}${pr}${R}"
  fi
  add_seg 1 3 "$seg"
fi

# context window
pct=${CTX_PCT%%.*}
if [[ -z $pct ]]; then
  if [[ -n $CU_IN && -n $CTX_SIZE && $CTX_SIZE != 0 ]]; then
    pct=$(( (${CU_IN:-0} + ${CU_CC:-0} + ${CU_CR:-0}) * 100 / CTX_SIZE ))
  else
    pct=0
  fi
fi
(( pct < 0 )) && pct=0; (( pct > 100 )) && pct=100
build_bar bar "$pct"
grad_fg pc $(( pct * 10 ))
(( pct >= 85 )) && pc="${pc}${B}"
seg="${bar} ${pc}${pct}%${R}"
used=${CTX_IN%%.*}
[[ -z $used && -n $CU_IN ]] && used=$(( ${CU_IN:-0} + ${CU_CC:-0} + ${CU_CR:-0} ))
if [[ -n $used && -n $CTX_SIZE ]]; then
  fmt_tok u "$used"; fmt_tok z "${CTX_SIZE%%.*}"
  seg+=" ${C_DIM}${u}/${z}${R}"
fi
add_seg 2 1 "$seg"

# rate limits (Claude.ai Pro/Max only)
rl_part() { # rl_part VAR LABEL PCT RESETS_AT SHOW_RESET_FROM
  local p=${3%%.*} c reset='' d secs
  if [[ -z $p ]]; then printf -v "$1" ''; return; fi
  grad_fg c $(( p * 10 ))
  if [[ -n $4 ]] && (( p >= $5 )); then
    secs=$(( ${4%%.*} - ${EPOCHSECONDS:-$(date +%s)} )); (( secs < 0 )) && secs=0
    fmt_dur d "$secs"; reset=" ${C_DIM}${I_RESET}${d}${R}"
  fi
  printf -v "$1" '%s' "${C_MUTED}$2${R} ${c}${p}%${R}${reset}"
}
if (( SHOW_RATE )); then
  rl_part r5 '5h' "$RL5" "$RL5_AT" 50
  rl_part r7 '7d' "$RL7" "$RL7_AT" 75
  if [[ -n $r5 || -n $r7 ]]; then
    seg=$r5; [[ -n $r5 && -n $r7 ]] && seg+=" ${C_DIM}·${R} "; seg+=$r7
    add_seg 2 2 "$seg"
  fi
fi

# cost
if (( SHOW_COST )) && [[ -n $COST ]]; then
  printf -v c '$%.2f' "$COST"
  add_seg 2 3 "${C_YELLOW}${c}${R}"
fi

# duration
if (( SHOW_DURATION )) && [[ -n $DUR_MS ]]; then
  fmt_dur d $(( ${DUR_MS%%.*} / 1000 ))
  add_seg 2 4 "${C_TEAL}${I_CLOCK}${d}${R}"
fi

# lines changed
if (( SHOW_LINES )) && (( ${ADDED:-0} + ${REMOVED:-0} > 0 )); then
  add_seg 2 5 "${C_GREEN}+${ADDED:-0}${R} ${C_RED}-${REMOVED:-0}${R}"
fi

# prompt cache
if (( SHOW_CACHE )) && [[ -n $CACHE_HIT ]]; then
  hit=$(( ${CACHE_HIT%%.*} * 100 ))
  if [[ $CACHE_HIT == *.* ]]; then frac="${CACHE_HIT#*.}00"; hit=$(( hit + 10#${frac:0:2} )); fi
  (( hit > 100 )) && hit=100
  [[ $CACHE_WARM == true ]] && dot=$C_GREEN || dot=$C_DIM
  add_seg 2 6 "${dot}${I_CACHE}${R}${C_MUTED}cache${R} ${C_TEAL}${hit}%${R}"
fi

# session name
if (( SHOW_SESSION )) && [[ -n $SESSION ]]; then
  (( ${#SESSION} > 32 )) && SESSION="${SESSION:0:31}…"
  add_seg 2 7 "${C_DIM}“${SESSION}”${R}"
fi

# version
if (( SHOW_VERSION )) && [[ -n $VERSION ]]; then
  add_seg 2 8 "${C_DIM}v${VERSION}${R}"
fi

# ── layout ───────────────────────────────────────────────────────────────────
maxw=$(( ${COLUMNS:-120} - 2 )); (( maxw < 20 )) && maxw=20

# visible width of every segment: strip SGR colors and OSC 8 links in one sed pass (all glyphs used are single-width)
plain=(); while IFS= read -r line; do plain+=("$line"); done < <(printf '%s\n' "${SEG_TXT[@]}" | sed -E $'s/\e\\[[0-9;]*m//g; s/\e\\]8;;[^\e]*\e\\\\//g')
for i in "${!SEG_TXT[@]}"; do SEG_W[i]=${#plain[i]}; done

compose() { # compose VAR MAXW IDX...  → joins segments, dropping lowest-priority ones until they fit
  local out=$1 maxw=$2; shift 2
  local idxs=("$@") w n i k worst worstpri s first
  while :; do
    w=0 n=0
    for i in "${idxs[@]}"; do (( w += SEG_W[i], n++ )); done
    (( n > 1 )) && (( w += (n - 1) * SEP_W ))
    (( w <= maxw || n <= 1 )) && break
    worst=-1 worstpri=-1
    for k in "${!idxs[@]}"; do
      i=${idxs[k]}
      (( SEG_PRI[i] > worstpri )) && { worstpri=${SEG_PRI[i]}; worst=$k; }
    done
    unset 'idxs[worst]'; idxs=("${idxs[@]}")
  done
  s='' first=1
  for i in "${idxs[@]}"; do
    if (( first )); then s=${SEG_TXT[i]}; first=0; else s+="${SEP}${SEG_TXT[i]}"; fi
  done
  printf -v "$out" '%s' "$s"
}

left=() right=()
for i in "${!SEG_TXT[@]}"; do
  if [[ ${SEG_GRP[i]} == 1 ]]; then left+=("$i"); else right+=("$i"); fi
done

total=0
for i in "${!SEG_TXT[@]}"; do (( total += SEG_W[i] )); done
(( total += (${#SEG_TXT[@]} - 1) * SEP_W ))

if [[ $LAYOUT == 2 ]] || { [[ $LAYOUT == auto ]] && (( total > maxw )); }; then
  compose l1 "$maxw" "${left[@]}"
  compose l2 "$maxw" "${right[@]}"
  printf '%s\e[0m\n' "$l1"
  [[ -n $l2 ]] && printf '%s\e[0m\n' "$l2"
else
  compose l1 "$maxw" "${left[@]}" "${right[@]}"
  printf '%s\e[0m\n' "$l1"
fi
