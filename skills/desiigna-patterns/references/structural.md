# Structural patterns

Patterns about how objects are composed. In Python, composition is usually plain attributes and delegation.

| Pattern | Problem it solves | Python shape | Cost / when not |
|---|---|---|---|
| **Adapter** | An existing interface must satisfy another | Thin wrapper translating calls | Do not rename the domain to fit a vendor |
| **Bridge** | Abstraction and implementation vary independently | Two protocols composed | Use only with two real axes of variation |
| **Composite** | Leaf and container behave the same | Uniform `render()` over a tree | Recursion limits; cycles |
| **Decorator** | Add behavior around an object without subclassing | Functions wrapping functions; `functools.wraps` | Stack order matters; document it |
| **Facade** | Simplify a messy subsystem behind one entry | A small module API | Facades that grow into god objects |
| **Flyweight** | Many objects share heavy immutable data | Module-level constants, `sys.intern`-style caches | Mutable shared state is a bug |
| **Proxy** | Control access (lazy, remote, permission) | Same protocol, delegated calls | One more indirection per call |
| **MVC** | Separate model, view, controller | Plain classes + callbacks | In web code, the framework already decides this |
| **Front controller** | One entry for many requests | A single handler dispatching to routes | Re-implements the framework |
| **3-tier** | Presentation / logic / data separated | Layers as packages, not classes | Do not add tiers without a deployment reason |

## Decision rules

- Prefer delegation over inheritance; inheritance is for substitutability.
- A decorator that changes the signature is an adapter in disguise; say which.
- Facade = API design. Keep it small or it becomes the subsystem.
- In a framework, do not rebuild its dispatch; plug into it.

## Canonical shapes

```python
from functools import wraps


def retried(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        try:
            return fn(*args, **kwargs)
        except TransientError:
            return fn(*args, **kwargs)

    return wrapper
```

```python
class Composite:
    def __init__(self):
        self.children: list = []

    def render(self) -> str:
        return "".join(child.render() for child in self.children)
```
