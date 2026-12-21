namespace schema_jsonmodel;
import std;
import .internal.model_rules;
import .internal.model_val;
import json;
// path is a pointer into the expanded schema, not a sample instance.
struct Field { path: u8[..1024], name: u8[..255], type_name: u8[..16], parent: i64, required: bool, nullable: bool, closed: bool }
inline fn jsonmodel_diagnostic(rc: i64) -> const u8[:] {
    if rc == 9 { return "required property has no declared type"; }
    if rc == 10 { return "model field or path limit"; }
    return model_rules::validate_diagnostic(rc);
}
inline fn required(p: const model_val::Pool&, id: i64, name: const u8[:]) -> bool {
    let items = model_val::obj_get(p, id, "required");
    for i in model_val::arr_len(p, items) { if model_val::as_str(p, model_val::arr_get(p, items, i)) == name { return true; } }
    return false;
}
recursive fn visit(p: const model_val::Pool&, id: i64, key: const u8[:], base: const u8[:], parent: i64, mandatory: bool, fields: Field[>..]&, path: u8[>..]&) -> i64 {
    if base.len > 1024 || key.len > 255 || fields.len >= 4096 { return model_rules::at(path, base, 10); }
    let index = fields.len; let t = model_val::obj_get_str(p, id, "type");
    let extra = model_val::obj_get(p, id, "additionalProperties");
    let closed = model_rules::kind(p, extra) == 1 && !p.vals[extra].bval;
    fields.push(Field { base, key, t, parent, mandatory, model_val::obj_get_bool(p, id, "nullable", false), closed });
    if t == "object" {
        let props = model_val::obj_get(p, id, "properties"); let req = model_val::obj_get(p, id, "required");
        for i in model_val::arr_len(p, req) {
            let name = model_val::as_str(p, model_val::arr_get(p, req, i));
            if !model_val::obj_has(p, props, name) { return model_rules::at(path, model_rules::index_path(model_rules::child(base, "required"), i), 9); }
        }
        if props >= 0 {
            var pos = p.vals[props].first;
            while pos >= 0 {
                let e = p.entries[pos]; pos = e.next; let name = model_val::sget(p, e.key);
                let sub = model_rules::child(model_rules::child(base, "properties"), name);
                let code = visit(p, e.val, name, sub, index, required(p, id, name), fields, path); if code != 0 { return code; }
            }
        }
        if model_rules::kind(p, extra) == 6 { return visit(p, extra, "", model_rules::child(base, "additionalProperties"), index, false, fields, path); }
    }
    if t == "array" {
        let child = model_val::obj_get(p, id, "items");
        if child >= 0 { return visit(p, child, "", model_rules::child(base, "items"), index, false, fields, path); }
    }
    return 0;
}
fn infer_model(schema: const u8[:], fields: Field[>..]&, plan: u8[>..]&, path: u8[>..]&) -> i64 {
    var expanded = str(""); let rc = model_rules::emit_validator(schema, expanded, path); if rc != 0 { return rc; }
    var p = model_val::Pool { .. }; let root = model_rules::decode(p, expanded); if root < 0 { return model_rules::at(path, "#", 1); }
    var draft: Field[>..] = [];
    let code = visit(p, root, "", "#", -1, true, draft, path); if code != 0 { return code; }
    fields.clear(); for item in draft { fields.push(item); }
    plan.clear(); plan.append(expanded); return 0;
}
fn read_sample(plan: const u8[:], sample: const u8[:], path: u8[>..]&) -> i64 {
    return model_rules::validate(plan, sample, path);
}
fn export_model(fields: const Field[:], out: u8[>..]&) {
    out.clear(); out.push(91);
    for i in fields.len {
        let f = fields[i]; if i != 0 { out.push(44); }
        out.append("{\"path\":"); json::format_string(out, f.path);
        out.append(",\"name\":"); json::format_string(out, f.name);
        out.append(",\"type\":"); json::format_string(out, f.type_name);
        out.append(",\"parent\":"); json::format_int(out, f.parent);
        out.append(",\"required\":"); json::format_bool(out, f.required);
        out.append(",\"nullable\":"); json::format_bool(out, f.nullable);
        out.append(",\"closed\":"); json::format_bool(out, f.closed);
        out.push(125);
    }
    out.push(93);
}
inline fn find_field(fields: const Field[:], path: const u8[:]) -> i64 {
    for i in fields.len {
        if fields[i].path[..] == path { return i; }
    }
    return -1;
}
inline fn required_count(fields: const Field[:]) -> i64 {
    var n: i64 = 0;
    for i in fields.len {
        if fields[i].required { n += 1; }
    }
    return n;
}
inline fn child_count(fields: const Field[:], parent_idx: i64) -> i64 {
    var n: i64 = 0;
    for i in fields.len {
        if fields[i].parent == parent_idx { n += 1; }
    }
    return n;
}
