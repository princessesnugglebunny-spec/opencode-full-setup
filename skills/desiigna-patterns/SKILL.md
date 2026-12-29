---
name: desiigna-patterns
description: Software design patterns and Python idioms as decision rules. Use when writing or reviewing implementation code that desiigna produces: choosing a structure, naming a pattern, avoiding over-engineering, or explaining why one shape beats another.
---

# desiigna-patterns

Patterns are vocabulary for decisions already made well. This skill is the decision layer: which shape fits the problem, what it costs, and when _not_ to use it. A pattern applied without its problem is ceremony.

## The rule

1. Name the problem in one sentence, without pattern words.
2. Reach for the simplest Python that solves it (a function, a dict, a protocol).
3. If a pattern fits, use the smallest version of it and name it in a comment.
4. If the pattern adds a class hierarchy for one implementation, delete it.

## Reference index

| File | Use |
|---|---|
| `references/creational.md` | Factory, abstract factory, builder, prototype, pool, borg, lazy evaluation |
| `references/structural.md` | Adapter, bridge, composite, decorator, facade, flyweight, proxy, MVC, front controller, 3-tier |
| `references/behavioral.md` | Strategy, state, observer, publish-subscribe, command, iterator, mediator, memento, chain of responsibility, registry, specification, servant, template, visitor, catalog, chaining method |
| `references/idioms.md` | Delegation, dependency injection, blackboard, graph search, hierarchical state machine (HSM), duck typing |

## Python-specific guidance

- Prefer a `Protocol` or callable over an abstract base class with one method.
- Prefer module-level functions over a class with one static method.
- Prefer a dict or `functools` registry over a factory hierarchy.
- Use `@dataclass(frozen=True)` for value objects; do not mutate shared state.
- Context managers for lifecycle; generators for iteration; `match` for state.
- Dependency injection is passing arguments, not a framework.
- A singleton is a module or a `borg` with a documented reason; global mutable state is a defect otherwise.

## Review checklist

- [ ] The pattern's problem actually exists here
- [ ] The simplest version is used
- [ ] No speculative abstraction ("we might need another implementation")
- [ ] Names say the domain, not the pattern, unless the pattern is the point
- [ ] Tests cover behavior, not the pattern's internals

## Output contract

When reviewing code: findings in severity order with `file:line`, the pattern involved, why it matters, and the smallest fix. When writing code: the implementation, plus one line naming the shape chosen and why.
