# ForgeAim — ideový plán

**Návrh aim traineru pro taktické FPS · dokumentace projektu**

ForgeAim je 3D tréninková hra z pohledu první osoby. Krátké scénáře procvičují flicking, tracking a přesné micro-adjustments. Cílem je rychlá, čitelná a opakovatelná tréninková smyčka s přehledem výsledků.

[← Hlavní stránka repozitáře](../README.md) · [Otevřít hru ForgeAim](../ForgeAim/README.md)

**[Hrát ForgeAim online →](https://gracekk3.github.io/PGR-Hra/)**

## Vyber dokument

| Dokument | Otevřít | Najdeš v něm |
|---|---|---|
| **Ideový plán** | [plan.md](plan.md) | Herní koncept, režimy, vizuální směr a hypotézy |
| **Dokumentace kapitol 1–6** | [dokumentace-kapitoly-1-6.md](dokumentace-kapitoly-1-6.md) | Proveditelnost, pravidla, audio a vizuál, architekturu, stav Alpha a milníky |

## Projekt v kostce

| Oblast | Návrh |
|---|---|
| **Engine** | Godot 4, GDScript |
| **Pohled** | 3D, první osoba |
| **Základ kola** | 60 sekund míření na statické nebo pohyblivé cíle |
| **Výsledky** | Skóre, přesnost, rank a historie tréninků |
| **Ukládání** | Lokální soubory na desktopu, `localStorage` ve webové verzi |
| **Vizuální směr** | Tmavá aréna, přehledné rozhraní a kontrastní neonové cíle |

## Tréninkové úlohy

- **Flicking:** rychlé přenášení zaměřovače mezi cíli.
- **Tracking:** udržení zaměřovače na pohybujícím se cíli.
- **Micro-adjustments:** přesné zásahy do malých a vzdálených cílů.
- **Movement variants:** změny výšky, směru a trajektorie cíle.

## Stav dokumentace

Kapitoly 1–6 popisují prototyp ve fázi **Alpha**. Obsahují implementované části i otevřené úkoly, například ověření vyvážení s hráči a sběr dat pro projektové hypotézy. Přečti si [aktuální stav hratelného jádra](dokumentace-kapitoly-1-6.md#stav-alpha).

---

**Další krok:** [Přečíst ideový plán →](plan.md) · [Přejít na dokumentaci kapitol 1–6 →](dokumentace-kapitoly-1-6.md)
