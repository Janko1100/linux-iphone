# Linux Phone

iPhone aplikacija koja pokreće x86 emulator ([v86](https://github.com/copy/v86), BSD-2) u WKWebView-u.
Izabereš ISO / disk sliku sa telefona i sistem se pokrene.

## Kako dobiti aplikaciju (.ipa)
1. Na GitHub-u otvori tab **Actions** -> **Build iPhone app (.ipa)** -> **Run workflow** (ili samo uradi push na `main`).
2. Kad završi, otvori taj run i skini artifact **LinuxPhone-ipa** (ZIP sa `LinuxPhone.ipa`).
3. Instaliraj `.ipa` na telefon preko [AltStore](https://altstore.io) ili [Sideloadly](https://sideloadly.io) (potpisuje se tvojim besplatnim Apple ID-jem, važi 7 dana).

## Napomene
- Emulira 32-bitni PC. Najbolje rade mali sistemi: Alpine (x86), Tiny Core, Buildroot, KolibriOS, FreeDOS.
- Sporije je nego pravi računar. Fajl se učitava u memoriju, pa drži slike malim.
- Projekat se generiše iz `project.yml` pomoću XcodeGen.

## Windows XP / Windows 7
U aplikaciji izaberi **Sistem -> Windows XP** ili **Windows 7**; RAM i ostala podešavanja se postave sama.
- Windows ISO / disk sliku moraš imati sam/a (ne dolazi sa aplikacijom).
- Za instalaciju sa ISO-a izaberi i **prazan disk** (2 GB je dovoljno za XP). Disk živi u RAM-u i gubi se kad zaustaviš sistem, pa je ovo za isprobavanje.
- Gotovu disk sliku sa već instaliranim Windowsom izaberi kao **Hard disk sliku (.img)**.
- XP je spor ali izvodljiv; Windows 7 će biti jako spor na emulaciji u telefonu.

## Ubuntu ARM64 + Xfce (preko UTM)
Pogledaj [`ubuntu-xfce/`](ubuntu-xfce/README.md): gotovo cloud-init podešavanje koje u UTM-u samo instalira Ubuntu sa minimalnim Xfce desktopom.
