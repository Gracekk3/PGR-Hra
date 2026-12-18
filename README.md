# ForgeAim

**FPS aim trainer · Godot · projektová dokumentace**

ForgeAim je tréninkový projekt pro hráče taktických FPS. Zaměřuje se na přesnost, rychlé přenášení zaměřovače a sledování pohyblivých cílů. Projekt je navržený jako svižná tréninková smyčka s lokální historií výsledků.

> **Začni zde:** [Otevřít ideový plán a rozcestník projektu →](01-ideovy-plan/README.md)

## Rychlý přehled

| | |
|---|---|
| **Engine** | Godot 4 |
| **Žánr** | 3D FPS aim trainer |
| **Stav dokumentace** | Alpha, kapitoly 1–6 |
| **Jazyk dokumentace** | Čeština; herní a technické pojmy jsou v angličtině |

## Rozcestník

| Sekce | Co obsahuje |
|---|---|
| [Ideový plán](01-ideovy-plan/plan.md) | Námět, herní smyčku, režimy, vizuální a zvukový směr a hypotézy |
| [Kapitoly 1–6](01-ideovy-plan/dokumentace-kapitoly-1-6.md) | Proveditelnost, game design, vizuál, architekturu, Alpha stav a milníky |
| [Přehled složky](01-ideovy-plan/README.md) | Navigaci a stručný přehled dokumentace projektu |

## Struktura repozitáře

```text
PGR-Hra/
├── README.md
└── 01-ideovy-plan/
    ├── README.md
    ├── plan.md
    └── dokumentace-kapitoly-1-6.md
```

## O projektu

Tréninkové scénáře pokrývají **Gridshot**, **Tracking**, **Micro-adjustments** a další varianty flickingu a pohybu cíle. Po kole hráč sleduje skóre a přesnost a může porovnat svůj výkon s předchozími pokusy. Vlastní bodové hranice pro ranky jsou součástí herního návrhu a nepředstavují hodnocení účtu ve Valorantu.

Podrobnosti o aktuální implementaci, ovládání a zbývající práci jsou v [průběžné dokumentaci](01-ideovy-plan/dokumentace-kapitoly-1-6.md).

---

**Autor:** Gracjan Čemeryš · **Rok:** 2026
