# Idioms

Python-native shapes that replace patterns from other languages.

| Idiom | Shape | Use |
|---|---|---|
| **Delegation** | `self._inner.method(...)` or `__getattr__` | Composition without inheritance |
| **Dependency injection** | Pass collaborators as arguments; defaults for production | Testability without a framework |
| **Blackboard** | Shared dict/state space read and written by independent solvers | Search, planning, incremental knowledge |
| **Graph search** | `deque` for BFS, `heapq` for best-first, `set` for visited | Pathfinding, dependency resolution |
| **HSM** | Nested state machine: states own substates and transitions | UI flows, protocols, parsers |
| **Duck typing** | Use the object's methods; `Protocol` documents the shape | Any interface, no base class |
| **Context manager** | `with` for acquire/release | Files, locks, transactions, temp dirs |
| **Generator** | `yield` for streams | Pipelines, lazy sequences |
| **Dataclass value object** | `@dataclass(frozen=True)` | Money, IDs, config, events |
| **Registry decorator** | `@register("name")` filling a dict | Plugins, handlers |
| **`match` statement** | Structural dispatch | State, ASTs, message types |
| **Sentinel** | `object()` for "absent", not `None` | APIs where `None` is a valid value |

## Rules

- Explicit is better than implicit: no magic `__getattr__` unless it is the feature.
- Defaults are production values; tests override them.
- Every HSM needs a diagram or a table in the docstring.
- A sentinel is a module-level constant, never a string like `"__missing__"`.
