# <project>: external services

State of everything configured outside the code. `/beltcrew:connect` reads and updates it.
**Never write here:** secret values, account IDs, e-mails or order numbers. Only names and where they live.

**Next step:** <one line: who does what>

## Connections
`<service> -> <service> -> <app>`

| Connection | State | Proof | Date |
| --- | --- | --- | --- |
| <A -> B> | verified / done, not proven / waiting since <date> / pending | <what was seen> | YYYY-MM-DD |

## Steps
| # | Site | What | Who | Depends on | State |
| --- | --- | --- | --- | --- | --- |
| 1 | <panel> | <field = value> | agent / user | - | pending |

## Names that must match
| What | In the code (file) | In <service A> | In <service B> |
| --- | --- | --- | --- |
| <product, entitlement, event> | `<value>` (`<file>`) | `<value>` | `<value>` |

## Where each key lives
| Key | Secret? | Lives in | Used by |
| --- | --- | --- | --- |
| `<VARIABLE_NAME>` | yes / no, public | <secret manager, panel, `.env` on this machine> | <what> |

## Cleanup due
- [ ] <temporary file, permission or protection turned off for the setup, and when it can be undone>
