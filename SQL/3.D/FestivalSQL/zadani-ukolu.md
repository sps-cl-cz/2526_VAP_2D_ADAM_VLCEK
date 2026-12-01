# SQL Hlavolam 2: Hromadná otrava na hudebním festivalu

## 1. Hlavní úkol

Na letním hudebním festivalu došlo k hromadné otravě jídlem. Pomocí **15 provázaných SQL úkolů** rozdělených do 3 částí analyzujte záznamy ze zdravotního stanu, platby čipovými náramky, receptury stánků a závozy dodavatelů tak, abyste jednoznačně odhalili **závadnou šarži suroviny, jejího dodavatele i viníka v dodavatelském řetězci**.

Každý úkol realizujte jako pojmenované **zobrazení (`VIEW`)** v databázi **`FestivalSQL`** (MS SQL Server / SSMS). Pozdější úkoly přímo staví na dříve vytvořených zobrazeních.

---

## 2. Pokyny k řešení a testovací aplikaci

* **Tvorba zobrazení (`VIEW`):** Pro každý úkol vytvořte v databázi `FestivalSQL` zobrazení s přesně zadaným názvem (např. `CREATE OR ALTER VIEW v01_otravy_pacienti AS SELECT ...;`). Použití `CREATE OR ALTER VIEW` umožňuje zobrazení při ladění snadno přepisovat.
* **Ověřování v aplikaci:** Testovací aplikace sama zkontroluje, zda zobrazení v databázi existuje, načte jeho výsledek a porovná **vrácená data a pořadí sloupců**.
  * Na přesných názvech sloupců (`AS ...`) při ověřování nezáleží, ale v MS SQL Serveru musí mít každý agregovaný nebo vypočtený sloupec v `VIEW` svůj alias – doporučujeme použít názvy uvedené v zadání, aby se vám na ně snadno navazovalo v dalších úkolech.
  * V MS SQL Serveru není `ORDER BY` uvnitř `CREATE VIEW` povoleno (s výjimkou dotazů s `SELECT TOP N`). Aplikace proto pořadí řádků nekontroluje.
* **Konvence v databázi:**
  * Datové typy času jsou `DATETIME2(0)` a `DATE`; pro výpočet inkubační doby použijte funkci `DATEDIFF(MINUTE, zacatek, konec)`.
  * Kódové hodnoty (např. `'otrava_jidlem'`, `'stredni'`, `'tezka'`, `'hlavni'`, `'snack'`) jsou bez diakritiky a malými písmeny.
  * Více tabulek obsahuje sloupec `nazev` (`stanky`, `jidla`, `suroviny`, `dodavatele`) – při spojování používejte aliasy tabulek a jednoznačné aliasy výstupních sloupců (např. `s.nazev AS nazev_stanku`).

---

## 3. Databázové schéma

| Tabulka | Sloupce | Popis a povolené hodnoty |
| :--- | :--- | :--- |
| **`navstevnici`** | `id_navstevnika` (PK), `jmeno`, `prijmeni`, `vek`, `mesto`, `typ_vstupenky` | Registrovaní návštěvníci (`typ_vstupenky`: `'jednodenni'`, `'tridenni'`, `'vip'`) |
| **`naramky`** | `id_naramku` (PK), `kod_naramku`, `id_navstevnika` (FK, může být `NULL`), `zustatek_kc`, `stav` | Čipové náramky (`stav`: `'aktivni'`, `'ztraceny'`, `'neprirazeny'`) |
| **`zdravotni_hlaseni`** | `id_hlaseni` (PK), `id_navstevnika` (FK), `cas_prichodu`, `diagnoza`, `zavaznost`, `poznamka` | Hlášení ze zdravotního stanu (`diagnoza`: `'otrava_jidlem'`, `'upal'`, `'uraz'`, `'alergie'`, `'dehydratace'`; `zavaznost`: `'lehka'`, `'stredni'`, `'tezka'`) |
| **`stanky`** | `id_stanku` (PK), `nazev`, `zona`, `typ_kuchyne` | Gastro stánky v areálu (`zona`: `'Hlavni_stage'`, `'Chill_zona'`, `'Stanove_mestecko'`, `'VIP_zona'`) |
| **`jidla`** | `id_jidla` (PK), `id_stanku` (FK), `nazev`, `cena_kc`, `kategorie` | Nabídka stánků (`kategorie`: `'hlavni'`, `'snack'`, `'dezert'`, `'napoj'`) |
| **`platby`** | `id_platby` (PK), `id_naramku` (FK), `id_jidla` (FK), `cas_platby`, `mnozstvi`, `castka_kc` | Nákupy čipovým náramkem u stánků |
| **`suroviny`** | `id_suroviny` (PK), `nazev`, `kategorie`, `max_teplota_c` | Katalog surovin včetně max. povolené přepravní teploty ve °C (`kategorie`: `'maso'`, `'mlecne'`, `'omacky'`, `'zelenina'`, `'pecivo'`) |
| **`receptury`** | `id_jidla` (PK, FK), `id_suroviny` (PK, FK), `mnozstvi_g` | Vazební tabulka `M:N` – suroviny obsažené v jednotlivých jídlech |
| **`dodavatele`** | `id_dodavatele` (PK), `nazev`, `mesto`, `odpovedna_osoba`, `telefon` | Dodavatelé surovin a jejich odpovědné osoby |
| **`sarze_surovin`** | `id_sarze` (PK), `kod_sarze`, `id_suroviny` (FK), `id_dodavatele` (FK), `datum_vyroby`, `datum_spotreby` | Výrobní šarže surovin od dodavatelů |
| **`dodavky_stanky`** | `id_dodavky` (PK), `id_sarze` (FK), `id_stanku` (FK), `cas_dodani`, `teplota_dodani_c`, `ridic` | Závozy šarží na stánky včetně naměřené teploty při převzetí (°C) a jména řidiče |

---

## 4. Seznam úkolů

### Část 1: Zdravotní stan a rizikové nákupy

#### Úkol 1: Případy otravy jídlem
* **Název zobrazení:** `v01_otravy_pacienti`
* **Cíl:** Vyčlenit ze všech záznamů zdravotního stanu pouze hlášení týkající se středně těžké a těžké otravy jídlem.
* **Zadání:** Z tabulky `zdravotni_hlaseni` vyberte všechna hlášení, u kterých sloupec `diagnoza` začíná textem `'otrava'` (`LIKE 'otrava%'`) a zároveň má sloupec `zavaznost` hodnotu `'stredni'` nebo `'tezka'`.
* **Očekávané sloupce (v pořadí):** `id_hlaseni`, `id_navstevnika`, `cas_prichodu`, `zavaznost`
* **Využití dále:** Toto zobrazení tvoří seznam sledovaných pacientů pro Úkoly 2 a 4.

---

#### Úkol 2: Rozsah a časové okno epidemie
* **Název zobrazení:** `v02_casove_okno_epidemie`
* **Cíl:** Zjistit celkový počet případů otravy z Úkolu 1 a určit přesný čas začátku a konce jejich příchodů do zdravotního stanu.
* **Zadání:** Nad zobrazením `v01_otravy_pacienti` spočítejte celkový počet všech záznamů (`COUNT(*)`), nejčasnější čas příchodu (`MIN(cas_prichodu)`) a nejpozdější čas příchodu (`MAX(cas_prichodu)`). Zobrazení vrátí právě jeden souhrnný řádek.
* **Očekávané sloupce (v pořadí):** `pocet_pripadu`, `prvni_prichod`, `posledni_prichod`

---

#### Úkol 3: Audit evidence čipových náramků
* **Název zobrazení:** `v03_audit_naramku`
* **Cíl:** Prověřit úplnost párování mezi návštěvníky a čipovými náramky před zahájením analýzy plateb.
* **Zadání:** Proveďte úplné spojení (`FULL OUTER JOIN`) tabulek `navstevnici` a `naramky` podle `id_navstevnika`. Zobrazte **pouze nesrovnalosti** – tedy návštěvníky bez přiřazeného náramku (`id_naramku IS NULL`) a náramky bez přiřazeného návštěvníka (`id_navstevnika IS NULL`).
* **Očekávané sloupce (v pořadí):** `id_navstevnika`, `jmeno`, `prijmeni`, `id_naramku`, `kod_naramku`, `stav`

---

#### Úkol 4: Nákupy pacientů v inkubační době
* **Název zobrazení:** `v04_nakupy_v_inkubacni_dobe`
* **Cíl:** Najít všechny nákupy jídla, které pacienti z Úkolu 1 provedli v pravděpodobné inkubační době (2 až 6 hodin před vyhledáním lékařské pomoci).
* **Zadání:** Propojte zobrazení `v01_otravy_pacienti` s tabulkami `naramky`, `platby` a `jidla` (pomocí `INNER JOIN`). Zahrňte pouze nákupy jídel z kategorií `'hlavni'` nebo `'snack'`, u kterých rozdíl v minutách mezi časem zaplacení (`platby.cas_platby`) a časem příchodu do zdravotního stanu (`v01_otravy_pacienti.cas_prichodu`) leží v intervalu **120 až 360 minut včetně** (`DATEDIFF(MINUTE, cas_platby, cas_prichodu) BETWEEN 120 AND 360`). Vypište i samotnou inkubační dobu v minutách.
* **Očekávané sloupce (v pořadí):** `id_navstevnika`, `id_jidla`, `id_stanku`, `cas_platby`, `cas_prichodu`, `mnozstvi`, `inkubacni_doba_min`
* **Využití dále:** Klíčový podklad pro identifikaci podezřelých jídel a stánků v Úkolech 5, 6 a 8.

---

#### Úkol 5: Pět nejpodezřelejších jídel
* **Název zobrazení:** `v05_top_podezrela_jidla`
* **Cíl:** Získat rychlý přehled 5 jídel, která jedlo v inkubační době nejvíce nemocných návštěvníků, a zjistit jejich průměrnou inkubační dobu.
* **Zadání:** Propojte zobrazení `v04_nakupy_v_inkubacni_dobe` s tabulkami `jidla` a `stanky`. Pro každé jídlo spočítejte počet **různých** nemocných návštěvníků (`COUNT(DISTINCT id_navstevnika)`) a průměrnou inkubační dobu v minutách (`AVG(CAST(inkubacni_doba_min AS DECIMAL(10, 2)))`). Pomocí `SELECT TOP 5` a `ORDER BY` vyberte 5 jídel s nejvyšším počtem nemocných návštěvníků (při shodě podle `id_jidla ASC`).
* **Očekávané sloupce (v pořadí):** `id_jidla`, `nazev_jidla`, `nazev_stanku`, `pocet_nemocnych`, `prumerna_inkubace_min`
* *Tip:* Funkce `AVG` nad celým číslem v MS SQL Serveru provádí celočíselné dělení – přetypujte proto `inkubacni_doba_min` na `DECIMAL` nebo `FLOAT`. `ORDER BY` je zde uvnitř `CREATE VIEW` povoleno právě díky `SELECT TOP 5`.

---

### Část 2: Postižené stánky, receptury a společná surovina

#### Úkol 6: Postižené (rizikové) stánky
* **Název zobrazení:** `v06_rizikove_stanky`
* **Cíl:** Určit gastro stánky, u kterých v inkubační době nakupoval statisticky významný počet nemocných návštěvníků.
* **Zadání:** Propojte zobrazení `v04_nakupy_v_inkubacni_dobe` s tabulkou `stanky`. Pro každý stánek spočítejte počet **různých** nemocných návštěvníků (`COUNT(DISTINCT id_navstevnika)`) a celkový počet porcí zakoupených těmito návštěvníky (`SUM(mnozstvi)`). Pomocí `HAVING` zobrazte pouze stánky, u kterých onemocnělo **alespoň 10 různých návštěvníků** (`>= 10`).
* **Očekávané sloupce (v pořadí):** `id_stanku`, `nazev_stanku`, `zona`, `pocet_nemocnych`, `celkem_porci`
* **Využití dále:** Tento seznam postižených stánků přímo využijete v Úkolech 7, 8, 10 a 11.

---

#### Úkol 7: Nezasažené (bezpečné) stánky
* **Název zobrazení:** `v07_bezpecne_stanky`
* **Cíl:** Oddělit stánky, u kterých k hromadné otravě nedošlo, aby bylo možné později vyloučit nezávadné šarže surovin.
* **Zadání:** Pomocí `RIGHT JOIN` napojte zobrazení `v06_rizikove_stanky` (vlevo) na tabulku `stanky` (vpravo) podle `id_stanku`. Vypište **pouze ty stánky**, které se v `v06_rizikove_stanky` vůbec nevyskytují (`id_stanku` z `v06_rizikove_stanky` je `NULL`).
* **Očekávané sloupce (v pořadí):** `id_stanku`, `nazev_stanku`, `zona`
* **Využití dále:** Seznam bezpečných stánků využijete v Úkolu 13 k vyloučení nezávadných šarží.

---

#### Úkol 8: Nadprůměrně riziková jídla na postižených stáncích
* **Název zobrazení:** `v08_nadprumerna_jidla`
* **Cíl:** Na postižených stáncích odlišit konkrétní podezřelá jídla od ostatního sortimentu téhož stánku.
* **Zadání:** Propojte `v04_nakupy_v_inkubacni_dobe`, `v06_rizikove_stanky` a `jidla`, abyste uvažovali pouze jídla prodávaná na postižených stáncích (ke kterým existuje alespoň jeden nákup v `v04_nakupy_v_inkubacni_dobe`). Pro každé takové jídlo spočítejte počet různých nemocných návštěvníků (`COUNT(DISTINCT id_navstevnika)`). Pomocí skalárního poddotazu v `HAVING` vyberte pouze jídla, jejichž počet nemocných je **ostře větší (`>`)** než průměr (`AVG`) těchto počtů napříč všemi jídly z postižených stánků.
* **Očekávané sloupce (v pořadí):** `id_jidla`, `nazev_jidla`, `id_stanku`, `pocet_nemocnych`
* *Tip:* V poddotazu vypočtěte `AVG` z odvozené tabulky obsahující `COUNT(DISTINCT id_navstevnika)` za každé jídlo na postižených stáncích (pro přesný průměr přetypujte počet na `FLOAT` nebo `DECIMAL`).
* **Využití dále:** Výsledný seznam hlavních podezřelých jídel přímo použijete v Úkolu 9.

---

#### Úkol 9: Společná surovina podezřelých jídel
* **Název zobrazení:** `v09_spolecna_surovina`
* **Cíl:** Z receptur odhalit surovinu, která spojuje všechna podezřelá jídla z Úkolu 8 napříč postiženými stánky.
* **Zadání:** Propojte zobrazení `v08_nadprumerna_jidla` s tabulkami `receptury` a `suroviny`. Pro každou surovinu spočítejte, v kolika různých jídlech z `v08_nadprumerna_jidla` se vyskytuje (`COUNT(DISTINCT id_jidla)`). Pomocí `HAVING` a poddotazu `(SELECT COUNT(*) FROM v08_nadprumerna_jidla)` vyberte pouze suroviny obsažené ve **všech** podezřelých jídlech.
* **Očekávané sloupce (v pořadí):** `id_suroviny`, `nazev_suroviny`, `kategorie`, `max_teplota_c`, `pocet_jidel`
* **Využití dále:** Odhalená riziková surovina a její `max_teplota_c` přímo vstupují do Úkolů 10, 12 a 14.

---

#### Úkol 10: Matice dodávek šarží na postižené stánky
* **Název zobrazení:** `v10_matice_stanky_sarze`
* **Cíl:** Získat přehlednou matici, kolikrát byla každá šarže podezřelé suroviny dodána na každý z postižených stánků.
* **Zadání:** Pomocí `CROSS JOIN` vytvořte všechny kombinace **postižených stánků** (`v06_rizikove_stanky`) a všech **šarží podezřelé suroviny** (tabulka `sarze_surovin` propojená přes `INNER JOIN` s `v09_spolecna_surovina`). Ke každé dvojici *(stánek × šarže)* doplňte pomocí `LEFT JOIN` na `dodavky_stanky` celkový počet uskutečněných dodávek (`COUNT(d.id_dodavky)`). U kombinací bez dodávky se musí zobrazit `0`.
* **Očekávané sloupce (v pořadí):** `id_stanku`, `nazev_stanku`, `id_sarze`, `kod_sarze`, `pocet_dodavek`
* *Tip:* Aby se u kombinací bez dodávky zobrazila `0` místo `1`, počítejte konkrétní sloupec `COUNT(d.id_dodavky)` nikoliv `COUNT(*)`.
* **Využití dále:** Tato matice slouží jako přímý vstup pro Úkol 11.

---

### Část 3: Závadná šarže a viník v dodavatelském řetězci

#### Úkol 11: Kandidátní šarže na všech postižených stáncích
* **Název zobrazení:** `v11_kandidatni_sarze`
* **Cíl:** Zúžit hledání jen na ty šarže podezřelé suroviny, které se skutečně dostaly na všechny postižené stánky.
* **Zadání:** Použijte zobrazení `v10_matice_stanky_sarze`. Vyfiltrujte pouze řádky, kde `pocet_dodavek > 0`, seskupte podle šarže (`id_sarze`, `kod_sarze`) a spočítejte, na kolik postižených stánků byla šarže dodána (`COUNT(*)`). Pomocí `HAVING` a poddotazu `(SELECT COUNT(*) FROM v06_rizikove_stanky)` vyberte pouze šarže dodané na **všechny** postižené stánky.
* **Očekávané sloupce (v pořadí):** `id_sarze`, `kod_sarze`, `pocet_postizenych_stanku`
* **Využití dále:** Výsledné kandidátní šarže prověříte z pohledu teploty v Úkolu 12 a proti bezpečným stánkům v Úkolu 13.

---

#### Úkol 12: Dodávky s porušením teplotního řetězce
* **Název zobrazení:** `v12_poruseni_teploty`
* **Cíl:** Ověřit, u kterých dodávek kandidátních šarží byla při předání překročena maximální povolená teplota suroviny, a zjistit jméno řidiče.
* **Zadání:** Propojte `v11_kandidatni_sarze`, `dodavky_stanky`, `sarze_surovin` a `v09_spolecna_surovina`. Vypište pouze ty dodávky kandidátních šarží, u kterých naměřená teplota při dodání (`teplota_dodani_c`) **ostře překročila (`>`)** maximální povolenou teplotu suroviny (`max_teplota_c`).
* **Očekávané sloupce (v pořadí):** `id_dodavky`, `id_sarze`, `kod_sarze`, `id_stanku`, `cas_dodani`, `teplota_dodani_c`, `max_teplota_c`, `ridic`
* **Využití dále:** Spojuje konkrétní šarži s prokázaným porušením teploty a konkrétním řidičem pro Úkol 15.

---

#### Úkol 13: Určení jediné závadné šarže
* **Název zobrazení:** `v13_zavadna_sarze`
* **Cíl:** Vyloučit z kandidátních šarží ty, které byly dodány i na bezpečné stánky (kde nikdo neonemocněl), a jednoznačně určit závadnou šarži.
* **Zadání:** Z kandidátních šarží (`v11_kandidatni_sarze`) vyberte pouze ty, které **nebyly nikdy dodány** na žádný z bezpečných stánků (`v07_bezpecne_stanky`). Použijte `LEFT JOIN` na dodávky pro bezpečné stánky s podmínkou `IS NULL`.
* **Očekávané sloupce (v pořadí):** `id_sarze`, `kod_sarze`
* *Tip:* Dodávky na bezpečné stánky si před `LEFT JOIN` připravte v poddotazu (`SELECT DISTINCT d.id_sarze FROM dodavky_stanky d INNER JOIN v07_bezpecne_stanky b ON d.id_stanku = b.id_stanku`).
* **Využití dále:** Jednoznačně určenou závadnou šarži přímo použijete ve finálním Úkolu 15.

---

#### Úkol 14: Řidiči s překročením teplotního limitu
* **Název zobrazení:** `v14_problematicti_ridici`
* **Cíl:** Prověřit teplotní statistiky všech řidičů, kteří na festival rozváželi podezřelou surovinu, a zjistit, kdo porušil chladicí řetězec.
* **Zadání:** Propojte `dodavky_stanky`, `sarze_surovin` a `v09_spolecna_surovina` (zahrňte všechny dodávky podezřelé suroviny na festival). Pro každého řidiče (`ridic`) spočítejte celkový počet dodávek této suroviny (`COUNT(*)`), průměrnou naměřenou teplotu dodání (`AVG(teplota_dodani_c)`) a nejvyšší naměřenou teplotu (`MAX(teplota_dodani_c)`). Pomocí `HAVING` zobrazte pouze řidiče, jejichž nejvyšší naměřená teplota ostře překročila maximální povolenou teplotu suroviny (`MAX(teplota_dodani_c) > MAX(max_teplota_c)`).
* **Očekávané sloupce (v pořadí):** `ridic`, `pocet_dodavek`, `prumerna_teplota_c`, `max_teplota_c`

---

#### Úkol 15: Závěrečný protokol – závadná šarže a viník
* **Název zobrazení:** `v15_vysledek_vysetrovani`
* **Cíl:** Vytvořit finální přehled pro hygienickou stanici a pořadatele festivalu, který jednoznačně označí závadnou šarži, dodavatele i odpovědného řidiče.
* **Zadání:** Propojte zobrazení `v13_zavadna_sarze`, `v12_poruseni_teploty` a tabulky `sarze_surovin`, `suroviny` a `dodavatele`. Seskupte záznamy podle kódu šarže, názvu suroviny, názvu dodavatele, odpovědné osoby dodavatele a jména řidiče a dopočítejte nejvyšší naměřenou teplotu při dodání (`MAX(teplota_dodani_c)`). Výsledkem bude právě **1 řádek**.
* **Očekávané sloupce (v pořadí):** `kod_sarze`, `nazev_suroviny`, `nazev_dodavatele`, `odpovedna_osoba`, `ridic`, `max_teplota_dodani_c`

---

## 5. Přehled pokrytí SQL konstrukcí (pro učitele)

| SQL konstrukce | Úkoly (`VIEW`) |
| :--- | :--- |
| `CREATE VIEW` / `CREATE OR ALTER VIEW` | 1–15 |
| `SELECT`, `WHERE` | 1–15 |
| `LIKE` | 1 |
| `DATEDIFF` (práce s časem / inkubační doba) | 4 |
| `TOP` + `ORDER BY` | 5 |
| `INNER JOIN` a vícenásobný `JOIN` | 4, 5, 6, 8, 9, 10, 12, 14, 15 |
| `LEFT JOIN` | 10, 13 |
| `RIGHT JOIN` | 7 |
| `FULL OUTER JOIN` | 3 |
| `CROSS JOIN` | 10 |
| `GROUP BY` | 5, 6, 8, 9, 10, 11, 14, 15 |
| `HAVING` | 6, 8, 9, 11, 14 |
| `COUNT` (včetně `COUNT(DISTINCT ...)`) | 2, 5, 6, 8, 9, 10, 11, 14 |
| `SUM` | 6 |
| `AVG` | 5, 8, 14 |
| `MIN`, `MAX` | 2, 14, 15 |
| Poddotazy (skalární, odvozené tabulky) | 8, 9, 11, 13 |
