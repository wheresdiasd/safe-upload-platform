#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

coderabbit_bin="${CODERABBIT_BIN:-}"
if [[ -z "$coderabbit_bin" ]]; then
  coderabbit_bin="$(command -v coderabbit 2>/dev/null || command -v cr 2>/dev/null || true)"
fi

if [[ -z "$coderabbit_bin" ]]; then
  echo "coderabbit-gate: CodeRabbit CLI not installed. Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh" >&2
  exit 1
fi

base="${CODERABBIT_BASE:-origin/main}"
review_type="${CODERABBIT_TYPE:-committed}"
block_severities="${CODERABBIT_BLOCK_SEVERITIES:-critical major}"
context="${CODERABBIT_CONTEXT:-AGENTS.md README.md .coderabbit.yaml}"

read -r -a context_files <<< "$context"

output_file="$(mktemp "${TMPDIR:-/tmp}/coderabbit-agent-output.XXXXXX")"
error_file="$(mktemp "${TMPDIR:-/tmp}/coderabbit-agent-error.XXXXXX")"
trap 'rm -f "$output_file" "$error_file"' EXIT

args=(review --agent --base "$base" --type "$review_type")
if (( ${#context_files[@]} > 0 )); then
  args+=(-c "${context_files[@]}")
fi

if [[ -n "${CODERABBIT_API_KEY:-}" ]]; then
  args+=(--api-key "$CODERABBIT_API_KEY")
elif [[ -n "${CODE_RABBIT_API_KEY:-}" ]]; then
  args+=(--api-key "$CODE_RABBIT_API_KEY")
fi

echo "coderabbit-gate: running structured review against ${base} (${review_type})"
echo "coderabbit-gate: blocking severities: ${block_severities}"

set +e
"$coderabbit_bin" "${args[@]}" >"$output_file" 2>"$error_file"
cli_status=$?
set -e

if [[ -s "$error_file" ]]; then
  cat "$error_file" >&2
fi

if (( cli_status != 0 )); then
  if [[ -s "$output_file" ]]; then
    cat "$output_file" >&2
  fi
  echo "coderabbit-gate: CodeRabbit CLI exited with status ${cli_status}" >&2
  exit "$cli_status"
fi

ruby -rjson - "$output_file" "$block_severities" <<'RUBY'
output_path = ARGV.fetch(0)
blocked = ARGV.fetch(1).split(/[\s,]+/).map(&:downcase).reject(&:empty?)
counts = Hash.new(0)
blocking_findings = []
errors = []

File.open(output_path, "rb") do |file|
  file.each_line do |raw_line|
    line = raw_line.encode("UTF-8", invalid: :replace, undef: :replace).strip
    next if line.empty?

    begin
      event = JSON.parse(line)
    rescue JSON::ParserError
      puts line
      next
    end

    case event["type"]
    when "finding"
      severity = event["severity"].to_s.downcase
      counts[severity] += 1
      blocking_findings << event if blocked.include?(severity)
    when "error"
      errors << (event["message"] || event.inspect)
    end
  end
end

unless errors.empty?
  warn "coderabbit-gate: CodeRabbit returned error event(s):"
  errors.each { |message| warn "  - #{message}" }
  exit 2
end

severity_order = %w[critical major minor trivial info]
summary = severity_order.map { |severity| "#{severity}=#{counts[severity]}" }.join(" ")
puts "coderabbit-gate: findings by severity: #{summary}"

if blocking_findings.any?
  warn "coderabbit-gate: blocking push because #{blocking_findings.size} finding(s) matched blocked severities: #{blocked.join(", ")}"
  blocking_findings.each_with_index do |finding, index|
    severity = finding["severity"].to_s.downcase
    file = finding["fileName"] || finding["file"] || "unknown file"
    title = finding["title"] || finding["message"] || finding["codegenInstructions"].to_s.lines.first&.strip || "review finding"
    warn "  #{index + 1}. [#{severity}] #{file}: #{title}"
  end
  exit 1
end

puts "coderabbit-gate: no blocking findings."
RUBY
