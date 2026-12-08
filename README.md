# sem_changelog
Générateur de changelog et de release sémantique en ligne de commande (Ruby, thor, rugged) qui analyse l'historique Git, classe les commits selon Conventional Commits (feat, fix, chore, breaking changes) et calcule la prochaine version SemVer.



# sem_changelog

Générateur de changelog en ligne de commande et calculateur de version **SemVer** basé sur les **Conventional Commits**, développé en Ruby avec `Thor` et `Rugged` (`libgit2`).

## Table des matières

- [Fonctionnalités](#fonctionnalités)
- [Comment ça fonctionne](#comment-ça-fonctionne)
- [Prérequis système](#prérequis-système)
- [Installation](#installation)
  - [1. Depuis le dépôt local](#1-depuis-le-dépôt-local)
  - [2. Construction et installation en tant que RubyGem](#2-construction-et-installation-en-tant-que-rubygem)
  - [3. Accès rapide au binaire en local](#3-accès-rapide-au-binaire-en-local)
- [Utilisation de la CLI](#utilisation-de-la-cli)
  - [Commande par défaut (`generate`)](#commande-par-défaut-generate)
  - [Options disponibles](#options-disponibles)
  - [Exemples concrets](#exemples-concrets)
- [Règles Conventional Commits & calcul SemVer](#règles-conventional-commits--calcul-semver)
- [Format du CHANGELOG.md](#format-du-changelogmd)
- [Workflow de release (exemple `v0.1.0`)](#workflow-de-release-exemple-v010)
- [Tests unitaires](#tests-unitaires)
- [Architecture du projet](#architecture-du-projet)
- [Dépannage](#dépannage)
- [Licence](#licence)

---

## Fonctionnalités

- **Lecture Git native (`Rugged`)** : récupère le dernier tag ou part d'une référence spécifique (`--from`) pour parcourir les commits jusqu'à `HEAD`.
- **Parsing Conventional Commits** : extrait le `type`, le `scope` optionnel, la `description` et détecte les changements cassants (`!` dans le sujet ou `BREAKING CHANGE` dans le corps du commit).
- **Calcul automatique ou forcé de version SemVer** : détermine le prochain incrément (`major`, `minor`, `patch`) selon les commits détectés ou via l'option `--bump`.
- **Mise à jour intelligente de `CHANGELOG.md`** : crée le fichier s'il n'existe pas ou insère la nouvelle section de version en haut sans écraser les versions précédentes.
- **Template ERB personnalisable** : organise les entrées par catégorie (`Breaking Changes`, `Features`, `Bug Fixes`, `Performance`, `Refactoring`, `Documentation`, `Tests`, `Chores`, `Other Changes`) avec le scope en gras et le SHA court.
- **Mode prévisualisation (`--dry-run`) & tagging (`--tag`)** : permet de vérifier le rendu dans le terminal sans modifier le disque, ou de poser directement un tag Git annoté `vX.Y.Z`.

---

## Comment ça fonctionne

1. **`GitReader`** : ouvre le dépôt Git courant, identifie le dernier tag existant (ou utilise `--from`), et extrait les commits postérieurs à cette référence (tout en gérant proprement les dépôts vides ou les références invalides).
2. **`CommitParser`** : analyse chaque commit (`sha`, `subject`, `body`) pour structurer le type, la portée (`scope`), le message et le statut `breaking`.
3. **`SemverCalculator`** : normalise la version de base et calcule la version suivante (`auto` par défaut, ou forcée avec `major`, `minor`, `patch`).
4. **`ChangelogRenderer`** : génère le bloc Markdown à partir de `lib/templates/changelog.md.erb` et l'insère en tête de `CHANGELOG.md` tout en conservant l'historique existant.

---

## Prérequis système

- **Ruby** `>= 3.1.0` (testé avec Ruby 3.3)
- **Bundler**
- **Outils de compilation et bibliothèques système** (requis pour compiler l'extension native `rugged` sur Linux / Ubuntu) :

```bash
sudo apt update && sudo apt install -y \
  build-essential \
  cmake \
  pkg-config \
  libssl-dev \
  zlib1g-dev \
  libgit2-dev \
  libjitterentropy3-dev \
  libzstd-dev
Installation1. Depuis le dépôt localBashgit clone <url-du-depot>
cd sem_changelog
bundle install
2. Construction et installation en tant que RubyGemBashgem build sem_changelog.gemspec
gem install ./sem_changelog-0.1.0.gem --no-document
(Pense à ajouter *.gem dans ton .gitignore pour éviter de commiter les archives .gem générées localement.)3. Accès rapide au binaire en localSi tu exécutes l'outil directement depuis le dossier du projet avec Bundler :Bashbundle exec exe/sem-changelog generate --dry-run
Tu peux aussi créer un wrapper dans ~/.local/bin pour l'invoquer depuis n'importe quel répertoire :Bashmkdir -p ~/.local/bin
cat <<'EOF' > ~/.local/bin/sem-changelog
#!/usr/bin/env bash
exec bundle --gemfile=/home/evhane/PROJETS/sem_changelog/Gemfile exec /home/evhane/PROJETS/sem_changelog/exe/sem-changelog "$@"
EOF
chmod +x ~/.local/bin/sem-changelog
Utilisation de la CLICommande par défaut (generate)Bashbundle exec exe/sem-changelog generate
Comme generate est définie comme default_task dans SemChangelog::CLI, tu peux également passer directement les options :Bashbundle exec exe/sem-changelog --dry-run
bundle exec exe/sem-changelog --bump=minor --dry-run
Options disponiblesOptionTypeDéfautDescription--fromstringDernier tag GitTag, branche ou commit de départ pour l'analyse--filestringCHANGELOG.mdChemin du fichier Markdown à créer ou mettre à jour--bumpstringautoStratégie de versionnement : auto, major, minor ou patch--dry-runbooleanfalseAffiche le rendu dans le terminal sans écrire dans le fichier--tagbooleanfalseCrée un tag Git annoté v<version> après la générationExemples concretsBash# Prévisualiser le changelog et la prochaine version sans écrire sur le disque
bundle exec exe/sem-changelog generate --dry-run

# Forcer un incrément majeur en prévisualisation
bundle exec exe/sem-changelog generate --bump=major --dry-run

# Forcer un incrément mineur ou patch
bundle exec exe/sem-changelog generate --bump=minor
bundle exec exe/sem-changelog generate --bump=patch

# Analyser les commits depuis un tag ou un SHA précis
bundle exec exe/sem-changelog generate --from=v0.1.0 --dry-run

# Écrire dans un fichier personnalisé et créer le tag Git correspondant
bundle exec exe/sem-changelog generate --file=HISTORY.md --tag
Règles Conventional Commits & calcul SemVerMajor : déclenché si au moins un commit comporte un changement cassant (feat!: ..., fix!: ..., refactor!: ... ou BREAKING CHANGE dans le corps du commit), ou si --bump=major est passé.Minor : déclenché lorsqu'au moins un commit de type feat (sans breaking change) est présent en mode auto, ou si --bump=minor est passé.Patch : déclenché pour les autres commits (fix, perf, refactor, docs, test, chore, ou messages hors convention) lorsqu'il n'y a ni feat ni breaking change, ou si --bump=patch est passé.Format du CHANGELOG.mdExemple de rendu produit par lib/templates/changelog.md.erb :Markdown# Changelog

## [0.1.0] - 2026-12-08

### Features
- **core:** add Git history reader and SemVer version calculator (`1833361`)
- **cli:** initialize project structure, dependencies, and conventional commit parser (`11f2438`)
Workflow de release (exemple v0.1.0)Bash# 1. Vérifier le rendu avant écriture
bundle exec exe/sem-changelog generate --dry-run

# 2. Mettre à jour CHANGELOG.md
bundle exec exe/sem-changelog generate

# 3. Commiter les changements et créer le tag annoté
git add .
git commit -m "chore(release): prepare v0.1.0"
git tag -a v0.1.0 -m "Release v0.1.0"

# 4. Pousser la branche et les tags sur le dépôt distant
git push origin main --tags
Tests unitairesLa suite de tests repose sur Minitest (test/sem_changelog_test.rb) et couvre :le parsing des commits avec scope, ! (breaking) et description,la priorité du calcul SemVer (auto avec feat / fix et forçage major),l'insertion d'une nouvelle version au-dessus d'une version existante dans CHANGELOG.md.Exécuter les tests :Bashbundle exec ruby test/sem_changelog_test.rb
Architecture du projetPlaintextsem_changelog/
├── exe/
│   └── sem-changelog                  # Point d'entrée exécutable de la CLI
├── lib/
│   ├── sem_changelog.rb               # Classe CLI Thor et orchestration de la commande generate
│   ├── sem_changelog/
│   │   ├── version.rb                 # Constante SemChangelog::VERSION
│   │   ├── git_reader.rb              # Lecture des tags et de l'historique via Rugged
│   │   ├── commit_parser.rb           # Analyse des Conventional Commits
│   │   ├── semver_calculator.rb       # Calcul et normalisation des versions SemVer
│   │   └── changelog_renderer.rb      # Rendu ERB et insertion en tête du changelog
│   └── templates/
│       └── changelog.md.erb           # Template Markdown de section de version
├── test/
│   └── sem_changelog_test.rb          # Tests unitaires Minitest
├── CHANGELOG.md                       # Historique des versions du projet
├── Gemfile                            # Dépendances Ruby / Bundler
└── sem_changelog.gemspec              # Spécification de la RubyGem
DépannageErreur de compilation native de rugged (cannot find -l:libjitterentropy.a) :Installe libjitterentropy3-dev et libzstd-dev via apt, puis relance bundle install ou gem install.cannot load such file -- minitest/autorun avec bundle exec :Assure-toi que minitest est présent dans le Gemfile (bundle add minitest --group=test), ou exécute ruby test/sem_changelog_test.rb sans bundle exec.Aucun nouveau commit depuis ... :Aucun commit n'a été ajouté depuis le dernier tag ou la référence spécifiée via --from.