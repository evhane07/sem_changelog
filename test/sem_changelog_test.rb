# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/sem_changelog"

class SemChangelogTest < Minitest::Test
  def setup
    @parser = SemChangelog::CommitParser.new
    @calc = SemChangelog::SemverCalculator.new
  end

  def test_parses_feat_with_scope_and_breaking_flag
    raw = SemChangelog::GitReader::CommitData.new(
      sha: "abc1234",
      subject: "feat(auth)!: require MFA token",
      body: ""
    )
    parsed = @parser.parse(raw)

    assert_equal "feat", parsed.type
    assert_equal "auth", parsed.scope
    assert_equal "require MFA token", parsed.description
    assert parsed.breaking
  end

  def test_semver_bump_priority
    feat = [@parser.parse(SemChangelog::GitReader::CommitData.new(sha: "1", subject: "feat: login", body: ""))]
    fix = [@parser.parse(SemChangelog::GitReader::CommitData.new(sha: "2", subject: "fix: crash", body: ""))]

    assert_equal "0.2.0", @calc.next_version("0.1.0", feat, force: "auto")
    assert_equal "0.1.1", @calc.next_version("0.1.0", fix, force: "auto")
    assert_equal "2.0.0", @calc.next_version("1.4.2", fix, force: "major")
  end

  def test_renderer_prepends_new_version_above_existing
    renderer = SemChangelog::ChangelogRenderer.new(
      template_path: File.expand_path("../lib/templates/changelog.md.erb", __dir__)
    )
    commits = [@parser.parse(SemChangelog::GitReader::CommitData.new(sha: "9999999", subject: "fix: typo", body: ""))]

    Dir.mktmpdir do |dir|
      path = File.join(dir, "CHANGELOG.md")
      File.write(path, "# Changelog\n\n## [0.1.0] - 2026-12-08\n\n### Features\n- init (`1111111`)\n")

      updated = renderer.render(version: "0.1.1", date: "2026-12-08", commits: commits, file_path: path)
      assert_operator updated.index("## [0.1.1]"), :<, updated.index("## [0.1.0]")
    end
  end
end
