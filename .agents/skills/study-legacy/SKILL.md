---

## name: study-legacy
description: "Discover how a legacy codebase behaves around one topic and record it as a self-contained finding under `.agents/reference/legacy-docs/<legacy-repo>/<topic>.md`, compared against this repo's ADRs and reference docs. Use only when this repo and the legacy repo are both open in the same workspace and the user asks how the legacy code behaves, what it did around a topic, or how it differs from this repo."
argument-hint: "Ask how the legacy code behaves around a topic, optionally naming the legacy repo"

# Study Legacy

Learn how a legacy codebase behaves around one topic and record that behaviour as a finding that readers without access to the legacy code can rely on.

- **Target repo** — this repo, the one holding `.agents/`. Findings are written here.
- **Legacy repo** — the older codebase being studied. It is read-only.

## Precondition

The target repo and the legacy repo must both be open in the workspace (workspace roots or added directories you can read). If the legacy repo is not open, stop and tell the user this skill needs both repositories; do not answer from memory, from earlier findings alone, or from general knowledge.

Pick the legacy repo from the user's request. If they did not name one and exactly one other repo is open, use it. If several are open, ask which one.

Name it `<legacy-repo>`: the legacy repo's folder name in kebab-case. Reuse the existing folder name under `.agents/reference/legacy-docs/` if one already matches.

## Steps

1. **Pin the topic** from the question. Ask one question only if the scope is genuinely ambiguous.
2. **Check for an existing finding** in `.agents/reference/legacy-docs/<legacy-repo>/` on the same topic. Update it rather than creating a duplicate. If a neighbouring finding already covers part of the topic, link to it instead of repeating it.
3. **Read the legacy code** needed to answer. Trace behaviour: inputs, outputs, units, limits, timing, equations, state transitions, protocol and data formats, persistence, configuration defaults, and error handling. Differences between products, variants, builds, or customers are not important unless they are relevant to the question. Do not build, run, or execute anything from the legacy repo. If the legacy repo is bulky, use subagents to go through it and make a summary for you on the specific topic.
4. **Compare with the target repo.** Find the matching ADR or reference doc through [`routing.rule.md`](../../rules/routing.rule.md). If one exists, compare it with the finding logically. Do not edit the target repo's ADRs or reference docs; record the differences in the finding and report them in chat.
5. **Write or update** `.agents/reference/legacy-docs/<legacy-repo>/<topic>.md` (kebab-case) using the template below. Create the folders if they do not exist yet.
6. **Reply in chat** with a short answer, the differences from the target repo (if any), and a link to the finding.

## Finding template

```markdown
# <Topic>

> Describes legacy <Legacy repo> behaviour only. It is not necessarily the expected <target repo> behaviour; verify against <target repo> ADRs, requirements, and code before reusing it.

## Behaviour

## Limits and edge cases

## Differences from <target repo>

## Open questions
```

Replace `<Legacy repo>` and `<target repo>` with the repos' plain names. Leave any empty or irrelevant section empty rather than padding it.

## Rules

- **Self-contained.** Readers may have no access to the legacy repo. Never include legacy file names, paths, line numbers, links, module, class, function, struct, variable, or macro names, or build flags. Name concepts in plain words. Units and numeric constants are fine.
- **Describe, do not prescribe.** Describe what the legacy code does, not what the target repo should do.
- **Narrow writes.** Edit only the one finding. Do not touch legacy source, target-repo source, ADRs, other reference docs, or routing. If a finding reveals that a target-repo ADR or reference doc may be wrong or incomplete, say so in chat and let the user decide (for example through [`manifest-capture`](../manifest-capture/SKILL.md) or [`sanitise-ref`](../sanitise-ref/SKILL.md)).
- **Evidence only.** State only what the legacy code shows. Put guesses, unclear intent, and unreachable paths under **Open questions**.
- **No secrets.** Never copy credentials, keys, customer data, or personal data from the legacy repo into a finding.
- Follow [`terms.rule.md`](../../rules/terms.rule.md) for target-repo vocabulary, and do not hard-wrap Markdown prose.
