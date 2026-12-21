import std;
import config_ini from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var c = config_ini::Config { .. };
    var e = config_ini::Error { .. };
    for i in 64 {
        config_ini::reset(c);
        assert(config_ini::read_section(c, "k0=12", 0, e));
        let text = str("k", i / 8, "=1\nk", i % 8, "=2");
        let ok = config_ini::read_section(c, text, 1, e);
        let k = str("k", i % 8);
        let id = config_ini::find_key(c, k);
        law(
            i,
            i / 8 != i % 8,
            ok,
            if ok {
                id >= 0
                    && config_ini::has(c, k)
                    && config_ini::get(c, k) == "2"
                    && config_ini::get_i64(c, k, 0) == 2
                    && c.items[id].line == 2
                    && c.items[id].layer == 1
            } else {
                c.last == 0
                    && config_ini::count(c) == 1
                    && config_ini::get_or(c, "k0", "") == "12"
                    && e.line == 2
                    && e.key[..] == k[..]
            },
        );
    }
}
