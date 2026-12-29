# Sessions are kept in memory

## Context
The portal runs as a single process, and a login lasts half an hour without activity.

## Decision
Sessions live in the memory of that process.

## Alternatives
A database would keep people logged in across a restart, but it is one more thing to run.

## Consequences
A restart logs everyone out. Running a second process needs a new decision.
