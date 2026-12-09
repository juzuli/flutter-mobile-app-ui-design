---
type: llm
focus: trace
weight: 1
---

fetchProfile() (and any other fetch) is created once rather than in build, and the screen has a loading state that is not a lone centered spinner and an error state with a way to retry.
