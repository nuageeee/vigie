<div align="center">

# ◉ Vigie

**Gérer un serveur Linux depuis une seule fenêtre de terminal.**

Surveiller la machine, gérer les utilisateurs, les processus et les services systemd :<br>
tout dans une seule interface, en SSH, sans retenir une dizaine de commandes.

[![CI](https://github.com/nuageeee/vigie/actions/workflows/ci.yml/badge.svg)](https://github.com/nuageeee/vigie/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/nuageeee/vigie)](https://github.com/nuageeee/vigie/releases/latest)
[![Licence : MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)

[English](README.md) | **Français**

![Tableau de bord de Vigie](https://raw.githubusercontent.com/nuageeee/vigie/refs/heads/main/docs/demo.gif)

</div>

## Pourquoi Vigie ?

Des outils comme `htop` ou `btop` sont excellents pour **montrer** ce que fait un serveur. Vigie permet aussi d'**agir** dessus, depuis le même écran :

|                                         | htop / btop | Cockpit / Webmin  | **Vigie** |
|-----------------------------------------|:-----------:|:-----------------:|:---------:|
| Surveillance en direct                  | ✅          | ✅                | ✅        |
| Gestion des utilisateurs et des services systemd | ❌ | ✅           | ✅        |
| Fonctionne dans une simple session SSH  | ✅          | ❌ (navigateur)   | ✅        |
| Rien à exposer sur le réseau            | ✅          | ❌ (port web)     | ✅        |

Un seul binaire, pas d'agent, pas de serveur web, pas de port ouvert. Disponible en **français et en anglais**.

## Fonctionnalités

- 📊 **Tableau de bord** : CPU par cœur avec sa température, disques avec leur activité en lecture / écriture, mémoire et swap, débits réseau en direct avec leur historique, top processus, services en échec
- 👤 **Utilisateurs** : créer, changer le mot de passe, verrouiller / déverrouiller, donner / retirer les droits admin, supprimer
- ⚙️ **Processus** : triés par CPU instantané, arrêt propre ou forcé
- 🔧 **Services** : démarrer, arrêter, redémarrer, activer / désactiver au démarrage, ouvrir le journal d'un service
- 📜 **Journaux** : le journal systemd (noyau ou un service), coloré selon la gravité
- 🖱️ **Partout** : menu latéral, souris, terminal intégré (`!`), raccourcis clavier

## Prudent par conception

Vigie peut modifier votre système, alors il est conçu pour être prudent :

- **Lecture seule par défaut** : sans `sudo`, Vigie se contente d'afficher, toutes les actions sont désactivées.
- **Confirmation avant chaque modification** : rien ne se passe sur une simple touche. Arrêter SSH, le réseau ou le pare-feu demande de taper le nom du service.
- **Garde-fous** : Vigie refuse de verrouiller ou supprimer votre propre compte (après `sudo`, `doas` ou `su -`), root ou le dernier admin, de tuer Vigie lui-même, le PID 1 ou votre propre session, et ne supprime jamais un dossier personnel situé hors de `/home`.
- **Rien d'exposé** : pas de service en arrière-plan, pas de port réseau, Vigie ne tourne que pendant que vous l'utilisez.
- **Code ouvert** : chaque commande lancée par Vigie est visible dans le code ([licence MIT](LICENSE)).

## Sécurité

- **`sudo vigie` donne un accès root complet.** Le terminal intégré (`!`) ouvre un shell root, et Vigie peut donner les droits admin. Traitez-le comme `sudo -i`.
- **Ne mettez jamais Vigie dans une règle sudoers restreinte** (par exemple `bob ALL=(root) /usr/bin/vigie` pour donner des droits limités à quelqu'un) : cela lui donnerait un accès root complet.
- **Vérifiez ce que vous installez** : le dépôt APT est signé avec GPG, et chaque binaire publié est accompagné d'une somme SHA-256 et d'une attestation GitHub (voir [Installation](docs/fr/installation.md)).
- **Une faille de sécurité ?** Signalez-la en privé via un [avis de sécurité](https://github.com/nuageeee/vigie/security/advisories/new), pas dans une issue publique.

## Démarrage rapide

Sur **Debian / Ubuntu** (x86_64), installation depuis le dépôt APT signé :

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://vigie.elnuagee.fr/nuage-apt.gpg | sudo tee /etc/apt/keyrings/nuage-apt.gpg >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/nuage-apt.gpg] https://vigie.elnuagee.fr stable main" \
  | sudo tee /etc/apt/sources.list.d/nuage.list
sudo apt update && sudo apt install vigie
```

Puis lancez-le :

```bash
vigie            # consultation seule
sudo vigie       # consultation + actions
vigie --lang en  # interface en anglais
```

Autres distributions et compilation depuis les sources : voir [Installation](docs/fr/installation.md).
Raccourcis clavier et options : voir [Utilisation](docs/fr/usage.md).

## Documentation

📖 **[Documentation complète](https://nuageeee.github.io/vigie/fr/)** : installation, utilisation, développement, architecture.

## Vos retours sont les bienvenus !

Vigie est un jeune projet, et les retours d'utilisation réelle sont ce qui l'aide le plus.

- 💬 **Une question, une idée, ou envie de raconter comment vous l'utilisez ?** Rendez-vous dans les [Discussions](https://github.com/nuageeee/vigie/discussions).
- 🐛 **Un bug ?** Ouvrez une [issue](https://github.com/nuageeee/vigie/issues), en précisant votre distribution, votre version de Vigie et votre terminal.
- ⭐ **Vigie vous plaît ?** Une étoile aide d'autres personnes à découvrir le projet.

**À venir :** pools ZFS et LVM-thin sur le tableau de bord, suivi des journaux en direct, paquet AUR.

## Soutenir

Vigie est gratuit et libre, développé sur mes soirées et mes week-ends.
S'il vous fait gagner du temps, vous pouvez soutenir son développement :

[![Sponsor](https://img.shields.io/github/sponsors/nuageeee?label=Sponsor&logo=GitHub)](https://github.com/sponsors/nuageeee)

Mettre une étoile ⭐ au dépôt et le partager aide aussi beaucoup.

## Contribuer

Les contributions sont les bienvenues ! Le [guide de développement](docs/fr/development.md) explique comment compiler Vigie, lancer les tests (`dart test`) et comment le code est organisé.

## Licence

Distribué sous licence [MIT](LICENSE). Construit avec [Dart](https://dart.dev) et [commander_ui](https://pub.dev/packages/commander_ui).
