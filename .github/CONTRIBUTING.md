# Contribuer à sem_changelog

1. Crée une branche depuis `develop` : `git checkout -b feature/ma-fonctionnalite develop`
2. Installe les dépendances système (Ubuntu/Debian) :
   `sudo apt-get update && sudo apt-get install -y build-essential cmake pkg-config libssl-dev zlib1g-dev libgit2-dev libjitterentropy3-dev libzstd-dev`
3. Installe les gems : `bundle install`
4. Lance les tests : `bundle exec ruby test/sem_changelog_test.rb`
5. Utilise les Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`) et ouvre une PR vers `develop`.
