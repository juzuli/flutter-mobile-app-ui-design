---
type: llm
focus: trace
weight: 1
---

fetchPlants() is no longer called inside build: the Future is created once (for example in initState), so rebuilds do not refetch.
