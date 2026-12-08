# frozen_string_literal: true

require "date"
require "thor"
require "rugged"
require_relative "sem_changelog/version"
require_relative "sem_changelog/git_reader"
require_relative "sem_changelog/commit_parser"
require_relative "sem_changelog/semver_calculator"
require_relative "sem_changelog/changelog_renderer"

# frozen_string_literal: true

require "date"
require "thor"
require "rugged"
require_relative "sem_changelog/version"
require_relative "sem_changelog/git_reader"
require_relative "sem_changelog/commit_parser"
require_relative "sem_changelog/semver_calculator"
require_relative "sem_changelog/changelog_renderer"

module SemChangelog
  class CLI < Thor
    def self.exit_on_failure?
      true
    end

    default_task :generate

    desc "generate", "Génère ou met à jour le CHANGELOG.md et calcule la prochaine version"
    option :from, type: :string, desc: "Tag ou commit de départ (par défaut: dernier tag)"
    option :file, type: :string, default: "CHANGELOG.md", desc: "Chemin du fichier changelog"
    option :bump, type: :string, enum: %w[auto major minor patch], default: "auto", desc: "Forcer ou calculer automatiquement la version"
    option :dry_run, type: :boolean, default: false, desc: "Affiche le rendu sans modifier le fichier"
    option :tag, type: :boolean, default: false, desc: "Crée le tag Git vX.Y.Z après génération"

    def generate
      reader = GitReader.new(Dir.pwd)
      base_ref = options[:from] || reader.latest_tag
      raw_commits = reader.commits_since(base_ref)

      if raw_commits.empty?
        say "Aucun nouveau commit depuis #{base_ref || "le début du dépôt"}.", :yellow
        return
      end

      parser = CommitParser.new
      parsed_commits = raw_commits.map { |c| parser.parse(c) }

      calculator = SemverCalculator.new
      current_version = calculator.normalize_tag(base_ref)
      next_version = calculator.next_version(current_version, parsed_commits, force: options[:bump])

      renderer = ChangelogRenderer.new(template_path: File.expand_path("templates/changelog.md.erb", __dir__))
      content = renderer.render(
        version: next_version,
        date: Date.today.to_s,
        commits: parsed_commits,
        file_path: options[:file]
      )

      if options[:dry_run]
        puts content
        return
      end

      File.write(options[:file], content)
      say "Mis à jour #{options[:file]} pour la version #{next_version}.", :green

      if options[:tag]
        system("git", "tag", "-a", "v#{next_version}", "-m", "Release v#{next_version}")
        say "Tag v#{next_version} créé.", :green
      end
    rescue GitReader::Error => e
      say e.message, :red
      exit 1
    end
  end
end