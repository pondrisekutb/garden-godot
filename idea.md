# Garden

## Základní popis hry

Garden je ekonomická farmářská hra založená na správě prostoru, času a rizika.

Hráč začíná s malou zahradou o velikosti 4x4 polí a omezeným množstvím peněz. Pomocí pěstování květin získává další kapitál a zkušenosti (XP), které mu umožňují rozšiřovat pole a přijímat zajímavější výzvy.

Základní myšlenkou hry není pouze maximalizace zisku, ale neustálé rozhodování mezi:

* rychlým výdělkem,
* dlouhodobými investicemi,
* rozšiřováním zahrady,
* a riskantními farmářskými zakázkami.

---

# Smyčka hry

1. Vyběr květiny v rozmezí našeho aktuálního rozpočtu.
2. Zasazení na poli.
3. Čekání, než nám květiny vyrostou.
4. Sklízení pole, jinak nám kytky mohou shnít.
5. Za sklizení získáme peníze a XP.
6. Investovat lze do dražších květin, které ale trvají na pěstování déle nebo na rozšíření pole.
7. Kazdou chvíli se objevují výzvy od okolních Farmářů, kteří potřebují nějakou tu květinu - nabídnou čas, množství, typ kytky, ale i pokutu za nestihnutí výzvy!
8. Pokud se dostanete do dluhové pasti, můžete v rámci výzvy prodat Farmáři část svého pole.
9. Opakujeme.

Každé rozhodnutí ovlivňuje rychlost růstu ekonomiky hráče.

---

# Pole

- Hráč vlastní čtvercovou zahradu.
    - Počáteční velikost:
        - 4x4 = 16 polí
        - Minimální velikost je 2x2
        - Maximální velikost není stanovená (limity HW).
- Každé pole může obsahovat maximálně jednu květinu.
- Na obsazené pole nelze sázet další rostlinu.
- Velikost zahrady není pevná a může se během hry měnit pomocí farmářských nabídek.

---

# Sázení

Každá květina má:

* pořizovací cenu,
* dobu růstu,
* výsledný zisk.

| Květina     | Cena | Výdělek | Růst |
| ----------- | ---- | ------  | ---- |
| Sedmikráska | 10   | 25      | 5s   |
| Narcis      | 15   | 40      | 8s   |
| Tulipán     | 40   | 120     | 20s  |
| Sluncovka   | 60   | 200     | 30s  |
| Lavandule   | 80   | 280     | 40s  |
| Růže        | 150  | 600     | 90s  |
| Orchidej    | 250  | 1100    | 150s |
| Slunečnice  | 400  | 2000    | 300s |

---

# Sklízení

Po dokončení růstu je květina připravena ke sklizni.

Pokud ji hráč sklidí:
* získá výdělek
* získá XP.

XP jsou náhodně generovány:
- 1 až 10 XP

Pokud květina zůstane na poli déle než 12 sekund po dokončení růstu:
* shnije
* hráč ztrácí investované peníze
* nezíská profit
* nezíská XP

To vytváří tlak na správu větších zahrad.

---

# Kamera

Kamera je plně pohyblivá.

Pohyb:
* držení pravého tlačítka myši,
* následné tažení myši.

---

# Výběr květiny

UI obsahuje:
* obrázek květiny,
* název,
* cenu,
* profit.

Přepínání klávesami (výběr květiny):
* levá šipka,
* pravá šipka,

Přepínání v UI (výběr květiny):
* tlačítka v pravém dolním rohu.

Vybraná květina se používá při sázení.

---

# Výzvy farmáře

- Každých 30 sekund vznikne nová náhodná nabídka farmáře.
- Nabídka se zobrazí v horní části obrazovky.
- Obsahuje:
    * portrét farmáře,
    * popis nabídky,
    * tlačítko pro přijetí.
- Hráč má 10 sekund na rozhodnutí.
- Pokud nabídku nepřijme:
    * automaticky zmizí.

Ve stejný okamžik může být aktivní pouze jedna nabídka.

---

# Výzva: Nabídka na rozšíření zahrady

- Farmář nabídne rozšíření zahrady.
- Požadavky:
    * určitý počet XP,
    * finanční cena.
- Velikost rozšíření:
    - +1 až +3 řádky/sloupce
    - Příklad: 10x10 → 13x13 (+3)
- Podmínka:
    - Na zahradě nesmí být žádná zasazená květina.

---

# Výzva: Prodej části zahrady

- Farmář nabídne odkup části pozemku.
- Hráč okamžitě získá peníze.
- Zahrada se zmenší o:
    - 1 až 4 řádky/sloupce
    - Příklad: 8x8 → 5x5 (-3)
- Podmínka:
    - Na zahradě nesmí být žádná aktivní květina.
    - Minimální velikost zahrady: 2x2 (poté už se negeneruje nabídka na odkup)

Tato nabídka umožňuje rychle získat kapitál za cenu budoucí produkce.

---

# Výzva: Kontrakt s farmářem

- Nejrizikovější a nejvýnosnější mechanika hry.
- Farmář chce dodat konkrétní druh květiny.
- Generuje se:
    * typ květiny,
    * požadovaný počet kusů,
    * časový limit,
    * odměna,
    * pokuta.

## Kvantita
- Minimálně: 3 kusy
- Maximálně: grid² (velikost pole)
    - Příklad: 4x4 zahrada, maximálně 16 kusů (4²)

---

## Časové rozmezí
- Náhodně: 15–60 sekund

---

## Odměna
- Náhodně: 100–600 $

---

## Pokuta
- Pokud hráč kontrakt nesplní:
    - 10–30 % aktuálního kapitálu
- Pokuta se počítá z peněz, které hráč vlastní v okamžiku neúspěchu.

---

## Omezení po dobu přijaté výzvy:

- Po dobu kontraktu:
    * hráč může sklízet pouze požadovanou květinu,
    * ostatní plodiny nelze sklízet,
    * za vypěstované kontraktní květiny nedostává běžný profit.
- Veškerá produkce putuje farmáři.
- Po úspěšném splnění:
    * farmář vyplatí sjednanou odměnu.

# XP vs Peníze

XP jsou potřebné pro růst zahrady.

Peníze umožňují nakupovat dražší květiny.

Hráč musí balancovat oba zdroje.

---

# Malá vs Velká Zahrada

- Malá zahrada:
    * snadná správa,
    * méně chyb.

- Velká zahrada:
    * vyšší produkce,
    * vyšší riziko shnití květin,
    * náročnější logistika.

---

# Smysl hry

Garden je hra o postupném budování stále větší zahrady, kde se jednoduché klikání na začátku postupně mění v management času, prostoru a rizika.

Každá nová investice zvyšuje potenciální zisk, ale zároveň zvyšuje šanci na chybu.

Hráč by měl neustále přemýšlet:

"Zvládnu další rozšíření zahrady, nebo už jsem na hraně svých možností?"
