# First use

A change owns what it first shows or sends, even when the file it uses is unchanged.

For each added call, route, import, schedule or enabled flag and each removed guard, search for another way a reader could already reach the same content. Use `git grep <name> <old>` against the version just before the change:

- working tree → `HEAD`
- commit → its parent
- range → its start
- branch or open PR → its merge base
- merged PR → the base branch just before the PR's first commit landed

Tests, stories and previews don't count. Unused exports and catalog entries count only in packages other repos install. Include only the newly exposed parts. A review covers the lines that render them, even without text. Text passes take only their newly visible or audible strings.
