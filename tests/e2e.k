import std;
import schema_jsonmodel from "..";
import schema_jsonmodel.internal.model_val;
import os;
fn main() {
    let schema = """
    {"type":"object","required":["spec"],"additionalProperties":false,
     "properties":{"spec":{"$ref":"#/$defs/Spec"},"tags":{"type":"object","additionalProperties":{"type":"string"}}},
     "$defs":{"Spec":{"type":"array","items":{"$ref":"#/$defs/Node"}},"Node":{"type":"object","properties":{"id":{"type":"integer"},"a/b":{"type":"string","nullable":true}},"required":["id"]}}}
    """;
    var fields: schema_jsonmodel::Field[>..] = []; var plan = str(""); var path = str("");
    assert(schema_jsonmodel::infer_model(schema, fields, plan, path) == 0 && fields.len == 7);
    assert(fields[0].parent == -1 && fields[0].closed && fields[1].required && fields[2].parent == 1 && fields[3].required);
    assert(fields[4].path[..] == "#/properties/spec/items/properties/a~1b" && fields[4].nullable && !fields[4].required);
    assert(fields[6].parent == 5 && fields[6].path[..] == "#/properties/tags/additionalProperties");
    var exported = str(""); schema_jsonmodel::export_model(fields, exported);
    let file = str("model-", random_seed()); var copy = str(""); assert(write_file_atomic(file, exported) && read_file(file, copy) && delete_file(file));
    assert(schema_jsonmodel::read_sample(plan, "{\"spec\":[{\"id\":7}]}", path) == 0);
    assert(schema_jsonmodel::read_sample(plan, "{\"spec\":[{\"id\":\"7\"}]}", path) == 5 && path[..] == "#/spec/0/id");
    let broken = "{\"type\":\"object\",\"properties\":{\"spec\":{\"$ref\":\"#/$defs/Missing\"}}}";
    assert(schema_jsonmodel::infer_model(broken, fields, plan, path) == 3 && path[..] == "#/properties/spec/$ref" && fields.len == 7);
    assert(schema_jsonmodel::infer_model("{\"type\":\"object\",\"required\":[\"x\"]}", fields, plan, path) == 9 && path[..] == "#/required/0");
    assert(schema_jsonmodel::read_sample(plan, "{\"spec\":[]}", path) == 0);
    var again: schema_jsonmodel::Field[>..] = []; var other = str("");
    assert(schema_jsonmodel::infer_model(schema, again, other, path) == 0 && other[..] == plan[..]);
    schema_jsonmodel::export_model(again, exported); assert(exported[..] == copy[..] && find(copy, "\"parent\":5") >= 0);
    assert(schema_jsonmodel::jsonmodel_diagnostic(9) == "required property has no declared type");
    assert(schema_jsonmodel::jsonmodel_diagnostic(10) == "model field or path limit");
    for code in 9 { assert(schema_jsonmodel::jsonmodel_diagnostic(code).len > 0); }
    assert(schema_jsonmodel::infer_model("{\"type\":\"boolean\",\"minimum\":1}", again, other, path) == 2);
    let enum_schema = "{\"type\":\"object\",\"additionalProperties\":{\"type\":\"string\",\"minLength\":1,\"maxLength\":10,\"enum\":[\"é中😀\"]}}";
    var ef: schema_jsonmodel::Field[>..] = []; var ep = str("");
    assert(schema_jsonmodel::infer_model(enum_schema, ef, ep, path) == 0);
    assert(schema_jsonmodel::read_sample(ep, "{\"k\":\"é中😀\"}", path) == 0);
    assert(schema_jsonmodel::read_sample(ep, "{\"k\":\"other\"}", path) == 8);
    assert(schema_jsonmodel::find_field(fields, "#/properties/spec/items/properties/a~1b") == 4);
    assert(schema_jsonmodel::find_field(fields, "#/missing") == -1);
    assert(schema_jsonmodel::required_count(fields) == 3);
    assert(schema_jsonmodel::child_count(fields, 0) == 2);
    exercise_val_branches();
    print("E2E OK");
}
fn exercise_val_branches() {
    var vp = model_val::Pool { .. };
    let rich = "{\"a\":null,\"b\":true,\"c\":false,\"d\":-7,\"e\":1.5,\"f\":1.0,\"g\":[],\"h\":[1,2],\"i\":{},\"s\":\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\\u00e9\\u4e2d\\uD83D\\uDE00\"}";
    let rid, rerr = model_val::parse_json(vp, rich);
    assert(rid >= 0 && rerr.len == 0);
    let bads = ["", "\"", "\"\\", "\"\\x\"", "\"\\u12\"", "\"\\uGGGG\"", "\"\x01\"", "{1}", "{\"a\"1}", "{\"a\":1", "{\"a\":1 2}", "{\"a\":@}", "[1", "[1 2]", "[@]", "-", "@", "1 2"];
    for b in bads { let bid, berr = model_val::parse_json(vp, b); assert(bid < 0 && berr.len > 0); }
    let dup_id, dup_err = model_val::parse_json(vp, "{\"a\":1,\"a\":2}"); assert(dup_id < 0 && dup_err.len > 0);
    let ksp = model_val::intern(vp, "a"); model_val::obj_set_span(vp, rid, ksp, model_val::new_int(vp, 9));
    let empty_sp = model_val::intern(vp, ""); assert(empty_sp.len == 0);
    assert(model_val::as_str(vp, rid).len == 0 && model_val::as_str(vp, -1).len == 0);
    let harr = model_val::obj_get(vp, rid, "h");
    assert(model_val::arr_get(vp, harr, 1) >= 0 && model_val::arr_get(vp, harr, 99) == -1 && model_val::arr_get(vp, -1, 0) == -1);
    let bid, berr2 = model_val::parse_json(vp, "{\"t\":\"True\",\"f\":\"FALSE\",\"i\":1,\"n\":null}"); assert(bid >= 0 && berr2.len == 0);
    assert(model_val::obj_get_bool(vp, bid, "t", false) && !model_val::obj_get_bool(vp, bid, "f", true) && model_val::obj_get_bool(vp, bid, "i", false) && !model_val::obj_get_bool(vp, bid, "n", false));
    var jout = str("");
    model_val::to_json(vp, rid, jout, 0, false); assert(jout.len > 10);
    jout.clear(); model_val::to_json(vp, rid, jout, 2, true); assert(jout.len > 10);
    jout.clear(); model_val::to_json(vp, rid, jout, 2, false); assert(jout.len > 10);
    jout.clear(); model_val::to_json(vp, -1, jout, 0, false); assert(jout[..] == "null");
}
