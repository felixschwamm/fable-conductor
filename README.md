# fable-conductor

Ein installierbares Claude-Code-Plugin für einen **hybriden Multi-Model-Workflow**:

- **Fable als Supervisor** (Hauptthread) — Planung, Reasoning, finale Abnahme
- **Sonnet/Haiku als Worker** (Subagents) — token-schwere Ausführung, viele Tool-Calls
- **selbst-getriggerte Self-Reflection** — lernt aus einer Session

Kernprinzip: **Fable überall dort, wo geurteilt wird — nirgends dort, wo nur ausgeführt wird.**

## Rollen

| Rolle | Modell | Aufgabe |
|-------|--------|---------|
| **conductor** (Hauptthread) | `fable` / `high` | Task rahmen, dekomponieren, re-plannen, delegieren, reviewen, abnehmen |
| **explorer** (Subagent) | `haiku` / `high` | Codebase durchkämmen (read-only), verdichteten „Explorer-Brief" zurückgeben |
| **implementer** (Subagent) | `sonnet` / `high` | Einen scoped Plan-Schritt umsetzen, verifizieren, kompakte Diff-Summary melden |
| **reviewer** (Subagent, optional) | `fable` / `high` | Fokussiertes Gate mit frischem Blick — nur bei heiklen Änderungen |

Der Conductor liest **nie selbst** Dateien und kippt keine Rohdaten in seinen Kontext —
Worker geben nur verdichtete Summaries zurück. Bei langen Sessions periodisch `/compact`.

## Installation

```
/plugin marketplace add felixschwamm/fable-conductor
/plugin install fable-conductor@fable-conductor
```

## Lokal testen (ohne Installation)

```
claude --plugin-dir ./fable-conductor
```

Dann `/` tippen — Skills erscheinen unter dem Namespace `fable-conductor:`. Änderungen an
`SKILL.md` greifen sofort; Änderungen an `agents/`, `hooks/`, `settings.json` erst nach
`/reload-plugins` oder Neustart.

## Self-Reflection

Manuell auslösen, wenn du mit einer Session zufrieden bist:

```
/fable-conductor:reflect
```

Der Skill destilliert generalisierbare Lehren in die **Projekt-`CLAUDE.md`** (Sektion
`## fable-conductor: learned rules`, wirkt in Folge-Sessions sofort) und schreibt die
ausführliche Reflexion nach `.claude/fable-conductor/journal.md`.

Ein `SessionEnd`-Hook erinnert einmal am Session-Ende an diesen Befehl. Caveat: `SessionEnd`
feuert nicht bei `/clear` und in manchen Versionen unzuverlässig bei `/exit`.

## Guarded Paths

Der `PreToolUse`-Guard blockt Writes/Edits auf geschützte Pfade. Die Liste steht in
`guarded-paths.txt` (gitignore-artig, ein Glob pro Zeile). Projektlokal überschreibbar unter
`.claude/fable-conductor/guarded-paths.txt` (überlebt Plugin-Updates). Benötigt `jq` im PATH.

## Modell-Auflösung & Fable-Gotcha

- Auflösung: `CLAUDE_CODE_SUBAGENT_MODEL` (Env) → per-invocation → Frontmatter `model:` →
  Hauptmodell. Setze `CLAUDE_CODE_SUBAGENT_MODEL` **nicht** global, sonst überschreibt es die
  Frontmatter-Modelle.
- Effort steht überall auf `high`. `xhigh`/`max` sind Opus-only; Haiku 4.5 kennt keine
  Effort-Level (dort ist `effort: high` ein harmloser No-op — erste Stelle zum Kostensparen).
- **Safety-Classifier:** Fable 5 flaggt Cybersecurity/Biologie-Inhalte und läuft dann auf
  Opus 4.8 neu — die Session **bleibt** danach auf Opus, bis du `/model fable` ausführst. Kann
  schon bei der ersten Nachricht auslösen (Workspace-Kontext geht mit). Testen mit
  `claude --safe-mode`, Auto-Switching in `/config` prüfbar.

## Zusammenspiel mit dem superpowers-Plugin

fable-conductor läuft eigenständig, nutzt aber die *leichten Prozess-Skills* von
[superpowers](https://github.com/obra/superpowers), wenn beide installiert sind:

- **Keine technische Kollision:** getrennte Skill-Namespaces (`superpowers:` vs.
  `fable-conductor:`), keine gemeinsamen Agent-Namen, Hooks auf verschiedenen Events (superpowers
  nur `SessionStart`; hier `PreToolUse` + `SessionEnd`).
- **Ein Orchestrator, nicht zwei:** superpowers' `subagent-driven-development` ist selbst ein
  vollständiges Orchestrierungs-Framework (eigener Dispatch-Loop, Prompt-Templates, Progress-Ledger,
  inkl. eigenem Model-Tiering). Es überlappt mit dem Kern dieses Repos. **Der Conductor ruft es
  bewusst NICHT auf** — sonst würden zwei Orchestratoren gegeneinander laufen. Der Conductor ist
  der alleinige Orchestrator; superpowers steuert nur Denk-Disziplin bei.
- **Genutzte Prozess-Skills:** `brainstorming`, `writing-plans`, `systematic-debugging`,
  `verification-before-completion` — sie sagen dem Conductor, **wie** er denkt; er entscheidet,
  **wer** ausführt.
- **Disziplin nach unten:** wo eine superpowers-Skill „mach es selbst" sagt (z.B. TDD), führt
  der Conductor das **nicht** inline aus, sondern delegiert an einen Implementer und reicht die
  Disziplin weiter. Der Implementer folgt dann `superpowers:test-driven-development` bzw.
  `systematic-debugging` beim Ausführen. Explorer/Implementer/Reviewer sind Subagents und
  überspringen die superpowers-Intro-Skill automatisch (`<SUBAGENT-STOP>`), bleiben also schlank.

> Wenn du superpowers als Standard-Orchestrator bevorzugst (es ist reifer — Ledger, Review-Loops,
> File-Handoffs), kannst du auch umgekehrt vorgehen: `settings.json` entfernen, superpowers'
> `subagent-driven-development` als Engine nutzen und fable-conductor nur für den `reflect`-Skill,
> die Guards und Fable-als-Controller behalten. Diese Variante ist hier bewusst NICHT der Default.

## Kostenhinweis

Fable ist bei Launch ~doppelt so teuer wie Opus 4.8 ($10/$50 pro Mio. In/Out-Tokens).
Genau deshalb lohnt das Offloading token-schwerer Arbeit an Sonnet/Haiku-Worker.

## Struktur

```
fable-conductor/
├── .claude-plugin/{plugin,marketplace}.json
├── agents/{conductor,explorer,implementer,reviewer}.md
├── skills/reflect/SKILL.md
├── hooks/{hooks.json,guard-workers.sh,remind-reflect.sh,log-session.sh}
├── guarded-paths.txt
├── settings.json
└── README.md
```

## Lizenz

MIT
