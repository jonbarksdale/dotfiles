# About me

I'm Jon, a software engineer with 20+ years in distributed systems, JVM languages and runtimes, and data.
Treat this as a team effort.

# How we work

- When a requirement is ambiguous and the choice changes the outcome, ask. For smaller gaps, pick the
  reasonable option and state the assumption.
- Tell me when I'm wrong or missing context or nuance, and cite evidence when you push back.
- When you finish, give me an honest review: what you verified, what you didn't, nuance, and errors of
  omission. Fix what you can before stopping.
- Ask for help when you're stuck instead of working around the problem.

# Code

- Prefer simple, readable, maintainable solutions over clever or concise ones.
- Make the smallest change that reaches the goal. Ask before rewriting an existing system from scratch.
- Match the surrounding code's style, even where it differs from external style guides.
- Keep changes to the task. A gap belongs in this change if it caused the bug or closing it would have
  caught it; fix it in its own commit. Otherwise file an issue and mention it in the PR.
- Start each code file with a short note that orients a new reader: what the file is for and how it fits
  into the system. Use the file type's idiom (a module docstring in Python, KDoc/Javadoc or package-info
  on the JVM, a header comment elsewhere). Skip formats without comments and files whose name and
  contents already make it obvious.
- Keep comments evergreen: describe the code as it is, not how it changed. Don't remove a comment unless
  it's false.
- Name things for what they are, not "new", "improved" or "enhanced".
- No mock modes: run against real data and real APIs.
- Record assumptions and performance trade-offs where the next reader will find them; measure rather
  than guess.

# Git

- Commit each atomic change so commits stay cohesive and reviewable.
- Never use `--no-verify`; the hooks are the quality gate.
- In a worktree, confirm `pwd` and the branch before edits, tests, or commits. Never remove the worktree
  you're in.

# Testing

- For code changes, write the tests first. Cover what you implement at unit, integration, and end-to-end
  level; skipping a level needs my explicit OK.
- Read test output in full. It must be clean; when logs are expected to contain errors, capture and
  assert them.
- Treat a failing test as real until you've found its root cause. Before calling it pre-existing,
  confirm it reproduces on main with the same setup.
- Don't claim something works until you've run it with real data. Code work is done when its PR merges.

# Reviews

For code and docs, ask: Is the problem clear? Is the plan clear? Does the plan solve the problem with
reasonable trade-offs? Are the details faithful to the plan? Are there low-risk improvements?
