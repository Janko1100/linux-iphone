# Ubuntu ARM64 + minimalni Xfce na iPhone-u (preko UTM)

Ovde je automatsko podešavanje (cloud-init). Ubuntu se sam instalira i podigne Xfce desktop.
Korisnik: `ubuntu`, lozinka: `ubuntu` (promeni je komandom `passwd`).

## Šta ti treba
1. **UTM** na iPhone-u
   - *UTM SE* iz App Store-a (bez JIT-a: radi, ali je jako sporo), ili
   - *UTM* (`UTM.ipa` sa https://github.com/utmapp/UTM/releases) preko AltStore-a + uključen JIT (mnogo brže).
2. **Ubuntu cloud image (ARM64)**, skini u Files:
   https://cloud-images.ubuntu.com/releases/noble/release/ubuntu-24.04-server-cloudimg-arm64.img
3. **seed.iso** iz ovog foldera (u GitHub-u: `ubuntu-xfce/seed.iso` -> Download raw), isto u Files.

## Podešavanje VM-a u UTM-u
1. **+** -> **Emulate** -> **Other**.
2. Boot Device: **None**. Arhitektura: **ARM64 (aarch64)**, sistem: **virt**. RAM: **2048 MB** (manje ako se app ruši).
3. Dodaj fajlove: u VM podešavanjima -> **Drives** -> **New Drive** -> **Import** i izaberi `.img` (tip VirtIO).
   Zatim **New Drive** -> tip **CD/DVD** -> **Import** i izaberi `seed.iso`.
4. Ako postoji opcija za promenu veličine diska (Resize), postavi bar **10 GB**. Originalna slika je premala za desktop.
5. Display: **virtio-gpu-pci**. Input: USB tablet je uključen po defaultu.
6. Pokreni VM.

## Prvo pokretanje
- Ubuntu skida i instalira pakete (nekoliko desetina minuta, ume i duže bez JIT-a), pa se sam restartuje.
- Posle restarta se automatski prijavi u Xfce.
- Posle prvog pokretanja možeš da izbaciš `seed.iso` iz VM-a.

## Menjanje podešavanja
Izmeni `user-data` (paketi, korisnik, lozinka), pa pokreni `python3 make_seed.py` (treba `pip install pycdlib`) i opet koristi novi `seed.iso`.
