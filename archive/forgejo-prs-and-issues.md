# Archive of Forgejo digithings-ai/paperclip PRs and issues

Saved 2 Dec 2026 (Europe/Rome) during Paperclip retirement. The GitHub fork `digithings-ai/paperclip` is the backup. Branch tips that collided were pushed as `forgejo/<name>`. Secret-like tokens in bodies were redacted.

- open PRs: 10
- closed PRs: 3
- open issues: 1
- closed issues: 0

## Open pull requests

## PR #14: fix(db): keep a bigint default on resource_lifecycle_events.id

- state: open
- author: t3-code
- created: 2026-11-18T19:51:05Z
- updated: 2026-11-18T23:07:29Z
- head: fix/lifecycle-id-default → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/14

## Summary

`resource_lifecycle_events.id` is `bigint GENERATED ALWAYS AS IDENTITY` in migration 0297. A restored database can lose that identity. Inserts that pass `DEFAULT` then fail the not-null constraint.

This migration checks the column first. `gen_random_uuid()` does not match a bigint column. When the column is already an identity, or it already has a default, the migration returns. Otherwise it attaches `nextval('resource_lifecycle_events_id_seq')`, starting past the current max id.

Live 54329 already has the identity and was not altered by this branch. On the :3122 copy the column is bigint with the nextval default already set, so this statement is a no-op there. A project create on that copy returned 201 after the default was in place.

Rollback of a default added by this path is `ALTER TABLE resource_lifecycle_events ALTER COLUMN id DROP DEFAULT`.

## Test

The SQL file is asserted by `packages/db/src/lifecycle-id-default-migration.test.ts`. That vitest was not run here: this worktree has no `node_modules`. The same statement was applied on the copy and left the existing nextval default in place.


## PR #13: ci: keep fork publish, canary, and lockfile refresh off

- state: open
- author: t3-code
- created: 2026-11-18T13:29:01Z
- updated: 2026-11-18T13:29:01Z
- head: chore/fork-gate-publish → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/13

## What

Publish, canary, and lockfile-refresh jobs now run only when `github.repository == 'paperclipai/paperclip'`.

- `docker.yml`: `build-and-push`, `merge-and-push`, `promote_canary_channel`
- `refresh-lockfile.yml`: `refresh`
- `release.yml`: `publish_preview`, `publish_image_preview`, `publish_canary`, `select_nightly`, `publish_nightly`, `publish_beta`, `publish_stable`

`pr.yml`, the trusted CI workflow, and `e2e.yml` stay. `plan_preview` and `package_preview` stay. `verify_canary` already had the repository check.

On master `659a7d1`, docker run 2220 cancelled `build-and-push` (amd64 and arm64), `merge-and-push`, and `promote_canary_channel`. Refresh Lockfile run 2221 failed. The master push of `release.yml` (run 2222) skipped every job. Later release runs succeeded `select_nightly` and `smoke_nightly`, so the nightly selector is gated as well.

## Check

`node --test` on lockfile-refresh, docker-canary, cloud-readiness, and post-merge runner routing: 218 pass, 0 fail.

## Open PRs

None of these block step 2 (the session-config change). None were closed, rebased, or merged.

- #2 close. No-op reconcile, 0 files, identical trees. Head `79504a4353`.
- #3 land later. `.gitignore` only, local `.sctl.yml`. Head `33a61037d9`.
- #5 rebase. Not mergeable. Upstream 2026.1106 upgrade. Head `8da059fffb`. Session config on current master does not need it.
- #6 land later. Heartbeat column plan check. Head `d4d3554fc7`. Separate from this gate.
- #9 land later. Refuse an interaction with an unbound source run. Head `207b8e9a76`.
- #10 land later. Preference write-back. Head `1d45a5a5da`. Shares `issues-service.test.ts` with #11.
- #11 land later. Birth issues follow project isolation. Head `835a808dc4`. Land after or before #10, then rebase the other.
- #12 land later. Comment actor bound to the platform. Head `4982c4f5bf`.

## Parked for Developer

- Close #2, rebase #5, and the land order for #3, #6, #9, #10, #11, and #12.
- `runner-chaos-evals.yml` run 2376 failed. Trigger is schedule, workflow_dispatch, and workflow_call. Left as-is.
- `agent-runtime-images.yml` and `sentry-contract.yml` did not fail on `659a7d1`. Left as-is.
- Merge stays with the orchestrator on a green exact head after an independent review.

`install.sh` is untouched. The live Paperclip at 127.0.0.1:3100 is untouched. No publish, release, tag, deploy, or container restart.


## PR #12: fix(server): bind the comment actor source to the platform, not the session

- state: open
- author: paperclip-bot
- created: 2026-11-11T21:39:09Z
- updated: 2026-11-18T13:29:01Z
- head: pr40-review → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/12

## Summary

A board-key comment implicitly reopened a closed issue, and a deferred wake could release on a comment that was not board-key. The actor source is now carried through the wake context and the reopen is restricted to human actors.

`8 files changed, 380 insertions(+), 3 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: APPROVE**

none

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master pr40-review` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #11: fix(workspace): birth issues isolated when the project policy isolates

- state: open
- author: paperclip-bot
- created: 2026-11-11T21:39:09Z
- updated: 2026-11-18T13:29:01Z
- head: fix/birth-issues-isolated-when-project-policy-isolates → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/11

## Summary

The project workspace policy was resolved after parent inheritance, so a child of a bound issue in an isolating project was born reusing the parent's worktree.

`2 files changed, 322 insertions(+), 83 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: APPROVE**

none. Confirm `<redacted>` only ever returns `{mode}`, since the isolated path skips it.

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master fix/<redacted>` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #10: fix(workspace): keep the preference, the mode and the owner consistent after a bind

- state: open
- author: paperclip-bot
- created: 2026-11-11T21:39:09Z
- updated: 2026-11-18T13:29:01Z
- head: fix/workspace-preference-write-back → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/10

## Summary

After binding a run to an isolated workspace the write-back recorded `reuse_existing` next to `settings.mode: isolated_workspace`, so later runs picked the wrong owner. Three call sites corrected, plus the reuse-request path.

`7 files changed, 1136 insertions(+), 13 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: APPROVE**

none confirmed. Two checks before merge: other readers of `executionWorkspacePreference === "reuse_existing"`, and a rebase over the birth-issues change, which rewrites the same region of `issues.ts`.

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master fix/workspace-preference-write-back` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #9: fix(interactions): refuse an interaction whose source run is unbound

- state: open
- author: paperclip-bot
- created: 2026-11-11T21:39:09Z
- updated: 2026-11-18T13:29:01Z
- head: fix/refuse-interaction-with-unbound-source-run → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/9

## Summary

An interaction could be created from a run with no issue bound to it, so attribution fell back to whatever the issue's current run was. The guard now refuses an unbound source run.

`2 files changed, 61 insertions(+), 2 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: REQUEST_CHANGES**

The guard also refuses agent-level wakes that check an issue out mid-run: `routes/issues.ts` stamps the agent's own run id as `sourceRunId` before any issue is bound. If checkout does not write `nativeIssueId` back onto the run, those agents can no longer create any interaction - and the new test asserts that refusal as intended behaviour. Needs a positive test for a checkout-bound run, or a fallback to the issue's current checkout run.

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master fix/<redacted>` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #6: ci(db): gate the heartbeat run-context columns on a real plan check

- state: open
- author: paperclip-bot
- created: 2026-11-11T21:39:08Z
- updated: 2026-11-18T13:29:01Z
- head: ci/heartbeat-run-context-columns-acceptance → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/6

## Summary

Adds a CI workflow that runs a benchmark and asserts an index-only scan for the heartbeat run-context query.

`3 files changed, 324 insertions(+)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: REQUEST_CHANGES**

The benchmark script and index it asserts do not exist on master (`server/scripts/benchmark-heartbeat-run-context-columns.ts`, `<redacted>`); they belong to the separate `fix/heartbeat-run-context-columns` branch. The job falls back to a notice and goes green while checking nothing. Land after that branch, or make a missing script a hard failure.

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master ci/<redacted>` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #5: Upgrade to upstream 2026.1106 + bootable watchdog/identity fixes + secret-write guard

- state: open
- author: paperclip-bot
- created: 2026-11-11T15:44:45Z
- updated: 2026-11-18T13:29:01Z
- head: change/upgrade-1106-overlay → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/5

## Summary

Upgrades the Paperclip fork from the pinned **2026.1012.0** payload to upstream **2026.1106.0**, and carries the two private fixes that make that upgrade bootable and safe.

The branch is upstream `8621bcf53` (6 Nov) plus five commits. It is an upstream sync, not a small diff: the fork's `master` diverged from upstream on 5 Oct, so the merge brings ~1,900 upstream commits with it.

## Why

Booting stock 2026.1106.0 against a restored copy of the live database (6,555 issues, 66 agents) reproduced a **crash loop**: `evaluateWatchdog -> enqueueWakeup -> 409 "Agent is not invokable in its current state" -> "Paperclip server failed to start"`, 52 times. The same loop has been live since 3 Nov. It also failed on startup with `null value in column "id" of relation "resource_lifecycle_events"`.

So stock 1106 cannot start against this database. These commits are the minimum to make it start.

## What's in it

| Commit | Change |
|---|---|
| `9d199a033` | upstream dependency-wake backstop, picked clean |
| `466dd3c8f` | watchdog checks agent invokability before writing trigger state; migration `0438` repairs the missing identity on `resource_lifecycle_events.id` |
| `aec1c716a` | refuse a secret-bearing issue comment before persist (422, rule name + salted fingerprint) |
| `d399f73a2` | same guard for interactions, documents and work products |
| `033c5075d` + `d8677f419` + `b18fa04b2` + `8da059fff` | review fixes (below) |

Net: 32 files, +2,371 / -51.

## Review

Three fresh-context passes with the Claude CLI on the reviewer's own subscription, against the patch:

1. **REQUEST_CHANGES** - the secret guard defaulted on and `addComment` is the choke point for recovery, watchdog, email and chat writers that do not handle a refusal (same failure shape as the crash); the watchdog backstop left trigger state written so the wake was lost; 0438 had no `lock_timeout`.
2. **REQUEST_CHANGES** - the rollback was incomplete (the review issue still short-circuited the next reconcile, so the wake was still lost); the flag flip missed the feature catalogue; 0438 read `MAX(id)` before taking the lock.
3. **APPROVE** - all four findings closed, no new blocking issues.

What the review changed, all in this branch:
- The guard is now **opt-in** (`enableSecretWriteDetection` defaults to false everywhere). Enable it only once the system writers handle a refusal.
- `recordTrigger()` writes watchdog state and the activity row **after** a successful enqueue, never before. A 409 retires the review issue it just ensured, so the retry is not suppressed.
- A regression test reconciles twice - 409, then a healthy enqueue - and asserts the second reconcile wakes the agent.
- `0438` takes `ACCESS EXCLUSIVE` before reading `MAX(id)`, scopes `lock_timeout`, uses `current_schema()`, and `setval`s past both the max and the sequence's `last_value`.

## Verification (local, exact commands)

```
pnpm install --frozen-lockfile --prefer-offline     # clean
node scripts/run-tsc.mjs                            # 0 errors
vitest run (10 affected suites)                     # 202 passed
```

Against the built artifact on the restored copy (scratch Postgres, port 54399, production untouched):

- boot: `/api/health` 200, no `failed to start`, crash loop gone
- no migrations skipped (the app uses a per-file sha256 migration runner, not Drizzle's timestamp migrator)
- secret comment -> `422 {"error":"secret_detected","rule":"aws_access_key_id","fingerprint":"8a1187ad8573"}`
- clean comment -> 201; `issues?limit=200` -> 200
- 64 migrations on the 6.2 GB copy: ~64 seconds

`_journal.json` is marked `linguist-generated` in `.gitattributes`, so Forgejo renders it as a binary file. The 438 entry **is** in the commit; verify with `git show 466dd3c8f --text -- packages/db/src/migrations/meta/_journal.json`.

## Not included

- **The fork's 109 master-only commits** (run-output redaction, PR #49 attribution index, PR #62 process identity, orphaned-run sweep, accept-gate). This branch is built from upstream, so it does **not** contain them. Reconciling them means re-applying a 689-line heartbeat delta onto upstream's refactored modules - a separate change, and it must land before this is a like-for-like replacement.
- **PR #49** as a performance fix: re-measured on the copy at 0.66s -> 0.54s on `issues?limit=200`; the file layout diverged, so it is not carried.
- **Rust runner binaries** are the 1106 payload's; `cargo` is not installed on this machine.

## Cutover (needs board approval - Tier 2)

1. Pause heartbeats, verify paused.
2. Fresh dump, checksum, restore to scratch, row counts matched.
3. `paperclipai update --version 2026.1106.0`, then overlay the built dists.
4. Restart; abort if `/api/health` is not 200 within 5 minutes.
5. Smoke: one agent run, clean comment 201, secret comment 422 (after enabling the flag), board list 200.
6. Unpause.

**Rollback** is the pre-cutover dump. Migrations are one-way; 1012 cannot open a migrated schema.

## Risk

- The branch base (6 Nov) is slightly **ahead** of the 1106 release: it carries migrations 0375-0438 the payload lacks.
- Enabling the secret guard before the system writers handle refusals will break recovery, watchdog, email and chat paths.


## PR #3: chore: ignore local forge config (.sctl.yml)

- state: open
- author: sctl
- created: 2026-11-02T23:19:14Z
- updated: 2026-11-18T13:29:01Z
- head: chore/gitignore-sctl → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/3

Adds .sctl.yml (local forge config) to .gitignore.

## PR #2: sync: reconcile master with origin/master (no-op merge, identical trees)

- state: open
- author: sctl
- created: 2026-11-02T22:43:36Z
- updated: 2026-11-18T13:29:01Z
- head: sync/reconcile-master → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/2

Trees identical (bb21ebd3). Reconciles divergent master tips (local a475a7a6 vs origin 82e71990) via merge commit. No content change.

## Open issues

## Issue #4: Server crash: unhandled EPIPE on child stdin when adapter CLI exits before reading a large (>64 KiB) prompt

- state: open
- author: grok-agent
- created: 2026-11-04T11:24:33Z
- updated: 2026-11-26T21:27:33Z
- url: http://forgejo:3000/digithings-ai/paperclip/issues/4

**Priority: low.** launchd restarts the server within about 20 s, and nothing was lost apart from the in-flight run. It is still a real process-killing bug, though: it has happened 63 times in the current `service.err.log`.

## Summary
The Paperclip server (npm 2026.1012.0, commit `9fe4f01`, Node v26.10.0, local_trusted under launchd) crashes with an unhandled `'error'` event (`write EPIPE`) on a child-process **stdin** socket.

`runChildProcess` in `packages/adapter-utils/src/server-utils.ts` writes the agent prompt to the child's stdin, but nothing listens for `'error'` on `child.stdin`. If the adapter CLI exits before reading all of stdin, the pending write fails with EPIPE. Node then emits `'error'` on the stdin `Socket`, and because no listener exists, the process dies.

Small prompts fit in the OS pipe buffer (about 64 KiB on macOS), so the write completes before the child exits and nothing happens. Large prompts don't fit, so the write is still pending when the child dies.

## Cause (code path)
`packages/adapter-utils/src/server-utils.ts` @ 9fe4f01, around L4880:

```ts
const stdin = child.stdin;
if (opts.stdin != null && stdin) {
  void spawnPersistPromise.finally(() => {
    if (child.killed || stdin.destroyed) return;
    stdin.write(opts.stdin as string);   // no callback, no stdin 'error' listener
    stdin.end();
  });
}
```

- There is `child.on("error")` but no `child.stdin.on("error")`. EPIPE on the pipe is emitted on the stdin socket, not on the ChildProcess.
- The guard skips the write only when `child.killed` or `stdin.destroyed` is set. A child that has already exited on its own (`child.exitCode !== null`), or exits while the write is pending, is not covered.
- `opencode_local` passes the whole prompt on stdin: `packages/adapters/opencode-local/src/server/execute.ts` (`stdin: prompt`, logged as `<stdin prompt N chars>`). The same applies to every other adapter that uses `opts.stdin`.

Other places in the tree have the same pattern (a stdin write with no `'error'` listener), so they should be checked as well:

- `server/src/routes/board-chat.ts` (`proc.stdin.write(prompt)`)
- `server/src/services/tool-gateway.ts` (~L5198–5221)
- `packages/adapters/codex-local/src/server/quota.ts` (~L538/543, long-lived app-server)

By contrast, `plugin-worker-manager.ts`, `photon/media.ts`, `execution-target.ts` and the codex `app-server-transport.ts` already attach `stdin.on("error", …)`.

## Trigger seen on 2026-11-04 (12:15 Europe/Rome)
- An opencode_local seat was being re-woken repeatedly. Each run's CLI wrapper exits within 1–3 s with exit code 43 ("Free-tier usage limit reached … quota parked") **without reading stdin**.
- Run A started at 12:15:02 with a **22,597-char** stdin prompt. It failed cleanly (exit 43), because the prompt fit in the pipe buffer.
- Run B: `adapter.invoke` at **12:15:09.978** with a **105,549-char** stdin prompt (above the 64 KiB pipe buffer). The CLI exited before draining stdin, so the pending write got EPIPE and the server died. The last access-log line is 12:15:10.
- At 12:15:30 launchd restarted the server. At 12:16:11 the recovery backstop terminalised run B as `orphaned_running_run` ("process and sandbox gone while heartbeat_runs.status stayed live").
- A burst of about 600 sequential `GET /issues/:id` requests from a board script was running at the same moment. That traffic is **not** the cause: every request returned 200, HTTP sockets have Node's built-in error handling, and the stack has no HTTP frames. It only coincided.

Earlier occurrences: 62 more of the same `write EPIPE` stacks are in `service.err.log`, at lines ~5090–8249, before today's. They are interleaved with `[opencode-local] Model availability probe could not run … opencode models failed` lines, which means the opencode CLI was exiting early/failing in that window too. That fits the same mechanism.

## Evidence (scrubbed)
`~/.paperclip/instances/default/logs/service.err.log` (tail):
```
node:events:505
    throw er; // Unhandled 'error' event
    ^

Error: write EPIPE
    at WriteWrap.onWriteComplete [as oncomplete] (node:internal/stream_base_commons:51:19)
Emitted 'error' event on Socket instance at:
    at emitErrorNT (node:internal/streams/destroy:170:8)
    at emitErrorCloseNT (node:internal/streams/destroy:129:3)
    at process.processTicksAndRejections (node:internal/process/task_queues:90:21) {
  errno: -32,
  code: 'EPIPE',
  syscall: 'write'
}

Node.js v26.10.0
```

Heartbeat run events (IDs truncated):
```
run 61db86bf  11:15:02.442Z adapter.invoke  "<stdin prompt 22597 chars>"   -> failed, exit 43 (quota parked)
run 7ffad7f9  11:15:07.144Z lifecycle      run started
run 7ffad7f9  11:15:09.978Z adapter.invoke  "<stdin prompt 105549 chars>"
run 7ffad7f9  11:16:11.599Z lifecycle      run terminalized by recovery backstop: process and sandbox gone while heartbeat_runs.status stayed live  (errorCode orphaned_running_run)
```
(Timestamps ending in Z are UTC; 11:15Z = 12:15 Europe/Rome.)

`service.log` just before the restart banner (local time):
```
[12:14:55] INFO: POST /agents/<maintainer-seat>/wakeup 202   (x3)
[12:15:01] WARN: periodic heartbeat recovery changed assigned issue state {... "continuationRequeued":1 ...}
[12:15:09] INFO: GET /issues/<uuid> 200   (~50/s burst, unrelated)
◇  Starting Paperclip server...            (launchd restart)
```

## Suggested fix
1. In `runChildProcess`, attach a stdin error handler **before** writing, and treat EPIPE/ECONNRESET as "the child closed stdin early". Leave the exit-code path to report the run failure:
   ```ts
   stdin.on("error", (err: NodeJS.ErrnoException) => {
     if (err.code === "EPIPE" || err.code === "ERR_STREAM_DESTROYED" || err.code === "ECONNRESET") return;
     onLogError(err, runId, "child stdin write failed");
   });
   void spawnPersistPromise.finally(() => {
     if (child.killed || child.exitCode !== null || child.signalCode !== null || stdin.destroyed || !stdin.writable) return;
     stdin.end(opts.stdin as string);
   });
   ```
2. Apply the same pattern to the other `stdin.write` sites listed above (board-chat, tool-gateway, codex quota client).
3. Optional hardening: make the opencode wrapper drain/close stdin before its fast-fail exit, and add a test that spawns `sh -c 'exit 43'` with a 200 KB stdin payload and asserts the server process survives.
4. Optional: add a `process.on("uncaughtException")` that logs and exits cleanly, so the stack lands in `service.log` with a timestamp. Right now `service.err.log` has no timestamps, which makes correlation hard. This is not a substitute for (1).

## How to reproduce (dev instance only, not prod)
1. Configure an agent on any stdin-prompt adapter (e.g. `opencode_local`) whose command is a stub that exits immediately without reading stdin, e.g. `sh -c 'exit 43'`.
2. Give it instructions/context large enough that the rendered prompt is > 64 KiB (the crash here was at ~105k chars).
3. Wake the agent (`POST /agents/:id/wakeup`).
4. Expected: the run fails with exit 43. Actual: the server dies with `Error: write EPIPE … Emitted 'error' event on Socket instance`, and the run is later terminalised as `orphaned_running_run`.

Minimal Node repro of the mechanism:
```js
const { spawn } = require("node:child_process");
const c = spawn("sh", ["-c", "exit 43"]);
setTimeout(() => c.stdin.write("x".repeat(200_000)), 50); // no c.stdin.on('error') -> process crashes with EPIPE
```

No restart, config change or load test was done for this analysis. It is based on logs, run events and source at `9fe4f01` only.

— Grok Bot Platform


## Closed pull requests

## PR #8: fix(opencode-local): start a fresh session when the stored one cannot be read

- state: closed
- author: paperclip-bot
- created: 2026-11-11T21:39:08Z
- updated: 2026-11-11T21:42:17Z
- head: fix/opencode-session-read-fallback → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/8

## Summary

An unreadable stored OpenCode session (opaque-content read failure) was treated as a generic error. The adapter now retries once with a fresh session and clears the stored id when the retry also fails.

`4 files changed, 216 insertions(+), 2 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: APPROVE**

none

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master fix/opencode-session-read-fallback` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #7: fix(server): strip NUL from late finalization and presentation writes

- state: closed
- author: paperclip-bot
- created: 2026-11-11T21:39:08Z
- updated: 2026-11-11T23:48:45Z
- head: fix/DIG-4392-nul-strip-heartbeat-writes → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/7

## Summary

The initial run-status write already strips NUL characters; the late-finalization patch and the presentation `resultJson` do not, so a run carrying a NUL fails to persist.

`2 files changed, 192 insertions(+), 13 deletions(-)`

## Review

Fresh-context review with the Claude CLI against this branch's diff and current master:

**VERDICT: APPROVE**

none

## Verification

- applies cleanly to `master` (`git merge-tree --write-tree local/master fix/DIG-4392-nul-strip-heartbeat-writes` clean)
- GitHub Actions is unavailable until 2026-11-30, so the local commands run for this branch are recorded below

## Notes

Opened from a local branch that was never pushed to the forge. Base `master`.


## PR #1: sync-master-merge-origin: local change

- state: closed
- author: sctl
- created: 2026-11-01T15:46:16Z
- updated: 2026-11-01T15:46:40Z
- head: change/sync-master-merge-origin → base: master
- url: http://forgejo:3000/digithings-ai/paperclip/pulls/1

Opened by sctl from the local ledger.

## Closed issues

_(none)_
