# Installation

[Accueil de la documentation](index.md)

## Prérequis

- Linux. **systemd** est nécessaire pour l'onglet Services ; sans lui (Unraid, Slackware…), Vigie fonctionne et indique que la gestion des services est indisponible.
- [Dart SDK](https://dart.dev/get-dart) ≥ 3.3, uniquement pour compiler

## Debian / Ubuntu (dépôt APT)

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://vigie.elnuagee.fr/nuage-apt.gpg | sudo tee /etc/apt/keyrings/nuage-apt.gpg >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/nuage-apt.gpg] https://vigie.elnuagee.fr stable main" \
  | sudo tee /etc/apt/sources.list.d/nuage.list
sudo apt update && sudo apt install vigie
```

### Mise à jour de la clé APT (décembre 2026)

Le dépôt est désormais signé par une nouvelle sous-clé. Si `apt update` affiche une erreur de signature (`NO_PUBKEY` ou `EXPKEYSIG`), retéléchargez la clé une fois :

```bash
curl -fsSL https://vigie.elnuagee.fr/nuage-apt.gpg | sudo tee /etc/apt/keyrings/nuage-apt.gpg >/dev/null
sudo apt update
```

Empreintes attendues (`gpg --show-keys /etc/apt/keyrings/nuage-apt.gpg`) :

- clé principale : `C9B1 00EA 6B05 48F2 E2C8  8C4B 57D1 0015 A1B1 26ED`
- sous-clé de signature : `F252 0A7E 3E86 8470 4156  2242 5E89 411D EAFF D195`

Mises à jour :

```bash
sudo apt update && sudo apt upgrade
```

Le dépôt est signé avec GPG : `apt` refuse tout paquet qui n'a pas été signé avec la clé publiée.

## Toutes distributions (binaire précompilé)

Deux binaires sont publiés à chaque version : `vigie-linux-x64` (**x86_64**) et `vigie-linux-arm64` (**ARM 64 bits**, par exemple un Raspberry Pi 4 ou 5 avec un système 64 bits). Les deux visent Linux avec glibc (Debian, Ubuntu, Arch, Fedora…).

```bash
curl -LO https://github.com/nuageeee/vigie/releases/latest/download/vigie-linux-x64
curl -LO https://github.com/nuageeee/vigie/releases/latest/download/SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
sudo install -m 755 vigie-linux-x64 /usr/local/bin/vigie
```

`sha256sum` doit afficher `vigie-linux-x64: OK`. Sinon, n'installez pas le fichier.

### Vérifier la provenance du binaire (facultatif)

La somme de contrôle prouve que le fichier n'est pas abîmé, pas qui l'a construit. Chaque fichier publié est aussi accompagné d'une **attestation GitHub** : une preuve signée qu'il a été construit par le workflow Release de ce dépôt, sur les serveurs de GitHub. Avec la [CLI GitHub](https://cli.github.com/) :

```bash
gh attestation verify vigie-linux-x64 --repo nuageeee/vigie
```

La commande doit se terminer par un message de succès qui mentionne `nuageeee/vigie`. Les attestations existent à partir de la version 0.14.0.

## Compiler depuis les sources

```bash
git clone https://github.com/nuageeee/vigie.git
cd vigie
dart pub get
dart compile exe bin/vigie.dart -o vigie
sudo install -m 755 vigie /usr/local/bin/vigie
```

Le binaire obtenu est **autonome** : vous pouvez le copier sur n'importe quel serveur Linux de même architecture, sans installer Dart dessus.

```bash
scp vigie mon-serveur:/tmp/ && ssh mon-serveur 'sudo install -m 755 /tmp/vigie /usr/local/bin/'
```

## Désinstaller

```bash
sudo apt remove vigie                 # installé avec APT
sudo rm /usr/local/bin/vigie          # installé à la main
```

Suite : [Utilisation](usage.md)
