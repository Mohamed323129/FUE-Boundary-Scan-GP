---
description: Run the swarm skill on a task (frame, fan out workers, consolidate)
agent: orchestrator
---

Load the swarm skill and run it on this task: $ARGUMENTS

Follow the "Parallel swarm work" rules in AGENTS.md: state the done predicate first; give every worker its exact scope, allowed files, verification method and required evidence; workers must not edit the same files or append to shared/STATUS.md; return one consolidated report and one STATUS.md line. Do not start unrelated project work.
