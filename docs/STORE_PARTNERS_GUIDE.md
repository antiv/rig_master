# RigMaster — Vodič za Regionalne Prodavnice, Affiliate i B2B Partnere

**Grana:** `feature/store-partners`  
**Datum:** Decembar 2026  
**Namena:** Kompletno uputstvo za rad sa regionalnim muzičkim prodavnicama, uključivanje/isključivanje zona bez novog izdanja aplikacije, rad sa katalozima i cenama, uslove affiliate programa (Thomann, Reverb, Sweetwater) i poresko/bankarsko postupanje u Srbiji.

---

## 1. Kako sistem funkcioniše (Arhitektura)

RigMaster podržava prikaz diskretnih, nenametljivih linkova ka partnerskim muzičkim prodavnicama na **dva mesta u aplikaciji**:
1. **Katalog opreme (`Dodaj u opremu`):** na svakoj stavci kataloga stoji diskretan link (*„Pogledaj cenu (Thomann)“* ili tačna cena npr. *„Partner Shop RS • 14.990 RSD“*).
2. **Ekran preseta (`Podešavanje opreme` → kartica „Upotpuni svoj ton“):** prikazuje se na dnu ekrana **isključivo ako korisniku u garaži nedostaje ključna pedala** (Overdrive/Distortion, Delay ili Reverb) za datu pesmu. Prikazuje 1–2 preporučene pedale, cenu (ako je zadata) i klikabilni **kupon kod** (npr. `5% popusta: RIGMASTER5`).

### Ključne tehničke karakteristike
- **Nulto opterećenje AI tokena:** Katalog prodavnice i `partners.json` **nikada se ne šalju AI modelu**. AI i dalje dobija samo opremu iz korisnikove garaže.
- **100% daljinska kontrola bez novog builda:** Aplikacija jednom u 12h u pozadini povlači jedan mali JSON fajl sa:
  ```
  https://antonijevic.rs/rigmaster/partners.json
  ```
  *(Može se promeniti pri buildu pomoću `--dart-define=PARTNER_CONFIG_URL=...`.)*
- **Bezbedno za offline i pre odobrenja partnera:** Podrazumevano su **sve zone isključene (`enabled: false`)**. Dok ne okačiš `partners.json` ili dok su zone `false`, u aplikaciji se **nigde ne prikazuje nijedan link** niti prekidač tržišta.
- **Automatski UTM tagovi:** Svaki izlazni link automatski dobija:
  `utm_source=rigmaster&utm_medium=app&utm_campaign=preset_upgrade` (ili `catalog_browse`), tako da svaka prodavnica u svom Google Analytics-u transparentno vidi klikove iz RigMastera.
- **Keširanje:** Uspešan `HTTP 200` odgovor se kešira lokalno 12 sati (`SharedPreferences`). Ako fajl još ne postoji (`404`), ne kešira se neuspeh — čim ga okačiš na server, aplikacija ga preuzima pri sledećem pokretanju.

---

## 2. Zone, tržišta i uključivanje prodavnica jedna po jedna

Aplikacija automatski određuje tržište korisnika bez ikakvih dodatnih dozvola (iz `locale.countryCode` uređaja, sa fallback-om na jezik aplikacije):

| Kod zone | Koje države pokriva | Podrazumevani partner | Preporuka upotrebe |
|---|---|---|---|
| **`EU`** | Sve evropske države (DE, FR, IT, PL, UK/GB, SE, ES, NL, RO, DK, BE, CZ, HU, AT, CH, HR, SI, BA, MK, BG, GR, PT, NO, FI, IE, SK...) | **Thomann** | **Prioritet #1** — pokriva ~42% trenutnih instalacija jednim nalogom |
| **`RS`** | Srbija | Lokalni RS partner (ili Thomann EU→RS) | Za B2B dogovor sa domaćom prodavnicom (kupon kod + RSD cene) |
| **`US`** | SAD i Portoriko (`US`, `PR`) | **Sweetwater** | Samo za SAD (Sweetwater ne šalje lako van SAD-a) |
| **`GLOBAL`** | Latinska Amerika (MX, BR, CL, AR, PE, CO...), Kanada, Australija, Filipini, Indija, Azija i ostatak sveta | **Reverb** | **Prioritet #2** — globalna dostava, nova i polovna oprema |
| **Pojedinačna država** *(npr. `GB`, `PL`, `DE`, `CH`)* | Konkretan ISO-2 kod države | Bilo koji partner | Ako želiš posebnu valutu (`£`, `zł`, `CHF`) ili lokalnu radnju za jednu državu |

### Pravilo prikazivanja za neaktivne zone
- Ako je zona eksplicitno `"enabled": false` (npr. `"US": {"enabled": false}`), korisnici u toj zoni **ne vide nikakve linkove** (ne preusmeravaju se na tuđu prodavnicu).
- Sekcija **Tržište prodavnice opreme (`Auto | ...`)** u ekranu *O aplikaciji* prikazuje se **samo kada je bar jedna zona uključena**, i nudi isključivo aktivne zone.

### Kako uključuješ / isključuješ prodavnicu (korak po korak)
1. Pripremi fajl `partners.json` na osnovu šablona `marketing/partners.example.json`.
2. Za prodavnicu koju želiš da uključiš upiši `"enabled": true` i njen affiliate/shop URL.
3. Za sve ostale zone ostavi `"enabled": false`.
4. Otpremi fajl na: `https://antonijevic.rs/rigmaster/partners.json`.
5. Za isključivanje prodavnice u bilo kom trenutku: promeni `"enabled": false` u `partners.json` (u roku od 12h sve aplikacije gase linkove za tu zonu).

---

## 3. Primer kompletnog `partners.json` fajla

```json
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-11T18:00:00Z",
  "markets": {
    "EU": {
      "storeName": "Thomann",
      "tagline": "Europe's largest music store",
      "searchUrlTemplate": "https://www.thomann.de/intl/search_dir.html?sw={query}&affid=TVOJ_AFFID",
      "enabled": true,
      "itemOverrides": {
        "pdl_ibanez_ts9": {
          "url": "https://www.thomann.de/intl/ibanez_ts9.htm?affid=TVOJ_AFFID",
          "priceText": "€139",
          "inStock": true
        }
      }
    },
    "RS": {
      "storeName": "Naziv Domaće Radnje",
      "tagline": "Zvanični partner za Srbiju",
      "couponCode": "RIGMASTER5",
      "couponLabel": "5% popusta",
      "searchUrlTemplate": "https://radnja.rs/pretraga?q={query}",
      "enabled": false,
      "itemOverrides": {
        "pdl_ibanez_ts9": {
          "url": "https://radnja.rs/proizvod/ibanez-ts9",
          "priceText": "14.990 RSD",
          "inStock": true
        },
        "amp_boss_katana": {
          "url": "https://radnja.rs/proizvod/boss-katana-50-gen-3",
          "priceText": "37.900 RSD",
          "inStock": true
        }
      }
    },
    "US": {
      "storeName": "Sweetwater",
      "searchUrlTemplate": "https://www.sweetwater.com/store/search?s={query}",
      "enabled": false
    },
    "GLOBAL": {
      "storeName": "Reverb",
      "searchUrlTemplate": "https://reverb.com/marketplace?query={query}",
      "enabled": false
    }
  }
}
```

### Prikaz cena i valuta
- Polje `priceText` je slobodan tekst — prikazuje tačno onu valutu koju upišeš (`14.990 RSD`, `€139`, `$119`, `£119`, `599 zł`).
- Ako `priceText` nije unet (kada koristiš samo `searchUrlTemplate` bez feed-a), dugme prikazuje *„Pogledaj cenu“ / „Check price“*, a prodavnica na svom sajtu automatski prikazuje lokalnu valutu posetioca.

---

## 4. Rad sa katalozima prodavnica (XML / CSV Product Feed)

### Faza 1 — Bez ikakvog feed-a (odmah spremno)
Dovoljan je samo `searchUrlTemplate`. Aplikacija automatski čisti naziv uređaja od zagrada i kosih crta (npr. `Ibanez TS9 / TS808 Tube Screamer` → `Ibanez TS9`) i otvara pretragu u prodavnici sa tvojim affiliate ID-jem. **Radi za svih 174 ugrađenih modela i za sve custom uređaje prepoznate preko AI-ja.**

- Za standardne linkove (npr. Thomann) koristi se `{query}`.
- Za deep-link affiliate wrapper mreže (npr. Awin / Reverb `ued=...`, LinkConnector / Sweetwater `url=...`) koristi se `{encodedQuery}` (dvostruko URL-enkodovan upit) uz opciono `"appendUtm": false` kako redirector URL ostao netaknut.

### Faza 2 — Automatsko osvežavanje cena i direktnih linkova (XML / CSV feed)
Kada želiš tačne cene i direktne stranice proizvoda:
1. Od prodavnice (Thomann Clickfire panel ili domaći webshop koji već ima Google Shopping / Eponuda XML feed) preuzmeš link do CSV/XML feed-a.
2. Na svom serveru (gde hostuješ `antonijevic.rs`) podesiš mali cron skript koji 1× dnevno (npr. u 04:00) preuzme feed, upari proizvode po brendu/modelu sa tvojim `GearItem.id` ključevima i generiše `itemOverrides` sekciju unutar `partners.json`.
3. Ne postoji ograničenje na 174 artikla — `itemOverrides` može imati koliko god stavki želiš (npr. 170 stavki ≈ 20 KB, 1.000 stavki ≈ 120 KB) i ne utiče ni na performanse aplikacije ni na trošak AI tokena.

---

## 5. Pregled uslova glavnih affiliate programa

### 1) Thomann — *Prioritet #1 za Evropu (~42% korisnika)*
- **Platforma i prijava:** Thomann Premium Partner Program preko Clickfire portala — [thomann.clickfire.de](https://thomann.clickfire.de/)
- **Format linka:** `?affid=TVOJ_BROJ` (ili `&affid=TVOJ_BROJ` ako URL već ima query parametre).
  - Pretraga: `https://www.thomann.de/intl/search_dir.html?sw={query}&affid=TVOJ_BROJ`
  - Direktan proizvod: `https://www.thomann.de/intl/ibanez_ts9.htm?affid=TVOJ_BROJ`
- **Stope provizije:** **2%** (forumi/mreže), **3.5%** (sajtovi/aplikacije/magazini), do **4.5%** (content creators).
- **Cookie trajanje:** **14 dana** (važi na celu korpu — dobijaš proviziju čak i ako korisnik klikne na pedalu, a kupi gitaru ili pojačalo).
- **Isplata:** **Zbirno, mesečno** (nakon verifikacije porudžbina posle roka za povrat robe).
- **Minimalni prag isplate:** Automatski obračun i isplata se pokreću čim balans dostigne **€50** (ispod €50 balans se prenosi u sledeći mesec). Pošto javno nije dokumentovano samostalno podizanje praga u Clickfire panelu, za non-EU banku (Srbija) najbolje je poslati upit na **`affiliate@thomann.de`** da li mogu ručno da podignu prag na **€200–€500** radi uštede na SWIFT provizijama.
- **Način isplate u Srbiju:** Direktan bankovni transfer u EUR na devizni račun firme.

### 2) Reverb — *Prioritet #2 za SAD, Kanadu, LATAM i ostatak sveta*
- **Platforma i prijava:** Awin mreža — prijava preko [reverb.com/page/affiliates-and-creators](https://reverb.com/page/affiliates-and-creators)
- **Prednost:** Pokriva globalno tržište (uključujući Brazil, Meksiko, Kanadu, Australiju, Filipine) i ogromnu bazu novih i polovnih pedala/pojačala. Često lakše odobrava izdavače iz Evrope/Srbije od američkih mreža.
- **Isplata:** Mesečno preko Awin mreže (međunarodni bankovni transfer ili Payoneer/Wise).

### 3) Sweetwater — *Samo za SAD (`US`)*
- **Platforma i prijava:** [linkconnector.com](https://www.linkconnector.com) (registruješ se kao Publisher, zatim se prijavljuješ na Sweetwater kampanju).
- **Format linka:** Deep-link wrapper URL koji dobijaš u LinkConnector panelu.
- **Napomena:** Namenjen isključivo `US` zoni jer Sweetwater praktično ne šalje opremu van SAD-a.

### 4) Domaće / regionalne muzičke prodavnice (B2B model bez affiliate softvera)
Većina domaćih prodavnica nema affiliate platformu. Ponudi im dva jednostavna modela:
1. **Kupon kod + UTM link (0 razvoja za radnju):** Dogovorite kod (npr. `RIGMASTER5` za 5% popusta kupcu). Kupac dobija popust, a radnja na kraju meseca u svom webshopu tačno vidi broj porudžbina sa tim kodom i isplaćuje dogovorenu proviziju (npr. 5–8%).
2. **Fiksni mesečni „Partner za tržište“ zakup** ili **jednokratna B2B white-label verzija** aplikacije (sa njihovim brendiranjem i katalogom, uz mesečno održavanje ili njihov sopstveni AI API ključ).

### Šta napisati pri prijavi na affiliate programe (da te brzo odobre)
Navedi linkove na App Store, Google Play i `antonijevic.rs`, uz kratak opis:
> *„RigMaster is a live iOS & Android guitar tone-dialing app (500+ organic installs across 60+ countries, growing rapidly) that helps guitarists dial amps, modelers, and pedals for songs and recommends missing gear with direct store links.“*

---

## 6. Račun firme, bankarske provizije i porez u Srbiji

### Račun firme vs. privatni račun
- **Preporuka: devizni račun FIRME (PR ili DOO).**
  - **PR paušalac:** Prihod ulazi u redovan godišnji limit od 6M RSD bez dodatnog poreza mimo paušalnog rešenja *(proveriti sa knjigovođom da šifra delatnosti pokriva i ovakav prihod)*.
  - **DOO / PR knjigaš:** Standardan ino-prihod na osnovu mesečnog obračuna (Thomann/Clickfire izdaje *credit note* / B2B obračun bez nemačkog PDV-a po *reverse-charge* principu kad uneseš PIB firme). Troškovi OpenRouter tokena i servera direktno umanjuju oporezivu dobit.
  - **PDV u Srbiji:** Izvoz marketing/posredničkih usluga stranom pravnom licu (Nemačka/EU/SAD) je po članu 12 Zakona o PDV-u oslobođen srpskog PDV-a.
  - **Privatni račun (fizičko lice):** Ulazi u kvartalnu frilenser samoprijavu (PP OPO-K); ispod ~107.000 RSD kvartalno po Modelu A nema poreza, ali preko toga je znatno nepovoljniji (20% porez + 24% PIO).

### Bankarske provizije
- Za devizni priliv iz inostranstva (SWIFT) domaće banke naplaćuju tipično **0.2%–0.4% (minimum ~€10–€15)** po transakciji (plus eventualni trošak korespodentske banke ako je SHA).
- **Savet:** Ne povlači uplate na €50 — podigni prag isplate na **€200–€500** kako bi provizija banke ostala minimalna.

---

## 7. Privacy Policy, App Store & Google Play pravila

- **Fizička oprema je 100% dozvoljena:** I Apple (*App Store Guideline 3.1.3(e)*) i Google Play izričito dozvoljavaju eksterne i affiliate linkove za **fizičku robu** (gitare, pojačala, pedale) bez ikakve provizije prodavnica aplikacija.
- **Nije potreban Apple ATT (App Tracking Transparency):** RigMaster ne koristi reklamne SDK-ove, ne prikuplja IDFA i ne prati korisnike kroz druge aplikacije — samo otvara eksterni link u sistemskom browseru.
- **Preporučena dopuna Privacy Policy dokumenta na sajtu:**
  > *„RigMaster may display optional links to third-party music equipment retailers (including affiliate links). When you tap an external store link, you leave the app and are subject to that retailer's privacy policy and cookies. RigMaster does not share any personal data with retailers.“*

---

## 8. Kratka čeklista za puštanje u rad

1. [ ] Prijaviti se na **Thomann** ([thomann.clickfire.de](https://thomann.clickfire.de/)) sa podacima firme (PIB + devizni EUR IBAN).
2. [ ] Prijaviti se na **Reverb** ([reverb.com/page/affiliates-and-creators](https://reverb.com/page/affiliates-and-creators)) za `GLOBAL` / LATAM / CA / AU.
3. [ ] Dodati kratku rečenicu o affiliate linkovima u Privacy Policy na `antonijevic.rs`.
4. [ ] Merge-ovati `feature/store-partners` u `main` i objaviti novu verziju aplikacije (`1.3.3` ili `1.4.0`) — dok ne okačiš `partners.json`, korisnici ne vide nikakve linkove.
5. [ ] Po dobijanju Thomann `affid`, okačiti `https://antonijevic.rs/rigmaster/partners.json` sa `"EU": { ..., "enabled": true }` — linkovi se automatski aktiviraju za sve EU korisnike bez novog builda.
