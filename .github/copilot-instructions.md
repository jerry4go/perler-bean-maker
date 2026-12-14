# Project instructions

## Repository overview

* This repository is currently minimal: the only tracked source file is `README.md`.
* The project name is `perler-bean-maker`, with the README title `拼豆`.
* Do not assume an existing language, framework, build system, package manager, test runner, or application structure until those files are actually added.

## Working conventions

* Make the smallest change that satisfies the request and avoid unrelated refactoring.
* Preserve existing behavior and keep changes consistent with repository conventions once a project structure exists.
* Prefer repository-provided scripts and existing tools over introducing new tooling.
* If there is no implementation or test setup, state that clearly rather than inventing commands or claiming validation.
* Update `README.md` or directly relevant documentation when adding setup steps, user-facing behavior, or repository conventions.

## Before editing

* Inspect the relevant files and search for existing patterns before adding new code.
* Check `git status` and avoid overwriting unrelated worktree changes.
* When multiple reasonable implementations exist, follow established project patterns; if none exist and the choice materially affects the result, ask for clarification.

## Validation

* Use the smallest applicable validation command for the changed files.
* If package scripts or test configuration are present, use those scripts rather than ad hoc alternatives.
* Report exactly what was run and whether it passed.
* Do not describe unrun builds or tests as successful.
