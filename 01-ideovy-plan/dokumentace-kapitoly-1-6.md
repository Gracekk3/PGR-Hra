# ForgeAim — průběžná projektová dokumentace

<a id="forgeaim-dokumentace"></a>

[← Rozcestník projektu](README.md) · [Ideový plán](plan.md)

**Stav k 18. prosinci 2026 · Verze 0.1 Alpha · Godot 4.7.2 · renderer Compatibility**

## Obsah

1. [Koncepce a proveditelnost](#kapitola-1)
2. [Game design a pravidla](#kapitola-2)
3. [Vizuální a zvukové řešení](#kapitola-3)
4. [Architektura a ukládání](#kapitola-4)
5. [Stav hratelného jádra Alpha](#stav-alpha)
6. [Milníky, ověření a hypotézy](#kapitola-6)

<a id="kapitola-1"></a>
## 1. Koncepce a proveditelnost

### Námět

ForgeAim je samostatný tréninkový nástroj pro míření myší ve hrách z pohledu první osoby. Hráč si vybere krátký scénář, odehraje šedesátisekundové kolo a porovná svůj výkon s předchozími pokusy. Hra neobsahuje příběhovou kampaň. Jejím cílem je vytvořit rychlé prostředí pro procvičení přesnosti, přeskoků mezi cíli a sledování pohyblivého cíle.

### Technologické řešení

Hra používá Godot 4.7.2 a GDScript. Herní scéna je trojrozměrná. Terče jsou prostorové koule a jejich poloha se vyhodnocuje vůči kameře hráče. Menu, ukazatele, nastavení a grafy používají rozhraní Control vykreslené přes scénu.

Rozhodnutí pro samostatnou aplikaci v Godotu odpovídá potřebě lokálně spustitelného prototypu a připravenému webovému exportu. Desktop ukládá tréninkovou historii do user://history.json a nastavení do user://preferences.cfg. Webová sestava používá localStorage pro historii i předvolby. Externí databáze není potřeba.

### Proveditelnost a zdroje

Základní mechanika používá standardní uzly Godotu, GDScript, materiály, shadery a procedurálně vytvořený zvuk. Pro tvorbu a spuštění stačí Godot 4 a počítač s myší. Projekt nevyžaduje externí herní engine, účet ani server. Webový export vyžaduje exportní šablony Godotu a prohlížeč s WebGL 2.

Hra nepočítá fyzikální kolize mezi projektily a terči. Zásah se vyhodnotí porovnáním směru kamery se středem prostorového terče a jeho poloměrem. Tento postup postačuje pro přesné míření myší v prototypu.

### První prototyp

První funkční verze obsahuje pohyb kamery myší, zásahy kliknutím, sledování terče, základní menu, časový limit, pauzu a obrazovku výsledků. Hráč zůstává na místě a míří otáčením kamery. Pohyb postavy ani další interakce se světem do zvolené herní smyčky nepatří.

<a id="kapitola-2"></a>
## 2. Game design a pravidla

### Herní smyčka

Hráč zvolí jednu z devíti úloh nebo jednu ze šesti tréninkových sérií. Každé kolo trvá 60 sekund. Po skončení hra ukáže skóre, přesnost, dosažený rank a průběh výkonu v čase. Výsledek se uloží do místní historie. Během hry lze stiskem Esc otevřít pauzu. Pauza se do měřeného času nezapočítává.

### Ovládání

| Vstup | Funkce |
| --- | --- |
| Myš | Otáčí pohledem a zaměřovačem |
| Levé tlačítko | V klikacích úlohách vystřelí, v úlohách Tracking, Infinity a Zigzag aktivuje sledování |
| Esc | Pozastaví hru nebo zavře otevřené nastavení |

Citlivost, vertikální násobitel, invertování osy Y a zorné pole lze upravit v nastavení. Prohlížeč při spuštění hry zachytí kurzor. Ztráta fokusu okna vyvolá pauzu.

### Úlohy

| Úloha | Mechanika | Bodování |
| --- | --- | --- |
| Gridshot | Klikání na tři statické terče, které se po zásahu přesunou | 100 bodů za zásah |
| Tracking | Sledování pohyblivého terče se změnami směru | 100 bodů za sekundu na cíli |
| Micro-adjustments | Klikání na malé cíle ve větší vzdálenosti | 100 bodů za zásah |
| Six Dots | Výběr ze šesti malých terčů | 100 bodů za zásah |
| Vertical | Přeskoky mezi horní a dolní částí prostoru | 100 bodů za zásah |
| Wide Shift | Střídání stran a výšky terčů | 100 bodů za zásah |
| Drift | Klikání na tři pohyblivé cíle | 100 bodů za zásah |
| Infinity | Sledování terče po trajektorii ve tvaru ležaté osmičky | 100 bodů za sekundu na cíli |
| Zigzag | Sledování cíle s náhlými změnami vodorovného směru a rychlosti | 100 bodů za sekundu na cíli |

V klikacích úlohách se přesnost počítá jako počet zásahů dělený počtem kliknutí. U úloh se sledováním je to podíl času, kdy hráč současně drží tlačítko a míří na cíl.

### Playlisty a ranky

Šest playlistů skládá úlohy do sérií po třech kolech. Lze pokračovat na další úlohu, opakovat kolo nebo sérii opustit.

Rank se počítá samostatně pro každou úlohu podle skóre jednoho kola. Stupně Iron až Immortal mají tři divize. Radiant je samostatná nejvyšší hodnost. Bodové hranice jsou nastavené pro ForgeAim a nepředstavují hodnocení hráčského účtu ve Valorantu.

<a id="kapitola-3"></a>
## 3. Vizuální a zvukové řešení

### Vizuální pravidla

Aréna používá tmavé neutrální prostředí a kontrastní neonové cíle. Vybraná úloha určuje barvu terčů a doplňků rozhraní. V lobby se zobrazují jednoduché vlastní ikony úloh, náhled terče a osobní výsledky. Nastavení umožňuje měnit tvar, velikost, mezeru, tloušťku, průhlednost a barvu zaměřovače.

Scéna, ikony, panely, rankové odznaky a grafy jsou vytvořené z uzlů, GDScriptu a shaderů. Jde o první vlastní vizuální zpracování prototypu. Ruční koncepční skici zatím nejsou přiložené. Rankový přehled používá obrazový podklad dodaný zadavatelem.

### Zvuk

Při zásahu hra přehraje krátký procedurálně vytvořený tón. Hráč může nastavit jeho hlasitost a výšku. Hudba během herního kola není implementovaná, aby nepřekrývala zvuk zásahu. Pracovní hudební motiv do menu ani ručně nahraný zvuk zatím součástí projektu nejsou.

### Software a hardware

Pro vývoj a sestavení se používá Godot Engine 4.7.2. K hraní je potřeba počítač s myší a grafickým ovladačem podporujícím vykreslování Compatibility. Přesné minimální požadavky na výkon nebyly měřené.

<a id="kapitola-4"></a>
## 4. Architektura a ukládání

Soubor main.tscn spouští hlavní scénu. Skript main.gd spravuje obrazovky hry, herní kolo, cíle, skóre a ukládání dat. Další skripty oddělují kreslení zaměřovače, rankových odznaků, náhledů úloh, grafů a zvukové animace. Shadery zajišťují pozadí lobby a vizuální styl rozhraní.

Při zásahu se směr pohledu porovná s polohou každé koule. Klikací scénáře zaznamenávají zásahy a minutí. Sledovací scénáře každým snímkem vyhodnocují, zda zaměřovač zůstává na cíli. Výsledky dále ukládají šest desetisekundových úseků, aby šlo porovnat první a poslední část kola.

Každý výsledek obsahuje název režimu indexovaný jeho pořadím v projektu, skóre, přesnost, datum, údaje o zásazích a šest časových úseků. Při změně pořadí režimů je třeba zachovat kompatibilitu s již uloženou historií.

<a id="stav-alpha"></a>
## 5. Stav hratelného jádra Alpha

### Implementováno

- Spustitelná 3D aréna s kamerou a základní hratelnou smyčkou.
- Devět scénářů ve skupinách Basics, Flicking a Motion.
- Šest playlistů, pauza, dokončení kola a opakování úlohy.
- Výsledková obrazovka s přesností, skóre, rankem a grafy.
- Historie kol a předvoleb uložená lokálně.
- Lobby a rozhraní nastavení s náhledem.
- Procedurální zvuk zásahu a uživatelsky upravitelný zaměřovač.
- Připravený exportní profil pro webovou verzi.

### Zbývající práce pro prezentaci Alpha

- Ověřit bodové hranice a rychlosti terčů s hráči. Současné hodnoty jsou první návrh, ne výsledky uživatelského testování.
- Doplnit ruční skici nebo jejich digitální náhradu do příloh dokumentace.
- Zaznamenat pracovní hudební motiv a samostatný zvukový vzorek, pokud je vyžaduje prezentace projektu.
- Vyzkoušet sestavení na cílovém počítači a webový export v běžném prohlížeči.
- Nasbírat skutečné výsledky pro obě hypotézy. Testovací záznamy z vývoje se za uživatelský výzkum nepovažují.

<a id="kapitola-6"></a>
## 6. Milníky, ověření a hypotézy

### Fáze 1 — říjen až listopad 2026

| Položka | Stav |
| --- | --- |
| Volba enginu a 3D přístupu | Splněno, Godot 4 a 3D kamera |
| Základní herní koncepce a pravidla | Rozpracováno v této dokumentaci |
| Technologický prototyp míření a zásahů | Implementováno |
| Funkční menu a pracovní grafika | Implementováno, průběžně vylepšeno |
| Ruční skici a formální schválení koncepce | Zatím nedoloženo |

### Fáze 2 — prosinec 2026

| Položka | Stav |
| --- | --- |
| Hratelná smyčka | Implementována |
| Základní UI a výsledky | Implementováno |
| Vlastní vizuální prvky | Implementovány pomocí shaderů a skriptů |
| Pracovní odezva zásahu | Implementována procedurálně |
| Hudební motiv a nahraný zvuk | Zatím nedoloženo |
| Vyvážení úloh hráčským testováním | Zatím neověřeno |
| Průběžná dokumentace kapitol 1–6 | Zpracována v tomto souboru |

Kontrolní milník Alpha lze předvést na desktopu spuštěním projektu v Godotu. Zásah se vyhodnocuje matematickým testem zamíření a rozměru cíle. Projekt tedy obsahuje funkční detekci zásahu, ne fyzikální kolizní systém.

### Hypotézy po releasu

1. **Náročnost režimů.** Micro-adjustments bude mít nižší průměrnou přesnost než Gridshot. Pro ověření je třeba porovnat skutečné výsledky stejné skupiny hráčů, ideálně při stejném počtu kol.
2. **Časový stres.** Přesnost v posledních deseti sekundách bude nižší než v první polovině kola. Výsledková obrazovka a historie zobrazují obě období. Pro výpočet je potřeba dostatek pokusů a zaznamenání počtu kliknutí v obou intervalech.

Dosavadní implementace umožňuje hypotézy měřit. Sama o sobě je nepotvrzuje ani nevyvrací.

---

[↑ Zpět na začátek](#forgeaim-dokumentace) · [← Zpět na rozcestník](README.md)
