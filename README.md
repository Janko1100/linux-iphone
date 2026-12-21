# Linux Phone

iPhone aplikacija koja pokreće x86 emulator ([v86](https://github.com/copy/v86), BSD-2) u WKWebView-u.
Izabereš ISO / disk sliku sa telefona i sistem se pokrene.

## Kako dobiti aplikaciju (.ipa)
Najlakše — direktan link, bez logovanja na GitHub:
**https://github.com/Janko1100/linux-iphone/releases/download/latest/LinuxPhone.ipa**
(uvek je to najnoviji uspešan build sa `main` grane; link se ne menja.)

Ili ručno:
1. Na GitHub-u otvori tab **Actions** -> **Build iPhone app (.ipa)** -> **Run workflow** (ili samo uradi push na `main`).
2. Kad završi, otvori taj run i skini artifact **LinuxPhone-ipa** (ZIP sa `LinuxPhone.ipa`) — za ovo moraš biti ulogovan/a na GitHub.

Instaliraj `.ipa` na telefon preko [AltStore](https://altstore.io) ili [Sideloadly](https://sideloadly.io) (potpisuje se tvojim besplatnim Apple ID-jem, važi 7 dana).

## Napomene
- Emulira 32-bitni PC. Najbolje rade mali sistemi: Alpine (x86), Tiny Core, Buildroot, KolibriOS, FreeDOS.
- Sporije je nego pravi računar. Fajl se učitava u memoriju, pa drži slike malim.
- Projekat se generiše iz `project.yml` pomoću XcodeGen.

## 🖥 "Mac izgled" (ugrađeno, jedan tap)
Na početnom ekranu dugme **Pokreni (lep izgled)** — ne bira se fajl, ISO ni link.
U pozadini je ugrađen mali Ubuntu 18.04 (32-bit) sa IceWM desktopom, tint2 trakom na vrhu
i wbar dock-om na dnu, stilizovano da podseća na Mac OS (plava gornja traka, zaobljene
ikonice u doku). Kernel (`mac-vmlinuz`) i initrd (`mac-initrd.img`, ~95 MB) su deo aplikacije
i grade se na isti način kao i sam Linux sistem u ovom projektu.

**Ovo nije pravi Mac OS.** v86 emulira običan 32-bitni PC: klasični Mac OS (System 7-9) je
pravljen za sasvim druge procesore (68k/PowerPC) i ne može da radi ovde ni teorijski, a noviji
Mac OS X zahteva Apple-ov sopstveni ROM/firmver koji ne sme da se ugrađuje u aplikaciju
(autorsko pravo) — zato je ovo kozmetički Linux desktop, a ne pravi macOS.

Traži 1 GB RAM-a (isto kao Windows 7 preset) i učitavanje/dekompresija pri prvom pokretanju
može potrajati — budi strpljiv/a na sporijem telefonu.

## Windows XP / Windows 7
U aplikaciji izaberi **Sistem -> Windows XP** ili **Windows 7**; RAM i ostala podešavanja se postave sama.
- Windows ISO / disk sliku moraš imati sam/a (ne dolazi sa aplikacijom).
- Za instalaciju sa ISO-a izaberi i **prazan disk** (2 GB je dovoljno za XP). Disk živi u RAM-u i gubi se kad zaustaviš sistem, pa je ovo za isprobavanje.
- Gotovu disk sliku sa već instaliranim Windowsom izaberi kao **Hard disk sliku (.img)**.
- XP je spor ali izvodljiv; Windows 7 će biti jako spor na emulaciji u telefonu.

## Ubuntu ARM64 + Xfce (preko UTM)
Pogledaj [`ubuntu-xfce/`](ubuntu-xfce/README.md): gotovo cloud-init podešavanje koje u UTM-u samo instalira Ubuntu sa minimalnim Xfce desktopom.
