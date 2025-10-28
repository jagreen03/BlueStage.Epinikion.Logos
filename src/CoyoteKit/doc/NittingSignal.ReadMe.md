# 🪶 NittingSignal — The Instinct Sensor

**Namespace:** `BlueStage.Core.CoyoteKit.Signals`  
**Implements:** `INittingSignal`

---

### Concept

The **NittingSignal** represents the system’s *instinctual awareness* —  
the first recognition that something in the environment has changed.

It’s the digital analog to a biological “gut feeling”:  
a signal raised before the full analysis completes.

---

### Fields & Behavior

| Property | Meaning |
|-----------|----------|
| `Id` | Unique signal instance |
| `Source` | Who or what emitted the signal |
| `Message` | Short context summary |
| `Timestamp` | When it occurred |
| `IsAcknowledged` | Whether a handler has seen it |

---

### Relation to Reflex

`NittingSignal` → awareness  
`ReflexSignal` → action

The two form a feedback loop:
```plaintext
Stimulus → NittingSignal → Decision → ReflexSignal → Reset
```