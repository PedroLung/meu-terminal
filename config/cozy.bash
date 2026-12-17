# Tema cacto pro bash (o zsh usa o ~/.zshrc). Pra desligar, apague a linha "cozy.bash" do ~/.bashrc.
[[ $- == *i* ]] || return 0

__cozy_prompt() {
  local code=$?
  local r='\[\e[0m\]' dim='\[\e[38;2;143;135;123m\]'
  local lilas='\[\e[38;2;79;191;139m\]' arrow='\[\e[38;2;156;175;136m\]'
  (( code != 0 )) && arrow='\[\e[38;2;224;108;95m\]'
  __cozy_branch=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
  local git=''
  # a branch entra por referência, pra um nome malicioso não ser executado pelo prompt
  [[ -n $__cozy_branch ]] && git=" ${dim}on \${__cozy_branch}"
  PS1="\[\e]0;\w\a\]\n${lilas}\w${git} ${arrow}»${r} "
}
PROMPT_COMMAND=__cozy_prompt

__cozy_hello() {
  local p=$'\e[38;2;79;191;139m' k=$'\e[38;2;245;194;231m' b=$'\e[38;2;232;227;217m'
  local d=$'\e[38;2;143;135;123m' r=$'\e[0m'
  local os mem up
  os=$(. /etc/os-release; echo "$PRETTY_NAME")
  mem=$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%.1f / %.1f GiB", (t-a)/1048576, t/1048576}' /proc/meminfo)
  up=$(awk '{printf "%dh %dmin", $1/3600, ($1%3600)/60}' /proc/uptime)
  printf '\n'
  printf '  %s              %s╭─ system\n' "$p" "$d"
  printf '  %s   ▐▛███▜▌    %s│ %sos      %s%s\n' "$p" "$d" "$b" "$r" "$os"
  printf '  %s  ▝▜█████▛▘   %s│ %sshell   %sbash %s\n' "$p" "$d" "$b" "$r" "${BASH_VERSION%%(*}"
  printf '  %s    ▘▘ ▝▝     %s│ %sram     %s%s\n' "$p" "$d" "$b" "$r" "$mem"
  printf '  %s              %s│ %suptime  %s%s\n' "$p" "$d" "$b" "$r" "$up"
  printf '  %s              %s╰─\n' "$p" "$d"
  printf '                  \e[38;2;224;108;95m● \e[38;2;250;179;135m● \e[38;2;249;226;175m● \e[38;2;156;175;136m● \e[38;2;148;226;213m● \e[38;2;137;180;250m● %s●%s\n' "$p" "$r"
}
# com fastfetch instalado, mostra o mesmo cacto do zsh
if command -v fastfetch >/dev/null; then
  [[ $SHLVL -le 1 ]] && fastfetch
else
  [[ $SHLVL -le 1 ]] && __cozy_hello
fi
alias claudinho='__cozy_hello'
