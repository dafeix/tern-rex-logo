# tern-rex-logo

A Tern plugin that replaces the OMP welcome logo and wordmark with a fire-breathing pixel T-Rex (`REX`), and perches a single interactive pixel T-Rex pet above the OMP composer input box.

## Features

- **Fire-breathing 6-frame pixel T-Rex** (`rex-dino-fire.svg` / `rex-dino-fire-dark.svg`) + **igniting `REX` wordmark** (`rex-wordmark-fire*.svg`) with `steps(1, end)` sprite-sheet animation
- **Light & Dark theme adaptive** (`dark` uses an aurora cyan/magenta/lavender palette; `light` uses a mint-green palette)
- **Single T-Rex composer pet** (`rex-pet-{idle,work,ask,error,sleep}{,-dark}.svg`) perched at the top-right edge of `omp.editor`, reacting automatically to task state:
  - **Idle** (`6f`): gentle breathing & tail sway
  - **Working** (`6f`): excited hop & sparks while `omp.working` or sending (`[data-tone='pending']`)
  - **Ask / Permission** (`4f`): curious tilt & `?` speech bubble while waiting on `omp.editor.ask` / `omp.overlay.ask` / `omp.overlay.permission`
  - **Error** (`4f`): sweat drop & `!` alert when `omp.errorBanner` / `omp.hint.retry` is active
  - **Sleep** (`4f`): curled up with floating `Zzz` when the pane is unfocused or folded
- **Interactive Settings Canvas**: run **Rex Dino Pet: Settings** (`plugin.rex-logo.settings`) from the command palette (or add the `rex-logo/pet` widget) to toggle the pet/welcome lockup, pick size (`Compact` / `Standard` / `Large`), control sleep/pause behavior, and preview each task-state animation live.
- Also includes static pixel (`rex-dino-pixel*.svg`, `rex-wordmark*.svg`) and smooth vector (`rex-dino.svg`) variants.

## Install

```sh
tern plugin install github.com/dafeix/tern-rex-logo
```
