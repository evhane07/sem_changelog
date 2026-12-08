# frozen_string_literal: true

require_relative "lib/sem_changelog/version"

Gem::Specification.new do |spec|
  spec.name = "sem_changelog"
  spec.version = SemChangelog::VERSION
  spec.authors = ["Evhane Othniel Kouassi"]
  spec.summary = "Semantic changelog generator and SemVer bump CLI using Thor and Rugged"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.files = Dir["exe/**/*", "lib/**/*", "Gemfile", "README.md"].select { |f| File.file?(f) }
  spec.bindir = "exe"
  spec.executables = ["sem-changelog"]
  spec.require_paths = ["lib"]

  spec.add_dependency "thor", "~> 1.3"
  spec.add_dependency "rugged", "~> 1.8"
end