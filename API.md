# API Reference (`schema_jsonmodel`)

Namespace: `schema_jsonmodel`

## Types

- `struct Field { path: u8[..1024], name: u8[..255], type_name: u8[..16], parent: i64, required: bool, nullable: bool, closed: bool }`

## Functions

- `jsonmodel_diagnostic(rc: i64) -> const u8[:]` — Maps a numeric error code to its diagnostic message.
- `infer_model(schema: const u8[:], fields: Field[>..]&, plan: u8[>..]&, path: u8[>..]&) -> i64` — Expands `schema`, infers the flattened `Field` tree into `fields`, and writes the normalized validator plan to `plan`.
- `read_sample(plan: const u8[:], sample: const u8[:], path: u8[>..]&) -> i64` — Validates `sample` against `plan`.
- `export_model(fields: const Field[:], out: u8[>..]&) ` — Serializes `fields` as a JSON array into `out`.
- `find_field(fields: const Field[:], path: const u8[:]) -> i64` — Returns the index of the field with schema pointer `path`, or `-1`.
- `required_count(fields: const Field[:]) -> i64` — Returns the number of fields marked `required`.
- `child_count(fields: const Field[:], parent_idx: i64) -> i64` — Returns the number of direct children of `parent_idx`.
