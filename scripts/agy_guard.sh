#!/bin/sh
# PreToolUse di agy (matcher "*"): riusa pre_tool_guard.sh e traduce il suo exit 2 in {"decision":"deny"}.
# Uscita vuota = politica nativa invariata. Mai "allow": approverebbe in automatico saltando i prompt nativi.
# Exit != 0 o jq assente = fail-open in agy: il blocco passa solo dal JSON deny con exit 0.
# Scansiona ogni stringa degli argomenti, JSON annidato in stringa incluso (MCP lazy):
# copre run_command e i tool MCP che lanciano shell (run_checks, verify).
in=$(cat)
name=$(printf '%s' "$in" | /usr/bin/jq -r '.toolCall.name // empty' 2>/dev/null)
# Per il canary: `touch ~/.gemini/agy_guard.log` registra i nomi reali dei tool; rimuovi il file dopo.
[ -f "$HOME/.gemini/agy_guard.log" ] && printf '%s\n' "$name" >> "$HOME/.gemini/agy_guard.log"
case $name in
  # shortcut: tool senza shell (nomi del modello dai transcript + step type del binario); un nome nuovo viene scansionato
  # (falso positivo possibile, falso negativo no). send_command_input e shell_exec restano scansionati.
  read_file|write_file|edit_file|search_web|update_focus|update_steps|enter_plan_mode|exit_plan_mode|manage_task|\
  view_file|view_file_outline|view_code_item|view_content_chunk|grep_search|list_directory|find|code_action|file_change|\
  propose_code|read_url_content|read_browser_page|read_terminal|command_status|notify_user|task_boundary) exit 0 ;;
esac
why=$(printf '%s' "$in" | /usr/bin/jq '{tool_input:{command:([.toolCall.args|..|strings|(. as $s|try (fromjson|..|strings) catch $s)]|join("\n"))}}' 2>/dev/null \
  | "${GUARD:-$HOME/claude-environment/.claude/hooks/pre_tool_guard.sh}" 2>&1 >/dev/null) && exit 0
/usr/bin/jq -cn --arg r "$why" '{decision:"deny",reason:$r}'
