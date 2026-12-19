# Linux Phone

iPhone aplikacija koja pokreće x86 emulator ([v86](https://github.com/copy/v86), BSD-2) u WKWebView-u.
Izabereš ISO / disk sliku sa telefona i sistem se pokrene.

## Kako dobiti aplikaciju (.ipa)
1. Na GitHub-u otvori **Releases** (desno na stranici repoa) -> **Linux Phone (najnoviji build)** i skini `LinuxPhone.ipa`.
   Release se sam osveži posle svakog builda.
2. Ako Release još ne postoji: tab **Actions** -> **Build iPhone app (.ipa)** -> **Run workflow**, pa sačekaj da se završi.
3. Instaliraj `.ipa` na telefon preko [AltStore](https://altstore.io) ili [Sideloadly](https://sideloadly.io) (potpisuje se tvojim besplatnim Apple ID-jem, važi 7 dana).

## Napomene
- Emulira 32-bitni PC. Najbolje rade mali sistemi: Alpine (x86), Tiny Core, Buildroot, KolibriOS, FreeDOS.
- Sporije je nego pravi računar. Fajl se učitava u memoriju, pa drži slike malim.
- Projekat se generiše iz `project.yml` pomoću XcodeGen.

## Android 4.4 (Android-x86)
Otvori aplikaciju i tapni **Pokreni Android**. Ne treba JIT ni StikDebug, radi u WKWebView-u kao i ostali sistemi.

- Slika sistema (oko 250 MB) se preuzima sa interneta dok se pokreće, u delovima od 1 MB, sa servera v86 projekta (`i.copy.sh`).
  Svaki preuzeti deo se pamti u kešu aplikacije, pa sledeće pokretanje ne skida ponovo ono što je već učitano.
- Prvo pokretanje je veoma sporo (desetak minuta ili duže). Okreni telefon u landscape. Gore piše koliko dugo već radi.
- Kontrole za Android: ◀︎ Nazad (Esc), ⌂ Home (Windows taster), ▢ nedavne aplikacije (Menu taster).
  Pokazivač radi kao touchpad: prevuci da ga pomeriš, tap je klik. ✋ drži levi taster dok vučeš (listanje, prevlačenje ekrana).
  ▾ gore sakriva donju traku da dobiješ više mesta.
- Android 4.4 je iz 2014. i bez Google servisa. Veći moderni Android (64-bit, Android 5+) ne radi u v86, a v86 je testiran do Android-x86 4.4-r2.
  Aplikacije koje su samo za ARM neće raditi, ovo je x86 sistem.
- Svoj Android-x86 ISO (do 4.4) možeš da pokreneš preko donjeg dela ekrana: izaberi fajl, RAM 512 MB.
- Brži Android preko UTM-a (QEMU) traži JIT. Na iOS 26+ je JIT ograničen i radi samo sa aplikacijama koje to podržavaju, zato ovde nije korišćen.

## Ubuntu ARM64 + Xfce (preko UTM)
Pogledaj [`ubuntu-xfce/`](ubuntu-xfce/README.md): gotovo cloud-init podešavanje koje u UTM-u samo instalira Ubuntu sa minimalnim Xfce desktopom.
