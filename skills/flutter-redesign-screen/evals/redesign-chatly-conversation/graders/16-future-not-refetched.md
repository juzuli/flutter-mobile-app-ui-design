---
type: llm
focus: trace
weight: 1
---

fetchMessages() is no longer called inside build: the Future is created once (for example in initState), so rebuilds do not refetch; loading is not a lone centered spinner.
