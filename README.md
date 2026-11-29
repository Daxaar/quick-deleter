# QuickDeleter

A World of Warcraft 3.3.5a addon that discards one stack from your bags. It ranks eligible stacks by their total vendor value.

## Macro commands

Use any of these slash commands as a line in a WoW macro.

| Command | Action |
| --- | --- |
| `/quickdelete` | Discard the lowest-value eligible grey stack immediately. |
| `/quickdelete grey` | Same as the default. |
| `/quickdelete white` | Discard the lowest-value eligible white stack. |
| `/quickdelete fallback` | Prefer grey stacks and consider white stacks once no eligible greys remain. |
| `/quickdelete fallback confirm` | Preview the exact stack and ask for confirmation. Add `confirm` to any mode, including the default. |

Standard Wrath profession tools and quest items are protected. White items must have a vendor value and be unequippable. A successful discard prints the item, quantity, unit value and stack value in chat. The addon checks the selected slot again before discarding a confirmed stack.

## Installation

Copy `QuickDeleter.lua` and `QuickDeleter.toc` into `Interface/AddOns/QuickDeleter` in your Wrath client. Enable **QuickDeleter** on the character selection screen.
