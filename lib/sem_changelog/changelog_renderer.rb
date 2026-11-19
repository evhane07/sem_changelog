# frozen_string_literal: true

require "erb"

module SemChangelog
  class ChangelogRenderer
    def initialize(template_path:)
      @template_path = template_path
    end

    def render(version:, date:, commits:, file_path:)
      grouped = commits.group_by(&:type)
      breaking_commits = commits.select(&:breaking)

      template = ERB.new(File.read(@template_path), trim_mode: "-")
      new_section = template.result(binding)

      if File.exist?(file_path)
        existing = File.read(file_path)
        header = "# Changelog\n\n"
        body = existing.start_with?(header) ? existing.delete_prefix(header) : existing
        "#{header}#{new_section}\n#{body}"
      else
        "# Changelog\n\n#{new_section}"
      end
    end
  end
end