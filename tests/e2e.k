import std;
import config_ini from "..";

fn main() {
    var c = config_ini::Config { .. };
    var e = config_ini::Error { .. };
    assert(config_ini::count(c) == 0 && !config_ini::has(c, "box.x"));
    assert(config_ini::get_or(c, "box.x", "0") == "0" && config_ini::get_i64(c, "box.x", -1) == -1);

    assert(config_ini::read_section(c, "", 0, e) && config_ini::read_section(c, "[box]\nx=42 ; note\n", 1, e));
    let j = config_ini::find_key(c, "box.x");
    assert(j >= 0 && c.items[j].value[..] == "42");
    assert(config_ini::has(c, "box.x") && config_ini::get(c, "box.x") == "42");
    assert(config_ini::get_section_key(c, "box", "x") == "42" && config_ini::get_i64(c, "box.x", 0) == 42);
    assert(config_ini::read_section(c, "a=\"old\"", 2, e));
    assert(!config_ini::read_section(c, "a=1\na=2", 3, e) && e.line == 2 && e.key[..] == "a");
    assert(c.items[1].value[..] == "old" && config_ini::read_section(c, "a='new'", 3, e));
    assert(c.items[1].layer == 3 && c.items[1].value[..] == "new");
    assert(config_ini::count(c) == 2);

    config_ini::reset(c);
    assert(config_ini::count(c) == 0 && !config_ini::has(c, "a"));
    print("E2E OK");
}
