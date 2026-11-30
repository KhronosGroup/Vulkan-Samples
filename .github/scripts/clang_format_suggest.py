#!/usr/bin/env python3
# Copyright (c) 2026, Holochip Corporation
#
# SPDX-License-Identifier: Apache-2.0
#
# Licensed under the Apache License, Version 2.0 the "License";
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Turn a clang-format patch into GitHub review suggestions on a pull request.

Runs from the clang-format-suggest workflow. The patch comes from an untrusted pull
request, so it is only ever parsed as text and its contents are only ever sent to
the GitHub API. It is never applied to a checkout or executed.

Environment: GH_TOKEN, REPO, PR_NUMBER, HEAD_SHA. Argument: path to a `git diff -U0` patch.
"""

import json
import os
import re
import subprocess
import sys

MARKER = "<!-- clang-format-suggest -->"
MAX_SUGGESTIONS = 50
MAX_PATCH_COMMENT = 60000

HUNK_RE = re.compile(r"^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@")


def gh(args, payload=None):
    cmd = ["gh", "api"] + args
    if payload is not None:
        cmd += ["--input", "-"]
    result = subprocess.run(cmd, input=json.dumps(payload) if payload is not None else None,
                            capture_output=True, text=True)
    return result


def parse_patch(text):
    """Return (hunks, ok). Each hunk is (path, old_start, old_count, new_lines)."""
    hunks = []
    path = None
    current = None
    for line in text.splitlines():
        if line.startswith("diff --git "):
            current = None
            path = None
        elif line.startswith("+++ "):
            name = line[4:].split("\t")[0]
            path = name[2:] if name.startswith("b/") else None
        elif line.startswith("@@"):
            m = HUNK_RE.match(line)
            if not m or not path:
                current = None
                continue
            old_start = int(m.group(1))
            old_count = int(m.group(2)) if m.group(2) is not None else 1
            current = (path, old_start, old_count, [])
            hunks.append(current)
        elif current is not None and line.startswith("+"):
            current[3].append(line[1:])
    return hunks


def main():
    repo = os.environ["REPO"]
    pr = os.environ["PR_NUMBER"]
    head_sha = os.environ["HEAD_SHA"]
    with open(sys.argv[1], encoding="utf-8", errors="replace") as f:
        patch = f.read()
    if not patch.strip():
        return 0

    hunks = parse_patch(patch)
    # Pure insertions have no line to anchor a suggestion to; they go in the patch comment.
    suggestible = [h for h in hunks if h[2] > 0]
    complete = len(suggestible) == len(hunks) and 0 < len(hunks) <= MAX_SUGGESTIONS

    if complete:
        comments = []
        for path, start, count, new_lines in suggestible:
            body = "```suggestion\n" + "".join(l + "\n" for l in new_lines) + "```"
            comment = {"path": path, "line": start + count - 1, "side": "RIGHT", "body": body}
            if count > 1:
                comment["start_line"] = start
                comment["start_side"] = "RIGHT"
            comments.append(comment)
        review = {
            "commit_id": head_sha,
            "event": "COMMENT",
            "body": MARKER + "\nThe Clang Format Check found formatting that differs from the project style "
                    "(clang-format 21.1.8). Use **Add suggestions to batch**, then **Commit suggestions**, "
                    "to apply all of it from the browser. No local tools are needed.",
            "comments": comments,
        }
        if gh([f"repos/{repo}/pulls/{pr}/reviews", "-X", "POST"], review).returncode == 0:
            return 0
        print("Review with suggestions was rejected, falling back to a patch comment.", file=sys.stderr)

    shown = patch if len(patch) <= MAX_PATCH_COMMENT else patch[:MAX_PATCH_COMMENT] + "\n... (truncated)\n"
    body = (MARKER + "\nThe Clang Format Check found formatting that differs from the project style "
            "(clang-format 21.1.8). The changes could not be offered as inline suggestions. "
            "Save the patch below as `fix.patch` and run `git apply fix.patch`.\n\n"
            "<details><summary>Formatting patch</summary>\n\n```diff\n" + shown + "```\n</details>")

    existing = gh([f"repos/{repo}/issues/{pr}/comments", "--paginate", "--jq",
                   f'.[] | select(.body | startswith("{MARKER}")) | .id'])
    ids = existing.stdout.split() if existing.returncode == 0 else []
    if ids and ids[-1].isdigit():
        result = gh([f"repos/{repo}/issues/comments/{ids[-1]}", "-X", "PATCH"], {"body": body})
    else:
        result = gh([f"repos/{repo}/issues/{pr}/comments", "-X", "POST"], {"body": body})
    if result.returncode != 0:
        print(result.stderr, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
