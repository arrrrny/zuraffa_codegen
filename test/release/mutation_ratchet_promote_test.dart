import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Gate for `scripts/mutation_ratchet_promote.sh` — the ratchet's promotion
/// state machine.
///
/// Two of its promises are only reachable in states CI never enters, which is
/// exactly how an unexercised recovery clause rots (`ci_failure_triage_test.dart`
/// exists for the same reason):
///
///   * the denial fallback only runs where a repository forbids GitHub Actions
///     from creating pull requests;
///   * the stand-down reconciliation only runs once such a record exists.
///
/// So the fixture `gh` below answers the subcommands the script may use and
/// **rejects any flag real gh does not define for that subcommand**. A future
/// query that invents a flag fails here instead of looking like "nothing to do".
///
/// The contracts pinned:
///
///   1. only the exact denial string is handled — any other `pr create` failure
///      still exits 1;
///   2. an existing record is commented on, never duplicated;
///   3. the record is filed with the dedicated `mutation-promotion` label, and
///      the label is created without `--force` (a shared label is never
///      rewritten);
///   4. the gate closes the record the moment its batch has a PR, keyed on the
///      batch's `headRefOid` — an earlier batch's PR cannot close it — and
///      stands down while a record is still waiting.
void main() {
  final script = File('scripts/mutation_ratchet_promote.sh').absolute.path;

  /// A gh stand-in: it answers the subcommands this script is allowed to use and
  /// refuses every flag real gh does not define for them.
  const ghStub = r'''#!/usr/bin/env bash
# Fixture `gh` for test/release/mutation_ratchet_promote_test.dart.
set -uo pipefail

fixture="${PROMOTE_FIXTURE:?PROMOTE_FIXTURE must name the fixture directory}"
printf '%s\n' "$*" >> "$fixture/calls.log"

# gh's documented flags for the subcommands this script may use
# (`gh <subcommand> --help`). Keep the list honest: a flag added here that gh
# does not define re-opens the hole this fixture exists to close.
flags_for() {
  case "$1" in
    "pr list")
      echo "--app -a --assignee -A --author -B --base -d --draft -H --head"
      echo "--jq -q --json -l --label -L --limit -S --search -s --state"
      echo "--template -t --web -w --repo -R"
      ;;
    "pr create")
      echo "--assignee -a --base -B --body -b --body-file -F --draft -d"
      echo "--dry-run --editor -e --fill -f --fill-first --fill-verbose"
      echo "--head -H --label -l --milestone -m --no-maintainer-edit"
      echo "--project -p --recover -r --reviewer -T --template -t --title"
      echo "--web -w --repo -R"
      ;;
    "pr comment")
      echo "--body -b --body-file -F --create-if-none --delete-last"
      echo "--edit-last --editor -e --web -w --yes --repo -R"
      ;;
    "issue list")
      echo "--app -a --assignee -A --author -q --jq --json -l --label"
      echo "--limit -L --mention -m --milestone -S --search -s --state"
      echo "--template -t --type --web -w --repo -R"
      ;;
    "issue close")
      echo "--comment -c --duplicate-of --reason -r --repo -R"
      ;;
    "issue view")
      echo "--assignee -a --author -A --comments -c --label -l --limit -L"
      echo "--milestone -m --jq -q --json --template -t --state -s --web -w --repo -R"
      ;;
    "issue edit")
      echo "--add-assignee -a --add-label -l --add-project -p --add-reviewer"
      echo "--body -b --body-file -F --milestone -m --remove-assignee"
      echo "--remove-label --remove-project --remove-reviewer --repo -R"
      echo "--title"
      ;;
    "issue comment")
      echo "--body -b --body-file -F --create-if-none --delete-last"
      echo "--edit-last --editor -e --web -w --yes --repo -R"
      ;;
    "issue create")
      echo "--assignee -a --blocked-by --blocking --body -b --body-file -F"
      echo "--editor -e --label -l --milestone -m --parent --project -p"
      echo "--recover -T --template -t --title --type --web -w --repo -R"
      ;;
    "label create")
      echo "--color -c --description -d --force -f --repo -R"
      ;;
    "api")
      echo "--jq -q --method -X --paginate --slurp -s --input -i --template -t"
      echo "--cache --header -H --field -f --repo -R"
      ;;
    *)
      return 1
      ;;
  esac
}

value_of() {
  local want="$1" prev="" arg
  shift
  for arg in "$@"; do
    case "$arg" in
      "$want"=*) printf '%s' "${arg#*=}"; return 0 ;;
    esac
    if [ "$prev" = "$want" ]; then
      printf '%s' "$arg"
      return 0
    fi
    prev="$arg"
  done
  return 1
}

through_jq() {
  local expr
  if expr="$(value_of --jq "$@" || value_of -q "$@")"; then
    # gh has its own `--jq` engine; the fixture stands in for it with python3,
    # which the host already carries, so this gate never skips. Only the
    # expression shapes the script asks for are rendered — anything else fails
    # loudly rather than echoing the payload.
    python3 -c "
import json, sys

def render(value):
    if value is True:
        return \"true\"
    if value is False:
        return \"false\"
    if value is None:
        return \"null\"
    if isinstance(value, str):
        return value
    return json.dumps(value, separators=(\",\", \":\"))

def dig(item, path):
    cursor = item
    for part in path.split(\".\"):
        if part != \"\":
            cursor = cursor[part]
    return cursor

def expand(item, template):
    out, index = [], 0
    while index < len(template):
        if template.startswith(\"\\(\", index):
            end = template.index(\")\", index)
            out.append(render(dig(item, template[index + 2:end])))
            index = end + 1
        elif template[index] == \"\\\\\" and index + 1 < len(template):
            out.append({\"t\": \"\\t\", \"n\": \"\\n\"}.get(template[index + 1],
                                                  template[index + 1]))
            index += 2
        else:
            out.append(template[index])
            index += 1
    return \"\".join(out)

expr = sys.argv[1]
rows = json.load(sys.stdin)

# The shapes are matched on substrings rather than one exact escaped literal: a
# whitespace-only difference in the script expression must not turn a faithful
# fixture into a crash, and each shape is still distinguished by what it selects.
if \"commit.sha\" in expr:
    print(rows[\"commit\"][\"sha\"])
elif \"headRefOid\" in expr:
    for row in rows:
        print(\"%s %s %s\" % (row[\"number\"], row[\"state\"], row[\"headRefOid\"]))
elif \"gsub\" in expr:
    # The record query: tab-separated, body newlines collapsed. An empty list
    # prints nothing at all.
    for row in rows:
        print(\"%s\\t%s\" % (row[\"number\"], row[\"body\"].replace(\"\\n\", \" \")))
elif \".[0].number\" in expr:
    print(rows[0][\"number\"] if rows else \"\")
elif \".[]\" in expr and \"body\" in expr:
    # `.[]` over an empty array prints nothing - the shape the script relies on.
    # It is NOT `.[0] | \"...\"`, which real gh renders as `null null` for an
    # empty list: that once read as a record numbered null and blocked the
    # sweep forever.
    for row in rows:
        print(\"%s\\t%s\" % (row[\"number\"], row[\"body\"]))
else:
    sys.stderr.write(\"gh: fixture --jq does not implement: %s\\n\" % expr)
    raise SystemExit(1)
" "$expr"
  else
    cat
  fi
}

sub=""
case "${1:-}" in
  pr|issue|label)
    sub="${1:-} ${2:-}"
    shift 2 || exit 1
    ;;
  api)
    sub="api"
    shift || exit 1
    ;;
  *)
    echo "gh: unknown command: ${1:-}" >&2
    exit 1
    ;;
esac

allowed="$(flags_for "$sub")" || {
  echo "gh: unknown subcommand for this fixture: $sub" >&2
  exit 1
}
allowed=" $(printf '%s' "$allowed" | tr '\n' ' ')"

# The assertion this fixture exists for: every flag-shaped token must be one gh
# defines for this subcommand.
for token in "$@"; do
  case "$token" in
    --*=*) flag="${token%%=*}" ;;
    --*) flag="$token" ;;
    -[A-Za-z]) flag="$token" ;;
    *) continue ;;
  esac
  case "$allowed" in
    *" $flag "*) ;;
    *)
      echo "gh: unknown flag: $flag (for \"gh $sub\")" >&2
      exit 1
      ;;
  esac
done

case "$sub" in
  "pr list")
    through_jq "$@" < "$fixture/prs.json"
    ;;
  "pr create")
    # The denial the fallback handles, and an unrelated failure that must stay
    # fatal. Both opted into by the test.
    if [ -n "${PROMOTE_DENY_PR_CREATE:-}" ]; then
      echo "pull request create failed: GraphQL: GitHub Actions is not permitted to create or approve pull requests (createPullRequest)" >&2
      exit 1
    fi
    if [ -n "${PROMOTE_FAIL_PR_CREATE:-}" ]; then
      echo "pull request create failed: GraphQL: something else broke" >&2
      exit 1
    fi
    echo "https://github.com/arrrrny/zuraffa_codegen/pull/999"
    ;;
  "pr comment")
    ;;
  "issue list")
    through_jq "$@" < "$fixture/issues.json"
    ;;
  "issue close")
    number=""
    for token in "$@"; do
      case "$token" in
        -*) continue ;;
        *) number="$token"; break ;;
      esac
    done
    [ -n "$number" ] || { echo "gh: issue close needs a number" >&2; exit 1; }
    printf '%s\n' "$number" >> "$fixture/closed.txt"
    ;;
  "issue view")
    # `gh issue view <n> --json body --jq .body` — the record body the script
    # reads before refreshing the marker. Prints the stored body verbatim.
    number=""
    for token in "$@"; do
      case "$token" in
        -*) continue ;;
        *) number="$token"; break ;;
      esac
    done
    python3 - "$fixture/issues.json" "$number" <<'PY'
import json, sys
issues = json.load(open(sys.argv[1]))
want = sys.argv[2]
for issue in issues:
    if str(issue["number"]) == want:
        sys.stdout.write(issue["body"])
        sys.exit(0)
sys.stderr.write("gh: issue not found: %s\n" % want)
sys.exit(1)
PY
    ;;
  "issue edit")
    # `gh issue edit <n> --body-file <file>` — records the edited body so a
    # test can assert what the record's body became.
    number=""
    body_file=""
    prev=""
    for token in "$@"; do
      case "$token" in
        --body-file) prev="body_file" ;;
        --body-file=*) body_file="${token#*=}" ;;
        --repo|-R) prev="repo" ;;
        -*) continue ;;
        *)
          if [ "$prev" = "body_file" ]; then
            body_file="$token"
            prev=""
          elif [ -z "$number" ]; then
            number="$token"
          fi
          prev=""
          ;;
      esac
    done
    if [ -z "$body_file" ] || [ ! -f "$body_file" ]; then
      echo "gh: issue edit needs --body-file <file>" >&2
      exit 1
    fi
    printf '%s\n' "$number" >> "$fixture/edited.txt"
    cp "$body_file" "$fixture/edited-body.txt"
    ;;
  "issue comment")
    number=""
    for token in "$@"; do
      case "$token" in
        -*) continue ;;
        *) number="$token"; break ;;
      esac
    done
    printf '%s\n' "$number" >> "$fixture/commented.txt"
    ;;
  "issue create")
    title="$(value_of --title "$@" || value_of -t "$@" || true)"
    label="$(value_of --label "$@" || value_of -l "$@" || true)"
    printf '%s\t%s\n' "$title" "$label" >> "$fixture/created.txt"
    ;;
  "label create")
    printf '%s\n' "$*" >> "$fixture/labels.txt"
    ;;
  api)
    # `branches/<name>` for a branch the fixture knows; 404 otherwise, exactly
    # as gh answers for a branch that does not exist.
    url=""
    for token in "$@"; do
      case "$token" in
        -*) continue ;;
        *) url="$token"; break ;;
      esac
    done
    if [ -f "$fixture/branch.json" ]; then
      through_jq "$@" < "$fixture/branch.json"
    else
      echo "gh: Branch not found (HTTP 404)" >&2
      exit 1
    fi
    ;;
esac
''';

  late Directory fixture;

  String path(String relative) => '${fixture.path}/$relative';

  List<String> readLines(String relative) {
    final file = File(path(relative));
    if (!file.existsSync()) return const <String>[];
    return const LineSplitter()
        .convert(file.readAsStringSync())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  /// A two-line body with the batch marker the gate reconciles on.
  String recordBody(String batch) =>
      '<!-- mutation-ratchet batch=$batch -->\n'
      'The ratchet swept a batch clean and pushed the branch.\n';

  /// Writes the fixture repo: a `gh` stand-in on `PATH`, the PRs known for the
  /// branch, and the open stand-down records.
  String install({
    List<Map<String, String>> prs = const <Map<String, String>>[],
    List<Map<String, Object>> issues = const <Map<String, Object>>[],
    String? branchSha,
  }) {
    final created = Directory.systemTemp.createTempSync('zfc_promote_');
    fixture = created;
    addTearDown(() {
      if (created.existsSync()) created.deleteSync(recursive: true);
    });

    final bin = Directory(path('bin'))..createSync(recursive: true);
    final gh = File('${bin.path}/gh')..writeAsStringSync(ghStub);
    final chmod = Process.runSync('chmod', ['+x', gh.path]);
    expect(
      chmod.exitCode,
      0,
      reason: 'the fixture gh must be executable:\n${chmod.stderr}',
    );

    File(path('prs.json')).writeAsStringSync(jsonEncode(prs));
    File(path('issues.json')).writeAsStringSync(jsonEncode(issues));
    if (branchSha != null) {
      File(path('branch.json')).writeAsStringSync(
        jsonEncode(<String, Object>{
          'commit': <String, String>{'sha': branchSha},
        }),
      );
    }
    File(path('closed.txt')).writeAsStringSync('');
    File(path('commented.txt')).writeAsStringSync('');
    File(path('created.txt')).writeAsStringSync('');
    File(path('labels.txt')).writeAsStringSync('');
    return bin.path;
  }

  /// A clone with one uncommitted change, a commit identity, and a local `main`
  /// the promotion can branch from — the shape `.promote` expects on entry.
  Directory promoteCheckout() {
    final dir = Directory.systemTemp.createTempSync('zfc_promote_git_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    for (final command in <List<String>>[
      ['init', '-q', '-b', 'main'],
      ['config', 'user.name', 'Test'],
      ['config', 'user.email', 'test@example.com'],
      ['config', 'commit.gpgsign', 'false'],
    ]) {
      final init = Process.runSync('git', command, workingDirectory: dir.path);
      expect(
        init.exitCode,
        0,
        reason: 'git ${command.join(' ')}: ${init.stderr}',
      );
    }
    File('${dir.path}/mutation-scope.xml').writeAsStringSync('<mutations/>\n');
    expect(
      Process.runSync('git', [
        'add',
        '-A',
      ], workingDirectory: dir.path).exitCode,
      0,
    );
    expect(
      Process.runSync('git', [
        'commit',
        '-q',
        '-m',
        'base',
      ], workingDirectory: dir.path).exitCode,
      0,
    );
    // The sweep's promotion: an uncommitted edit the script commits, then
    // `origin` is the checkout itself, so the force-push lands locally.
    File('${dir.path}/mutation-scope.xml')
        .writeAsStringSync('<mutations><files/></mutations>\n');
    final remote = Process.runSync('git', [
      'remote',
      'add',
      'origin',
      dir.path,
    ], workingDirectory: dir.path);
    expect(
      remote.exitCode,
      0,
      reason:
          'origin must exist or the promotion cannot push:\n${remote.stderr}',
    );
    // A `main` ref for the branch-create step to fall back to.
    Process.runSync('git', ['branch', 'main'], workingDirectory: dir.path);
    return dir;
  }

  ProcessResult run(
    String binPath,
    List<String> args, {
    Directory? workingDirectory,
    Map<String, String> extraEnv = const <String, String>{},
    String? output,
  }) {
    final env = <String, String>{
      'PATH': '$binPath:${Platform.environment['PATH'] ?? ''}',
      'PROMOTE_FIXTURE': fixture.path,
      'PROMOTION_ISSUE_TITLE':
          'mutation ratchet: promotion batch waiting for a pull request',
      ...extraEnv,
    };
    if (output != null) env['GITHUB_OUTPUT'] = output;
    return Process.runSync(
      'bash',
      <String>[script, ...args, '--repo', 'arrrrny/zuraffa_codegen'],
      workingDirectory: workingDirectory?.path,
      environment: env,
    );
  }

  group('gate', () {
    test('no PR and no record leaves the sweep free to run', () {
      final bin = install();
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(File(output).readAsStringSync(), contains('blocked=\n'));
      expect(readLines('closed.txt'), isEmpty);
    });

    test('an open PR for the branch stands the run down', () {
      final bin = install(
        prs: <Map<String, String>>[
          <String, String>{
            'number': '301',
            'state': 'OPEN',
            'headRefOid': 'aaaa1111',
          },
        ],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(File(output).readAsStringSync(), contains('blocked=301'));
    });

    test('a waiting record stands the run down', () {
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{'number': 302, 'body': recordBody('bbbb2222')},
        ],
        branchSha: 'bbbb2222',
        prs: const <Map<String, String>>[],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(File(output).readAsStringSync(), contains('blocked=302'));
      expect(readLines('closed.txt'), isEmpty);
    });

    test('the record closes once its own batch has a PR', () {
      // The stall finding: both facts present, and nothing used to reconcile
      // them, so the ratchet stayed green and stopped forever.
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{'number': 302, 'body': recordBody('bbbb2222')},
        ],
        branchSha: 'bbbb2222',
        prs: <Map<String, String>>[
          <String, String>{
            'number': '303',
            'state': 'MERGED',
            'headRefOid': 'bbbb2222',
          },
        ],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(
        readLines('closed.txt'),
        <String>['302'],
        reason:
            'a record whose batch has a PR must close, or the next run stands '
            'down again and the ratchet never resumes:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(
        File(output).readAsStringSync(),
        contains('blocked=\n'),
        reason: 'the sweep is free to run once the record is reconciled',
      );
    });

    test('an earlier batch\'s PR cannot close a later record', () {
      // The branch is force-pushed per batch, so a PR from an earlier batch has
      // the same head branch and a different tip. Closing on the branch alone
      // would silently abandon the batch this record is actually waiting for.
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{'number': 302, 'body': recordBody('cccc3333')},
        ],
        branchSha: 'cccc3333',
        prs: <Map<String, String>>[
          <String, String>{
            'number': '299',
            'state': 'MERGED',
            'headRefOid': 'aaaa1111',
          },
        ],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(readLines('closed.txt'), isEmpty);
      expect(File(output).readAsStringSync(), contains('blocked=302'));
    });

    test('a record whose branch is gone closes as stale', () {
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{'number': 302, 'body': recordBody('')},
        ],
        prs: const <Map<String, String>>[],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(
        readLines('closed.txt'),
        <String>['302'],
        reason:
            'a markerless record whose branch no longer exists can never get a '
            'PR, so it must not hold the ratchet down:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(File(output).readAsStringSync(), contains('blocked=\n'));
    });

    test('a markerless record waits on the branch tip, not on nothing', () {
      // A record filed before the marker existed: reconciled against the branch
      // tip, so the PR pushed from that tip still closes it.
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{
            'number': 302,
            'body': 'The ratchet swept a batch clean (no marker).\n',
          },
        ],
        branchSha: 'dddd4444',
        prs: <Map<String, String>>[
          <String, String>{
            'number': '304',
            'state': 'OPEN',
            'headRefOid': 'dddd4444',
          },
        ],
      );
      final output =
          '${Directory.systemTemp.createTempSync('zfc_out_').path}/o';
      addTearDown(
        () => Directory(File(output).parent.path).deleteSync(recursive: true),
      );

      final result = run(bin, <String>['gate'], output: output);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(readLines('closed.txt'), <String>['302']);
      expect(File(output).readAsStringSync(), contains('blocked=304'));
    });
  });

  group('promote', () {
    test('a denial files one record with the dedicated label', () {
      final bin = install();
      final dir = promoteCheckout();

      final result = run(
        bin,
        <String>['promote'],
        workingDirectory: dir,
        extraEnv: <String, String>{
          'PROMOTE_DENY_PR_CREATE': '1',
          'GITHUB_RUN_ID': '1234',
        },
      );

      expect(
        result.exitCode,
        0,
        reason:
            'the denial is the one failure this step handles:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(
        readLines('created.txt'),
        <String>[
          'mutation ratchet: promotion batch waiting for a pull request\t'
              'mutation-promotion',
        ],
        reason:
            'the record is filed once, under its own label. Filing it under the '
            'shared `mutation` label makes a clean batch read as a surviving '
            'mutant and lets `--force` rewrite that label:\n${result.stdout}',
      );
      expect(
        readLines('labels.txt'),
        isNotEmpty,
        reason: 'the label is created idempotently before the issue needs it',
      );
      expect(
        readLines('labels.txt').single,
        isNot(contains('--force')),
        reason:
            '`--force` rewrites the label\'s colour and description, reverting '
            'every human edit on the next run',
      );
    });

    test('an unrelated pr-create failure stays fatal', () {
      final bin = install();
      final dir = promoteCheckout();

      final result = run(
        bin,
        <String>['promote'],
        workingDirectory: dir,
        extraEnv: <String, String>{'PROMOTE_FAIL_PR_CREATE': '1'},
      );

      expect(
        result.exitCode,
        1,
        reason:
            'swallowing a real create failure would turn a broken promotion '
            'into a green run:\n${result.stdout}${result.stderr}',
      );
      expect(
        readLines('created.txt'),
        isEmpty,
        reason: 'only the denial files a record',
      );
    });

    test('an existing record is commented on, never duplicated', () {
      final bin = install(
        issues: <Map<String, Object>>[
          <String, Object>{'number': 302, 'body': recordBody('aaaa1111')},
        ],
      );
      final dir = promoteCheckout();

      final result = run(
        bin,
        <String>['promote'],
        workingDirectory: dir,
        extraEnv: <String, String>{'PROMOTE_DENY_PR_CREATE': '1'},
      );

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(
        readLines('created.txt'),
        isEmpty,
        reason: 'a second record would split the stand-down across two rows',
      );
      expect(readLines('commented.txt'), <String>['302']);
    });

    test(
      "an existing record's body marker is refreshed to the current batch",
      () {
        // The stall: `gate` reconciles on the marker in the record's BODY, so a
        // record that is only commented on still names the previous batch and
        // the new promotion never matches it. Refresh the marker in place.
        final bin = install(
          issues: <Map<String, Object>>[
            <String, Object>{'number': 302, 'body': recordBody('aaaa1111')},
          ],
        );
        final dir = promoteCheckout();

        final result = run(
          bin,
          <String>['promote'],
          workingDirectory: dir,
          extraEnv: <String, String>{'PROMOTE_DENY_PR_CREATE': '1'},
        );

        expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
        expect(
          readLines('created.txt'),
          isEmpty,
          reason: 'refreshing the record must not file a second stand-down',
        );
        expect(readLines('edited.txt'), <String>[
          '302',
        ], reason: 'the existing record is edited, not only commented on');

        // The batch is the commit the script just pushed; the edited body must
        // name it in the marker the gate reads and must not keep the stale one.
        final batch = Process.runSync('git', [
          'rev-parse',
          'HEAD',
        ], workingDirectory: dir.path).stdout.toString().trim();
        final editedBody = File(path('edited-body.txt')).readAsStringSync();
        expect(
          editedBody,
          contains('mutation-ratchet batch=$batch'),
          reason: 'the record body must carry the current batch marker',
        );
        expect(
          editedBody,
          isNot(contains('mutation-ratchet batch=aaaa1111')),
          reason: 'the stale marker must be replaced, not duplicated',
        );
      },
    );

    test('an allowed create opens the PR and files nothing', () {
      final bin = install();
      final dir = promoteCheckout();

      final result = run(bin, <String>['promote'], workingDirectory: dir);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(result.stdout, contains('https://github.com/'));
      expect(readLines('created.txt'), isEmpty);
      expect(readLines('labels.txt'), isEmpty);
    });

    test('the fixture rejects the flag real gh rejects', () {
      // `--force` is the historical hazard here: it rewrites a shared label.
      // The gate above asserts the script never passes it; this pins that the
      // fixture would have caught it had the script been written that way.
      final bin = install();
      final allowed = Process.runSync(
        '$bin/gh',
        <String>[
          'label',
          'create',
          'mutation-promotion',
          '--color',
          '1D76DB',
          '--description',
          'Ratchet batch waiting for its PR',
        ],
        environment: <String, String>{'PROMOTE_FIXTURE': fixture.path},
      );
      expect(
        allowed.exitCode,
        0,
        reason: 'the fixture must accept the command the script actually runs',
      );

      final rejection = Process.runSync(
        '$bin/gh',
        <String>['pr', 'list', '--repo', 'x/y', '--arg', 'n', '1'],
        environment: <String, String>{'PROMOTE_FIXTURE': fixture.path},
      );
      expect(rejection.exitCode, isNot(0));
      expect(rejection.stderr.toString(), contains('unknown flag: --arg'));
    });
  });

  group('deps_autoupdate', () {
    test('rejects 0.18.1 -> 0.20.1 as breaking and never bumps onto a prerelease', () {
      // The script computes its plan in python and queries pub.dev through
      // urllib.request.urlopen; a PYTHON shim pins the two answers so the plan
      // is deterministic. On the unfixed script this is red: 0.18.1 -> 0.20.1
      // prints BUMP (same-major check ignores the 0.x minor) and the -dev.1
      // latest prints BUMP too (the suffix is dropped, so the prerelease is
      // treated as the stable 2.1.0).
      final scratch = Directory.systemTemp.createTempSync('depsupd_2089_');
      addTearDown(() => scratch.deleteSync(recursive: true));
      final scripts = Directory('${scratch.path}/scripts')..createSync();
      final copied = File('${scripts.path}/deps_autoupdate.sh')
        ..writeAsStringSync(
          File('scripts/deps_autoupdate.sh').readAsStringSync(),
        );
      expect(Process.runSync('chmod', ['+x', copied.path]).exitCode, 0);

      File('${scratch.path}/pubspec.yaml').writeAsStringSync('''
name: fixture
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  demo_zero_x: ^0.18.1
  demo_pre: ^2.0.0
''');

      // PYTHON shim: serve canned pub.dev answers, then run the script's own
      // python program with urllib.request.urlopen patched.
      final py = File('${scratch.path}/python')
        ..writeAsStringSync(r'''#!/usr/bin/env bash
set -uo pipefail
prog_spec="${2:-}"
tmp="$(mktemp)"
cat > "$tmp"
FAKE_PROG="$tmp" FAKE_PUBSPEC="$prog_spec" FAKE_VERSIONS="${FAKE_VERSIONS:-}" \
  python3 -c '
import os, sys, json, io, urllib.request
real = urllib.request.urlopen
def fake(url, *a, **k):
    for item in os.environ.get("FAKE_VERSIONS", "").split(";"):
        pkg, _, ver = item.partition("=")
        if pkg and pkg in url:
            return io.BytesIO(json.dumps({"latest": {"version": ver}}).encode())
    return real(url, *a, **k)
urllib.request.urlopen = fake
src = open(os.environ["FAKE_PROG"]).read()
sys.argv = ["python", os.environ["FAKE_PUBSPEC"]]
exec(compile(src, "<plan>", "exec"), {"__name__": "__main__"})
'
status=$?
rm -f "$tmp"
exit $status
''');
      expect(Process.runSync('chmod', ['+x', py.path]).exitCode, 0);

      final result = Process.runSync(
        'bash',
        [copied.path, '--dry-run', '--no-issue'],
        environment: <String, String>{
          'PATH': Platform.environment['PATH'] ?? '',
          'PYTHON': py.path,
          'FAKE_VERSIONS': 'demo_zero_x=0.20.1;demo_pre=2.1.0-dev.1',
        },
      );

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(
        result.stdout,
        contains('HOLD  demo_zero_x'),
        reason:
            '0.x minor bumps are breaking, not non-breaking:\n'
            '${result.stdout}',
      );
      expect(
        result.stdout,
        isNot(contains('BUMP  demo_zero_x')),
        reason: '0.18.1 -> 0.20.1 must not bump the floor',
      );
      expect(
        result.stdout,
        isNot(contains('BUMP  demo_pre')),
        reason:
            'a prerelease latest must not be auto-bumped onto:\n'
            '${result.stdout}',
      );
      expect(
        result.stdout,
        isNot(contains('HOLD  demo_pre')),
        reason:
            'a prerelease latest is not a breaking stable change:\n'
            '${result.stdout}',
      );
    });
  });
}
