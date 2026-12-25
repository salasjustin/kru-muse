# One-time Linear import

`import_project` brings one Linear project into one trail product. The importing bot owns the product it creates, so the imported items are its todos and keep their statuses.

1. **Choose the product's own key**, 2–10 characters, never a Linear team key such as `ABC`: many projects share a team key. Changing it later needs the `admin` action. Items are numbered under it by `createdAt`, oldest first, and each keeps its Linear identifier as `sourceKey`, which still finds it.
2. **Read the whole Linear project** with Linear's tools: the project; its issues with archived ones, oldest first, every page; each issue on its own, since the list cuts descriptions short and leaves out attachments; each issue's comments; the project's status updates.
3. **Build one payload and call `import_project` once**, issues oldest first.
   - Product: `key`, and `externalRef`, the Linear project uuid.
   - Issue: `externalRef` is the Linear issue uuid, `sourceKey` the identifier (`ABC-187`), `status` the state name, `statusType` the state type (custom states like In Review map only through it), plus `title`, `description`, `labels`, `priority`, `estimate` in hours, `createdAt`, `completedAt` when done or canceled (Linear's `canceledAt` for a canceled one), `sourceAuthor`, and `links`: the attachments plus the Linear issue URL.
   - Comment: `externalRef` is the Linear comment uuid, with `body`, `createdAt` and `sourceAuthor`.
   - Health: `onTrack`/`atRisk`/`offTrack` become `on_track`/`at_risk`/`off_track`.
   - Over 16 MiB, split by issue across calls with the same product fields and key.
4. **Count check.** Linear issues read == `created.issues + updated.issues + unchanged.issues` in the result == items counted by paging `list_items` on the product to the end. Repeat for comments and status updates.
5. **Re-run the identical payload** before anyone edits the items, since a re-run writes the payload's values over changes made in trail. Every row comes back `unchanged`. Then `list_items` on the product with `full: true`: numbers in creation order, statuses mapped, dates kept.
6. **Any mismatch: do not switch over.** Report the numbers.

Track in Linear until steps 4 and 5 pass, then only in trail. The import carries no dependencies: add `dependsOn` afterwards for the work still open.
