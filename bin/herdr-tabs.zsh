# Helpers for herdr-session and herdr-session-done, sourced, not run.
# A project workspace's "Feature work" tab has a claude pane (no label), a
# "review" pane and a "shell" pane; these find them and point them at a folder.

# Sets FEATURE_TAB, AGENT_PANE (claude), REVIEW_PANE and SHELL_PANE for the project whose
# main checkout is $1: the "Feature work" tab of the workspace labelled with the
# project's name, else of the current workspace.
feature_tab() {
  local repo=$1 workspace panes
  workspace=$(herdr workspace list | jq -r --arg l "${repo:t}" \
    'first(.result.workspaces[] | select(.label == $l) | .workspace_id) // empty')
  workspace=${workspace:-$HERDR_WORKSPACE_ID}
  FEATURE_TAB=$(herdr tab list --workspace "$workspace" | jq -r \
    'first(.result.tabs[] | select(.label == "Feature work") | .tab_id) // empty')
  if [[ -z $FEATURE_TAB ]]; then
    echo "No \"Feature work\" tab in workspace $workspace."
    exit 1
  fi
  panes=$(herdr pane list --workspace "$workspace" | jq -c --arg t "$FEATURE_TAB" \
    '[.result.panes[] | select(.tab_id == $t)]')
  AGENT_PANE=$(jq -r 'first(.[] | select(.label == null) | .pane_id) // empty' <<< $panes)
  REVIEW_PANE=$(jq -r 'first(.[] | select(.label == "review") | .pane_id) // empty' <<< $panes)
  SHELL_PANE=$(jq -r 'first(.[] | select(.label == "shell") | .pane_id) // empty' <<< $panes)
}

# Whether pane $1 sits at a shell prompt, with nothing running in it.
pane_at_prompt() {
  local procs
  procs=$(herdr pane process-info --pane "$1" | jq -r '[.result.process_info.foreground_processes[].name] | join(",")')
  [[ $procs == (zsh|bash|sh) ]]
}

# Restarts the review in folder $1 against base $2, and moves the shell there.
# The shell only moves when it's idle, or when it's the pane running this (the
# cd then runs once this script exits).
point_tab_at() {
  local dir=$1 base=$2
  if [[ -n $REVIEW_PANE ]]; then
    pane_at_prompt "$REVIEW_PANE" || { herdr pane send-keys "$REVIEW_PANE" ctrl+c >/dev/null; sleep 0.5 }
    pane_at_prompt "$REVIEW_PANE" || { herdr pane send-keys "$REVIEW_PANE" ctrl+c >/dev/null; sleep 0.5 }
    herdr pane run "$REVIEW_PANE" "cd ${(q)dir} && \$HOME/.bin/herdr-review $base" >/dev/null
  fi
  if [[ -n $SHELL_PANE ]]; then
    if [[ $SHELL_PANE == ${HERDR_PANE_ID:-} ]] || pane_at_prompt "$SHELL_PANE"; then
      herdr pane run "$SHELL_PANE" "cd ${(q)dir}" >/dev/null
    else
      echo "The Feature work shell ($SHELL_PANE) is busy, so it stays where it is: cd $dir yourself."
    fi
  fi
}
