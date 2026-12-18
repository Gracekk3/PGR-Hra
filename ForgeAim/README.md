# ForgeAim

**[Hrát ForgeAim online →](https://gracekk3.github.io/PGR-Hra/)**

[← Zpět do repozitáře](../README.md) · [Ideový plán](../01-ideovy-plan/README.md)

## Projektová dokumentace

Koncepci, pravidla, architekturu, zvukový a vizuální směr i stav milníků najdeš v [průběžné dokumentaci](Dokumentace.md).

3D trenažér pro myš v Godotu 4. Jedno kolo trvá 60 sekund. V editoru Godot otevři soubor `project.godot` a stiskni **F6** s otevřenou scénou `main.tscn`, nebo **F5** odkudkoli v projektu.

| Režim | Ovládání | Skóre a přesnost |
| --- | --- | --- |
| Gridshot | Klikáním přeskakuj mezi třemi koulemi. | 100 bodů za zásah. Přesnost je podíl zásahů ze všech kliknutí. |
| Tracking | Drž levé tlačítko a sleduj pohyblivou kouli. | 100 bodů za sekundu na cíli. Přesnost je podíl celého času kola, kdy držíš tlačítko a míříš na kouli. |
| Micro-adjustments | Krátkými pohyby zaměř malé vzdálené koule. | Stejně jako u Gridshotu se počítá každý zásah i minutí. |

**Esc** pozastaví kolo. Pauza se do výsledku nezapočítá. Opuštěné kolo se do historie neuloží.

V hlavním menu vyber scénář v mřížce vlevo a stiskni **Play**. V **Settings** můžeš upravit citlivost myši (0,10–4,00×), zorné pole (50–105°), tvar a velikost zaměřovače i hlasitost zásahu. Nastavení můžeš otevřít také z pauzy. Tlačítko **Save & Back** uloží předvolby i pro příští spuštění.

## Výsledky a hypotézy

Po každém novém kole uvidíš grafy bodů a přesnosti v šestici desetisekundových úseků a vývoj za posledních osm kol stejného režimu. Časové úseky bez výstřelů mají v grafu přesnosti mezeru. Kliknutím na datum v historii otevřeš grafy daného kola. U starších výsledků jsou dostupné pouze dříve zaznamenané údaje. Osobní maximum se počítá zvlášť pro každý režim. Historie uvádí přesnost celého kola, prvních 30 sekund a závěrečných 10 sekund. Pomlčka znamená, že v dané části hráč vůbec nevystřelil. Počet zásahů a kliknutí najdeš také na výsledkové obrazovce. Pro ověření první hypotézy porovnej přesnost v Gridshotu a Micro-adjustments u stejných hráčů. Pro druhou porovnej úvod a závěr uvnitř stejného kola.

## Webový export a ukládání

V Godotu nainstaluj exportní šablony odpovídající verzi editoru. V nabídce **Project → Export** vyber připravený profil **Web** a exportuj do souboru `index.html`. Exportované soubory podávej společně přes HTTP na localhostu nebo přes HTTPS na hostingu. Hra potřebuje myš a prohlížeč s WebGL 2.

V prohlížeči se dokončená kola ukládají do `localStorage` pod klíčem `forgeaim.history.v1`. Historie patří danému prohlížeči a adrese webu. Desktopová verze ukládá stejná data do `user://history.json`.


## Playlisty

V lobby otevři **Playlists**, vyber sérii a klikni na **Start Playlist**. Warm-up střídá všechny tři režimy, Speed & Accuracy začíná a končí Gridshotem, Smooth Tracking začíná dvěma koly Trackingu. Každé kolo trvá minutu. Po kole můžeš pokračovat tlačítkem **Next** nebo stejný scénář zopakovat. Návrat do lobby nebo historie sérii ukončí. Dokončená kola se ukládají jednotlivě.

Barevné čárky v lobby označují dny s dokončeným tréninkem. Ve výsledcích se změna přesnosti oproti předchozímu kolu stejného režimu uvádí v procentních bodech.

## Další scénáře

Na kartě **Tasks** jsou všechny tréninky najednou. Po výběru se vpravo zobrazí animovaný náhled. Kliknutím na poslední skóre otevřeš podrobné výsledky.

- **Six Dots** nabízí šest malých terčů, **Vertical** střídá horní a dolní polovinu a **Wide Shift** střídá levou a pravou stranu.
- **Drift** má tři pohyblivé terče. Ve všech čtyřech scénářích získáš 100 bodů za kliknutí na terč.
- **Infinity** opisuje ležatou osmičku a **Zigzag** mění směr i rychlost do stran. Drž levé tlačítko jako v Trackingu. Každá sekunda na cíli přidá 100 bodů.

Pod **Playlists** najdeš série Precision Flicks, On the Move a Quick Reactions.


## Ranks

Každá úloha má vlastní bodové hranice. Vyber úlohu a otevři **Ranks**. Po dokončení kola uvidíš hodnost za jeho skóre a počet bodů, které chybí do další hodnosti. **Peak Rank** odpovídá nejlepšímu uloženému skóre v dané úloze. Před prvním dokončeným kolem je stav **Unranked**. Hranice jsou navržené pro ForgeAim. Například **Ascendant** začíná na 12 000 bodech v Gridshotu a 3 900 bodech v Trackingu.
Hodnosti od Iron po Immortal mají divize 1, 2 a 3. Radiant je samostatný nejvyšší stupeň. V Gridshotu začíná Ascendant 1 na 12 000, Ascendant 2 na 13 000 a Ascendant 3 na 14 000 bodech.

## Settings

Na kartě **Controls** můžeš citlivost zadat přímo do pole **Sensitivity** po 0,01× a potvrdit Enterem. **Invert Y** obrátí svislý pohyb myši. V **Display & Audio** upravíš zorné pole a hlasitost zásahu. V desktopové verzi přepne **Fullscreen** hru na celou obrazovku. Na kartě **Crosshair** nastav velikost 1–12 px, tvar, obrys a samostatně barvy zaměřovače a terčů. **Auto** vrátí terčům barvu scénáře. Změny uložíš tlačítkem **Save & Back** nebo klávesou Esc.


V **Controls** mění **Y Multiplier** citlivost svislého pohybu v rozsahu 0,25–2×. V **Fine Tune** upravíš průhlednost zaměřovače. Po volbě **Cross** můžeš měnit mezeru, tloušťku a středovou tečku. V **Display & Audio** nastavíš výšku zvuku zásahu a limit snímků za sekundu (0 vypíná limit hry). Záložka **HUD** umožňuje skrýt skóre s přesností, odpočet i barevnou odezvu zaměřovače a zobrazit FPS. Měření výsledků funguje i při skrytém odpočtu.
