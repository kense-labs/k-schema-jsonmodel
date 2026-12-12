import std;
import schema_jsonmodel from "..";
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
    assert(schema_jsonmodel::jsonmodel_diagnostic(9) == "required property has no declared type"); print("E2E OK");
}
