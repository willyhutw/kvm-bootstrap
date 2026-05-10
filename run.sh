#!/bin/bash

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.env"

TASKS=(install network kvm-network images scripts)

usage() {
  echo "Usage: $0 [--task <$(IFS='|'; echo "${TASKS[*]}")>]"
  echo "  (no --task) runs all tasks in order"
  exit 1
}

run_task() {
  local task="$1"
  local task_script="${SCRIPT_DIR}/tasks/${task}.sh"

  if [[ ! -f "$task_script" ]]; then
    echo "!!! Task script '${task_script}' not found !!!"
    exit 1
  fi

  echo "### Running task: ${task} ###"
  bash "$task_script"
  echo "### Task '${task}' completed ###"
  echo
}

TASK=""

while [[ $# -gt 0 ]]; do
  case "$1" in
  --task)
    TASK="$2"
    shift 2
    ;;
  -h | --help)
    usage
    ;;
  *)
    echo "Unknown argument: $1"
    usage
    ;;
  esac
done

if [[ -n "$TASK" ]]; then
  valid=false
  for t in "${TASKS[@]}"; do
    [[ "$t" == "$TASK" ]] && valid=true && break
  done
  if [[ "$valid" == false ]]; then
    echo "Unknown task: $TASK"
    usage
  fi
  run_task "$TASK"
else
  for task in "${TASKS[@]}"; do
    run_task "$task"
  done
fi
