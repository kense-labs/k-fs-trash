import std;
import fs_trash from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let root = str("test-", random_seed()); let f = str(root, "/files"); let i = str(root, "/info"); assert(make_dir(root) && make_dir(f) && make_dir(i));
    let file = str(root, "/a"); let dest = str(f, "/x"); let meta = str(i, "/x.trashinfo"); let dates = ["2000-02-29T00:00:00", "1900-02-29T00:00:00", "2026-12-31T23:59:59", "2026-12-31T24:00:00"];
    var k = 0;
    for j in 4 { for mask in 4 { for n in 6 {
        let data = "hello"[0..n]; assert(write_file(file, data));
        if (mask & 1) != 0 { assert(write_file(dest, "old")); } if (mask & 2) != 0 { assert(write_file(meta, "prior")); }
        let rc = fs_trash::move_to_trash(root, "a", root, "x", dates[j]); let want = mask == 0 && j % 2 == 0;
        var a = str(""); var b = str(""); var c = str(""); let src = read_file(file, a); let dst = read_file(dest, b); let info = read_file(meta, c);
        var ok = src && a[..] == data && dst == ((mask & 1) != 0) && info == ((mask & 2) != 0) && (!dst || b[..] == "old") && (!info || c[..] == "prior");
        if want { ok = !src && dst && b[..] == data && info && c.len > 19; }
        law(k, want, rc == 0, ok); k += 1;
        if src { delete_file(file); } if dst { delete_file(dest); } if info { delete_file(meta); }
    } } }
    assert(delete_dir(f) && delete_dir(i) && delete_dir(root));
}
