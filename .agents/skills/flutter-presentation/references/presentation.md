# Flutter presentation

- Build screens from widgets that render supplied state and forward user intent through callbacks. Keep `build` free of I/O and one-time effects because Flutter can call it repeatedly.
- Use `Theme.of(context)` and the project's shared components for colors, typography, and controls. Keep feature-specific widgets with the feature until more than one feature needs them.
- Choose layout from available space. Use constraints and flexible children, and allow scrolling when content can outgrow the viewport. Check narrow widths, larger text, and long or translated labels.
- Use standard controls for keyboard and screen-reader behavior. Give icon-only actions meaningful labels, keep focus order logical, and check contrast and touch targets in affected flows.
- Render the screen states users can reach, including an empty result and recovery from a failure where relevant. Keep controls and feedback consistent while an action is pending.
- Put user-facing strings in the project's localization resources once configured. After an asynchronous gap, verify the relevant context is mounted before using it to navigate or show a message.
