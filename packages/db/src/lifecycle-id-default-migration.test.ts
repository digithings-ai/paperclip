import { readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";

describe("lifecycle id default migration", () => {
  it("repairs a bigint column and leaves an existing identity or default alone", async () => {
    const sql = await readFile(
      new URL("./migrations/0309_lifecycle_id_default.sql", import.meta.url),
      "utf8",
    );
    const journal = JSON.parse(
      await readFile(new URL("./migrations/meta/_journal.json", import.meta.url), "utf8"),
    ) as { entries: { idx: number; tag: string }[] };
    expect(sql).not.toContain("gen_random_uuid");
    expect(sql).toContain("expected bigint");
    expect(sql).toContain("id_identity = 'YES' OR id_default IS NOT NULL");
    expect(sql).toContain("nextval('resource_lifecycle_events_id_seq')");
    expect(journal.entries.at(-1)).toMatchObject({
      idx: 309,
      tag: "0309_lifecycle_id_default",
    });
  });
});
