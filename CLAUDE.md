# Working rules for this repository

- Never stop, kill or cancel a running computation (a finite-element run, a
  model build, a background job, or an agent running one) unless the user has
  explicitly asked for it, even when the change it was checking seems to be
  superseded. If new work needs the same resources, queue it to run after the
  running work finishes, or ask the user first.
- Work on the `main` branch; do not open other branches.
