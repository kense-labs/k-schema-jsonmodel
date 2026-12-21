import std;
import schema_jsonmodel from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; let types = ["boolean", "integer", "string", "array", "object"];
    let good = ["true", "2", "\"K\"", "[]", "{}"];
    for i in types.len { for req in 2 { for nullable in 2 { for mode in 3 {
        let prop = str("{\"type\":\"", types[i], "\",\"nullable\":", if nullable == 1 { "true" } else { "false" }, "}");
        let schema = str("{\"type\":\"object\",\"required\":", if req == 1 { "[\"x\"]" } else { "[]" }, ",\"properties\":{\"x\":", if mode == 0 { prop[..] } else if mode == 1 { "{\"$ref\":\"#/$defs/T\"}" } else { "{\"$ref\":\"#/$defs/Missing\"}" }, "},\"$defs\":{\"T\":", prop, "}}");
        var fields: schema_jsonmodel::Field[>..] = []; var plan = str("old"); var path = str("");
        let code = schema_jsonmodel::infer_model(schema, fields, plan, path);
        if mode == 2 {
            law(k, false, code == 0, code == 3 && fields.len == 0 && plan[..] == "old" && path[..] == "#/properties/x/$ref"); k += 1;
        } else {
            let shape = code == 0 && fields.len == 2 && fields[1].type_name[..] == types[i] && fields[1].name[..] == "x" && fields[1].parent == 0 && fields[1].nullable == (nullable == 1) && fields[1].required == (req == 1);
            for j in 7 {
                let sample = if j == 6 { str("{}") } else { str("{\"x\":", if j == 5 { "null" } else { good[j] }, "}") };
                let want = j == i || (j == 5 && nullable == 1) || (j == 6 && req == 0);
                let rc = schema_jsonmodel::read_sample(plan, sample, path);
                law(k, want, rc == 0, shape && path[..] == (if want { "" } else { "#/x" })); k += 1;
            }
        }
    } } } }
    var mf: schema_jsonmodel::Field[>..] = []; var mp = str(""); var mpath = str("");
    let mrc = schema_jsonmodel::infer_model("{\"type\":\"object\",\"required\":[\"a\"],\"properties\":{\"a\":{\"type\":\"integer\"},\"b\":{\"type\":\"string\"}}}", mf, mp, mpath);
    law(k, true, mrc == 0 && schema_jsonmodel::find_field(mf, "#/properties/a") == 1, schema_jsonmodel::required_count(mf) == 2 && schema_jsonmodel::child_count(mf, 0) == 2);
}
