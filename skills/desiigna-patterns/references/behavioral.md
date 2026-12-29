# Behavioral patterns

Patterns about responsibility and communication between objects. Most Python code needs only three of them: strategy, observer and iterator.

| Pattern | Problem it solves | Python shape | Cost / when not |
|---|---|---|---|
| **Strategy** | Swap an algorithm behind one interface | A function parameter; or a `Protocol` | If there is one strategy, it is a function |
| **State** | Behavior changes with an explicit state | `match` on a state field, or small state classes | A dict of transitions often beats classes |
| **Observer** | Many listeners react to one event | `dict[str, list[Callable]]` + `subscribe/emit` | Leaks if unsubscribe is missing |
| **Publish–subscribe** | Decoupled events via a broker | Same as observer with a bus object | Ordering and delivery guarantees must be stated |
| **Command** | An action as a value (undo, queue) | Callable + dataclass of arguments | Do not wrap every call |
| **Iterator** | Traverse without exposing internals | Generators, `__iter__`/`__next__` | Infinite generators need a bound |
| **Mediator** | Centralize many-to-many communication | One object owning the wiring | Becomes a god object |
| **Memento** | Save/restore state | Immutable snapshots, `dataclasses.replace` | Memory growth; bound the history |
| **Chain of responsibility** | Try handlers in order until one succeeds | List of callables returning `None` on miss | Silent fallthrough; log the final miss |
| **Registry** | Look up implementations by name | Module-level dict + decorator | Global mutation; freeze after startup |
| **Specification** | Compose business rules | Predicate functions combined with `and`/`or` | Named classes only when rules are data |
| **Servant** | Behavior for several classes, externalized | Free functions taking a protocol | Hidden coupling to internals |
| **Template method** | Fixed skeleton, variable steps | Base class with overridable hooks; or a function taking callables | Inheritance coupling |
| **Visitor** | New operations over a stable type tree | `functools.singledispatch` | Only worth it when the tree is stable |
| **Catalog** | Metadata about implementations | Dataclass entries in a list | Keep it data, not behavior |
| **Chaining method** | Fluent configuration | Methods returning `self` | Mutability surprises |

## Decision rules

- Events: always provide `unsubscribe`; state the delivery order.
- Strategy is a parameter, not a hierarchy.
- `singledispatch` replaces most visitor classes.
- Registries are startup-time; mutate them only behind a function.

## Canonical shapes

```python
from collections import defaultdict


class EventBus:
    def __init__(self):
        self._subs = defaultdict(list)

    def subscribe(self, event: str, fn) -> None:
        self._subs[event].append(fn)

    def unsubscribe(self, event: str, fn) -> None:
        self._subs[event].remove(fn)

    def emit(self, event: str, payload) -> None:
        for fn in list(self._subs[event]):
            fn(payload)
```
