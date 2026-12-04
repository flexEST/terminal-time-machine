# Terminal Time Machine

Record a Bash setup session in SQLite, find the command that broke a project, and recover the workspace as it stood before that step.

## Quick start

Requires Bash and Python 3.12+ with SQLite on Linux. Clone this repository and put its directory on your PATH for the current shell.

```bash
git clone https://github.com/flexEST/terminal-time-machine.git
export PATH="$PWD/terminal-time-machine:$PATH"
mkdir demo && cd demo
ttm session
echo working > config
echo broken > config && false
exit
ttm timeline broken
```

The timeline columns are step ID, UTC time, session ID, exit code, starting directory, and command. Use the ID from your own timeline in place of 2 below.

```bash
ttm rollback 2 ../before-failure
cat ../before-failure/config
ttm replay 2 ../reproduction
```

Rollback extracts the pre-command snapshot to a new directory. Replay restores the same snapshot, shows the recorded command for confirmation, and runs it in Bash from the corresponding subdirectory. Commands retain your normal account permissions and can affect absolute paths, services, and external systems.

## Recording scope

Start in a small project directory. After each command returns to the prompt, the recorder saves a compressed workspace snapshot and the command's exit status. Disk usage and capture time grow with workspace size. Bash uses a dedicated interactive configuration. Commands that terminate the shell skip the prompt hook. Leave the history and prompt settings enabled during recording.

Snapshots cover regular files and directories under the starting directory, excluding Git metadata, links and special files. Recovery covers these workspace files. Installed system packages, running processes, shell variables, aliases and external state may need separate recovery. Replay starts a fresh Bash process for the selected command.

Command text and snapshot contents can contain secrets. The local database defaults to ~/.local/state/ttm/timeline.db. Set TTM_HOME to a private directory outside the recorded tree to choose another location. Terminal output and video are never captured.

## Development

Run `bash test.sh` from the checkout to exercise recording, search, failed commands, working-directory tracking, rollback, overwrite protection and replay. The test uses a temporary workspace and database.
