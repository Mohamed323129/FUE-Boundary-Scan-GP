# Workflow Test Notebook

## Purpose
This small notebook verifies that the tutor can create readable PDF study notes.

## Falling-edge register
A falling-edge register copies the input only when the clock changes from 1 to 0.

- Capture happens on the falling edge.
- The output holds its value between active edges.

| Check | Expected result |
|---|---|
| Clock falls | q copies d |
| Clock rises | q holds its previous value |

```latex
q_{next}=d
```

Explanation: this is an environment test, not a project VHDL deliverable.
