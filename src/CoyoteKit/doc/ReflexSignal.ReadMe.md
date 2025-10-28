
---

## 📘 `Docs/ReflexSignal.ReadMe.md`

```markdown
# ⚡ ReflexSignal — The Deliberate Response

**Namespace:** `BlueStage.Core.CoyoteKit.Signals`  
**Implements:** `IReflexSignal`

---

### Concept

If **NittingSignal** is awareness,  
then **ReflexSignal** is the *reaction* — the deliberate, corrective behavior.

It transforms instinct into intent, giving the system agency to respond.

---

### Fields & Behavior

| Property | Meaning |
|-----------|----------|
| `OriginId` | ID of the originating NittingSignal |
| `ReflexType` | Type of action taken |
| `Completed` | Whether the reflex finished successfully |

---

### Example

```csharp
var nitting = new NittingSignal { Source = "Watcher", Message = "Low memory" };
var reflex = new ReflexSignal { OriginId = nitting.Id, ReflexType = "FreeCache" };
reflex.Execute();
