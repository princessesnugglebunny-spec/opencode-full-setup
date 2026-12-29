# Creational patterns

Patterns about how instances come into existence. In Python, most of them collapse into a function or a module.

| Pattern | Problem it solves | Python shape | Cost / when not |
|---|---|---|---|
| **Factory** | One function decides which concrete type to build | `def make(kind) -> Shape:` returning implementations of one protocol | Adds a name; do not use if only one type exists |
| **Abstract factory** | A family of related objects must be built together | A generic function with a registry of factories | Heavy; use only when families vary |
| **Builder** | Many optional parameters, step-by-step construction | Chained methods or `dataclasses.replace` | Overkill for ≤4 params; keyword args are enough |
| **Prototype** | New instances are clones of an existing configured one | `copy.deepcopy(obj)` or a `clone()` method | Beware mutable shared state |
| **Pool** | Expensive objects are reused, not rebuilt | `queue.Queue` + context manager | Only with measured cost |
| **Borg** | Several instances share the same state | Class attribute dict updated in `__init__` | Prefer a module-level object; global state otherwise |
| **Lazy evaluation** | A property is computed only when needed | `@cached_property` or a descriptor | Cache invalidation is the cost |

## Decision rules

- One implementation → no factory.
- A dict of constructors is a factory; do not wrap it in a class.
- `functools.partial` is a builder for functions.
- Resource pools need a lifecycle owner (context manager), or they leak.

## Canonical shapes

```python
from typing import Protocol


class Shape(Protocol):
    def draw(self) -> str: ...


class Circle:
    def draw(self) -> str:
        return "circle"


class Square:
    def draw(self) -> str:
        return "square"


_FACTORIES = {"circle": Circle, "square": Square}


def make(kind: str) -> Shape:
    return _FACTORIES[kind]()
```

```python
from functools import cached_property


class Report:
    @cached_property
    def totals(self) -> dict[str, int]:
        return expensive_aggregate()
```
