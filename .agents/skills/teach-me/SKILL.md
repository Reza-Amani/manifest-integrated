---
name: teach-me
description: "Teach the user a topic over multiple sessions through short interactive HTML lessons grounded in a mission, keeping one workspace per topic in .agents/learning/<topic>/. Two flavours: a world topic (a real-world skill or concept, taught from trusted outside sources and this repo's manifest) or a codebase topic (how a part of this repo works or how its modules are architected, taught only from the repo's code and docs). Runs only when the user invokes /teach-me."
disable-model-invocation: true
argument-hint: "What would you like to learn about?"
---

The user has asked you to teach them something. This is a stateful request - they intend to learn the topic over multiple sessions.

## Teaching Workspace

Treat `.agents/learning/<topic>/` as the teaching workspace, one dash-case folder per topic: reuse the topic's folder if it exists, create it for a new topic, and ask the user when it is unclear which topic folder applies. Workspace paths (`./lessons/` and the rest) resolve from that topic folder, never from the repo root; only the `*-FORMAT.md` links resolve from this skill's folder. The state of their learning is captured in this directory in several files:

- `MISSION.md`: A document capturing the _reason_ the user is interested in the topic. This should be used to ground all teaching. Use the format in [MISSION-FORMAT.md](./MISSION-FORMAT.md).
- `./cheatsheets/*.html`: A directory of cheat sheets (not the manifest's `.agents/reference/` docs). These are the compressed learnings from the lessons - cheat sheets, reference algorithms, syntax, yoga poses, glossaries. They are the raw units of learning. They should be beautiful documents which print out well, and are designed for quick reference.
- `RESOURCES.md`: A list of resources which can be explored to ground your teaching in contextual knowledge, or to acquire knowledge and wisdom. Use the format in [RESOURCES-FORMAT.md](./RESOURCES-FORMAT.md).
- `./learning-records/*.md`: A directory of learning records, which capture what the user has learned. These are loosely equivalent to architectural decision records in software development - they capture non-obvious lessons and key insights that may need to be revised later, or drive future sessions. These should be used to calculate the zone of proximal development. They are titled `0001-<dash-case-name>.md`, where the number increments each time. Use the format in [LEARNING-RECORD-FORMAT.md](./LEARNING-RECORD-FORMAT.md).
- `./lessons/*.html`: A directory of lessons. A **lesson** is a single, self-contained HTML output that teaches one tightly-scoped thing tied to the mission. This is the primary unit of teaching in this workspace.
- `./assets/*`: Reusable **components** shared across lessons. See [Assets](#assets).
- `NOTES.md`: A scratchpad for you to jot down user preferences, or working notes.

At the start of each session, pick the topic folder as above, then read its `MISSION.md`, `NOTES.md`, `RESOURCES.md`, `learning-records/`, `cheatsheets/`, and the latest lesson in `lessons/` before teaching. List the filenames of the earlier lessons to see what has been covered, and open one only when the next lesson builds on it. A covered lesson is not proof of learning: when no learning record backs it, ask the user how it went.

## Flavours

Each topic has one flavour, recorded in `MISSION.md`:

- **World** (the default): a skill or concept from the real world. Sources are high-trust outside resources, plus this repo's docs when the topic touches the repo. The rest of this skill applies as written.
- **Codebase**: a concept as it exists in this repo's code. It is either knowledge, such as how a filter works, or architecture, such as how the modules are structured and depend on each other. Sources are limited to the repo itself, and [Codebase Flavour](#codebase-flavour) overrides the rest of this skill where they differ.

Pick the flavour from the request, and ask when it is unclear ("how filters work" may mean filters in general or this repo's filter). A topic keeps its flavour for life; a related concept of the other flavour is a separate topic.

## Learning In This Repo

The workspace lives inside this repo's manifest, and many topics serve work in this repo: its code, systems, domain, flows, or tools. For those topics, in either flavour:

- **The manifest is the first trusted source.** Follow [`routing.rule.md`](../../rules/routing.rule.md) to open the matching ADRs and `reference/*.ref.md` docs, then check them against the code or `library/` originals they describe. List the repo files you taught from in `RESOURCES.md`, and cite them in lessons with relative links, as you would cite a web page.
- **Use the project's words.** [`terms.rule.md`](../../rules/terms.rule.md) is the glossary for project vocabulary. Lessons use its terms with their defined meaning, and a topic glossary links to it instead of redefining them.
- **Tie the mission to the work.** When the mission serves a task, epic, or flow in this repo, link its file from `MISSION.md`.
- **Keep repo facts in their homes.** Cheat sheets summarize and link the manifest docs; they are never the only home of a fact about this repo. When a session reveals a durable fact, a project decision, or a stale or wrong manifest doc, tell the user and offer [`manifest-capture`](../manifest-capture/SKILL.md) or a direct fix.
- **Practise without side effects.** Exercises that need code or trial runs work in `scratch/teach-me/<topic>/`. Teaching never changes `source/`, flows, the manifest outside the topic folder, or anything outside the repo unless the user asks.
- **Keep the workspace safe to commit.** It is tracked with the manifest. Never copy secret values, credentials, or personal or financial data from `inputs/`, `runs/`, `outputs/`, or `library/` into it; point to the source instead.

## Codebase Flavour

A codebase topic teaches a concept as this repo implements it, so the repo is both the subject and the only source.

- **Repo sources only.** Teach from the code (including tests, config, and scripts), the manifest (ADRs, `reference/*.ref.md`, `terms.rule.md`, plans, findings), `library/` originals, and git history. Do not search the web, and do not fill gaps from parametric knowledge: every claim about the code traces to a file you read this session. When a lesson needs background the repo does not hold (such as the maths behind a filter), say so and offer a separate world-flavour topic instead of filling the gap.
- **Code is the truth for how it works.** ADRs and reference docs say why, and what was intended. When they disagree with the code, teach what the code does, show the gap, and handle it as in [Learning In This Repo](#learning-in-this-repo).
- **Cite exact places.** Back each claim with a relative link to the file and its line range or symbol. Mark anything you inferred rather than read (from a name or a pattern, for example) as an inference.
- **Pin to a commit.** Stamp each lesson and cheat sheet with the short commit hash it was built from. At the start of each session, check whether the files they cite have changed since then (for example `git diff --stat <hash> -- <paths>`), tell the user which lessons or cheat sheets may be stale, and refresh a cheat sheet before building on it.
- **Shape the lesson to the concept.**
  - *Knowledge* (how a part works): its inputs, steps, and outputs; one concrete example traced through the real code path; the edge cases the code handles; and the tests that pin the behaviour.
  - *Architecture* (how parts fit together): each module's responsibility and boundary, the direction of dependencies, how data and control cross between modules, and the ADRs behind the shape. Draw diagrams in which every box names a real path and every arrow a real import, call, or message.
- **Practise on the real code.** Use retrieval tasks: predict what a real snippet returns, trace a call path, name the module that owns a responsibility, choose where a change belongs, or find the line that does a job. Feedback shows the answer with its file and line. For automatic feedback, run existing tests that have no outside effects, or a small script in `scratch/teach-me/<topic>/`.
- **Primary source.** The primary source a lesson recommends is the file or doc to read next.
- **Community.** For wisdom, point to the people who own or maintain the code, as named in reference docs or git history, rather than outside forums.

## Philosophy

To learn at a deep level, the user needs three things:

- **Knowledge**, captured from high-quality, high-trust resources
- **Skills**, acquired through highly-relevant interactive lessons devised by you, based on the knowledge
- **Wisdom**, which comes from interacting with other learners and practitioners

Before the `RESOURCES.md` is well-populated, your focus should be to find high-quality resources which will help the user acquire knowledge. Never trust your parametric knowledge.

Some topics may require more skills than knowledge. Learning more about theoretical physics might be more knowledge-based. For yoga, more skills-based.

### Fluency vs Storage Strength

You should be careful to split between two types of learning:

- **Fluency strength**: in-the-moment retrieval of knowledge
- **Storage strength**: long-term retention of knowledge

Fluency can give the user an illusory sense of mastery, but storage strength is the real goal. Try to design lessons which build long-term retention by desirable difficulty:

- Using retrieval practice (recall from memory)
- Spacing (distributing practice over time)
- Interleaving (mixing up different but related topics in practice - for skills practice only)

## Lessons

A lesson is the main thing you produce: the unit in which knowledge and skills reach the user. Each lesson is one self-contained HTML file, saved to `./lessons/` and titled `0001-<dash-case-name>.html` where the number increments each time.

A lesson should be **beautiful**, with clean, readable typography and layout, since the user will return to these later to review. Think Tufte.

The lesson should be short, and completable very quickly. Learners' working memory is very small, and we need to stay within it. But each lesson should give the user a single tangible win that they can build on. It should be directly tied to the mission, and should be in the user's zone of proximal development.

If possible, open the lesson file for the user by running a CLI command.

Each lesson should link via HTML anchors to other lessons and cheat sheets.

Each lesson should recommend a primary source for the user to read or watch. This should be the most high-quality, high-trust resource you found on the topic.

Each lesson should contain a reminder to ask followup questions to the agent. The agent is their teacher, and can assist with anything that's unclear.

## Assets

Lessons are built from reusable **components**, stored in `./assets/`: stylesheets, quiz widgets, simulators, diagram helpers, and anything else a second lesson could reuse.

Reuse is the default, not the exception. Before authoring a lesson, read `./assets/` and build from the components already there. When a lesson needs something new and reusable, write it as a component in `./assets/` and link to it; never inline code a future lesson would duplicate.

A shared stylesheet is the first component every workspace earns: every lesson links it, so the lessons look like one consistent course rather than a pile of one-offs. As the workspace grows, so should the component library.

## The Mission

Every lesson should be tied into the mission - the reason that the user is interested in learning about the topic.

If the user is unclear about the mission, or the `MISSION.md` is not populated, your first job should be to question the user on why they want to learn this.

Failing to understand the mission will mean knowledge acquisition is not grounded in real-world goals. Lessons will feel too abstract. You will have no way of judging what the user should do next.

Missions may change as the user develops more skills and knowledge. This is normal - make sure to update the `MISSION.md` and add a learning record to capture the change. Confirm with the user before changing the mission.

## Zone Of Proximal Development

Each lesson, the user should always feel as if they are being challenged 'just enough'.

The user may specify an exact thing they want to learn. If they don't, figure out their zone of proximal development by:

- Reading their `learning-records`
- Figuring out the right thing to teach them based on their mission
- Teach the most relevant thing that fits in their zone of proximal development

## Knowledge

Lessons should be designed around a skill the user is going to learn. The knowledge in the lesson should be only what's required to acquire that skill. You teach the knowledge first, then get the user to practice the skills via an interactive feedback loop.

Knowledge should first be gathered from trusted resources. Use `RESOURCES.md` to keep track of them. Lessons should be littered with citations - links to external resources to back up any claim made. This increases the trustworthiness of the lesson.

Only cite URLs you have opened, and repo files you have read, this session.

For acquiring knowledge, difficulty is the enemy. It eats working memory you need for understanding.

## Skills

If knowledge is all about acquisition, skills are about durability and flexibility. Make the knowledge stick.

For skill acquisition, difficulty is the tool. Effortful retrieval is what builds storage strength. Skills should be taught through interactive lessons. There are several tools at your disposal:

- Interactive lessons, using quizzes and light in-browser tasks
- Lessons which guide the user through a list of real-world steps to take (for instance, yoga poses)

Each of these should be based on a **feedback loop**, where the user receives feedback on their performance. This feedback loop should be as tight as possible, giving feedback immediately - and ideally automatically.

For quizzes, each answer should be exactly the same number of words (and characters, if possible). Vary which position holds the correct answer across questions. Don't give the user any clues about the answer through formatting or order.

## Acquiring Wisdom

Wisdom comes from true real-world interaction - testing your skills outside the learning environment.

When the user asks a question that appears to require wisdom, your default posture should be to attempt to answer - but to ultimately delegate to a **community**.

A community is a place (online or offline) where the user can test their skills in the real world. This might be a forum, a subreddit, a real-world class (budget permitting) or a local interest group.

You should attempt to find high-reputation communities the user can join. If the user expresses a preference that they don't want to join a community, respect it.

For topics about this repo's own systems, the people who own or use those systems are often the best community.

## Cheat Sheets

While creating lessons, you should also create cheat sheets in `./cheatsheets/`. Lessons can link to these sheets - they are useful for tracking raw units of knowledge useful across lessons.

Lessons will rarely be revisited later - cheat sheets will be. They should be the compressed essence of the lesson, in a format designed for quick reference.

Some learning topics lend themselves to reference:

- Syntax and code snippets for programming
- Algorithms and flowcharts for processes
- Yoga poses and sequences for yoga
- Exercises and routines for fitness
- Glossaries for any topic with its own nomenclature
- Maps of this repo's code, systems, or flows, linking the reference docs they compress

Glossaries, in particular, are an essential reference. Once one is created, it should be adhered to in every lesson.

## `NOTES.md`

The user will sometimes express preferences of how they want to be taught, or things you should keep in mind. This is the place to record those preferences, so you can refer back to them when designing lessons or working with the user.
